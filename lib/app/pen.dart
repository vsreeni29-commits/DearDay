import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Holds the on-screen keyboard back while a pen is on a field. After a tap,
/// Flutter raises it once the pen lifts.
///
/// Flutter raises it whenever a field is chosen. That keeps Android busy just
/// when the pen starts to move, and a stroke that ends before Android is ready
/// is lost. Other Android apps do not raise it for a pen either.
class PenBinding extends WidgetsFlutterBinding with PenFirst {
  static bool _penOnField = false;

  static bool holdsBack(String channel, ByteData? message) {
    final text = SystemChannels.textInput;
    return _penOnField && channel == text.name && text.codec.decodeMethodCall(message).method == 'TextInput.show';
  }

  static Future<ByteData?> get done => Future.value(SystemChannels.textInput.codec.encodeSuccessEnvelope(null));

  @override
  BinaryMessenger createBinaryMessenger() => _Messenger(super.createBinaryMessenger());
}

/// The keyboard for a field that takes a number. A finger gets number keys. A pen gets an ordinary
/// text field, because Android does not say that handwriting works in number fields.
class NumberOrPen extends TextInputType {
  const NumberOrPen({super.decimal}) : super.numberWithOptions();

  /// What Android was told last.
  static bool _asText = false;

  @override
  Map<String, dynamic> toJson() => (_asText = PenBinding._penOnField) ? TextInputType.text.toJson() : super.toJson();
}

/// While a page asks for it, the pen comes first. As long as it is on the screen or just above it, and
/// half a second longer, no finger or wrist does anything. What a wrist had already begun is broken off.
mixin PenFirst on GestureBinding {
  /// The page that asked last. An older one that is still closing no longer counts.
  static Object? _page;
  static bool get wanted => _page != null;

  static void ask(Object page) => _page = page;

  static void leave(Object page) {
    if (_page != page) return;
    _page = null;
    _near?.cancel();
    _near = null;
  }

  /// Whether a finger or a hand is what is touching the screen just now, for those that are asked where it lands.
  static bool get byHand => _byHand;
  static bool _byHand = false;

  static Timer? _near;

  /// The pen is there, also when only its handwriting tells so. See [PenWriting].
  static void near() {
    _near?.cancel();
    _near = Timer(const Duration(milliseconds: 500), () => _near = null);
  }

  final _touching = <int, PointerDownEvent>{}, _ignored = <int>{};

  @override
  void handlePointerEvent(PointerEvent event) {
    switch (event.kind) {
      case PointerDeviceKind.stylus || PointerDeviceKind.invertedStylus when wanted:
        near();
        for (final t in _touching.values.toList()) {
          _touching.remove(t.pointer);
          _ignored.add(t.pointer);
          super.handlePointerEvent(
            PointerCancelEvent(
              viewId: t.viewId,
              timeStamp: event.timeStamp,
              pointer: t.pointer,
              kind: t.kind,
              device: t.device,
              position: t.position,
            ),
          );
        }
      case PointerDeviceKind.touch:
        final over = event is PointerUpEvent || event is PointerCancelEvent;
        if (event is PointerDownEvent) {
          if (wanted && _near != null) {
            _ignored.add(event.pointer);
          } else {
            _touching[event.pointer] = event;
          }
        }
        if (over) _touching.remove(event.pointer);
        if (over ? _ignored.remove(event.pointer) : _ignored.contains(event.pointer)) return;
      default:
    }
    _byHand = event is PointerDownEvent && event.kind == PointerDeviceKind.touch;
    super.handlePointerEvent(event);
    _byHand = false;
  }
}

class _Messenger implements BinaryMessenger {
  _Messenger(this._inner);
  final BinaryMessenger _inner;

  @override
  Future<ByteData?>? send(String channel, ByteData? message) =>
      PenBinding.holdsBack(channel, message) ? PenBinding.done : _inner.send(channel, message);

  @override
  void setMessageHandler(String channel, MessageHandler? handler) => _inner.setMessageHandler(channel, handler);

  @override
  Future<void> handlePlatformMessage(String channel, ByteData? data, PlatformMessageResponseCallback? callback) =>
      // ignore: deprecated_member_use
      _inner.handlePlatformMessage(channel, data, callback);
}

/// Lets a pen write by hand in every field of the app. Android's own keyboard
/// app reads the handwriting and types it as ordinary text.
///
/// Flutter does this too, but only once the pen has rested on the field, so a
/// quick stroke moves the page instead. It also starts before Android knows
/// which field is meant, unless that field was chosen before. So the app's own
/// fields turn it off with `stylusHandwritingEnabled: false`, and this takes over.
///
/// From the first stroke until the writing ends, Android gives the pen to the keyboard app only. The app sees
/// no more of it than the words that appear, while fingers and hands still arrive.
class PenWriting extends StatefulWidget {
  const PenWriting({super.key, required this.child});
  final Widget child;
  @override
  State<PenWriting> createState() => _PenWritingState();
}

class _PenWritingState extends State<PenWriting> {
  static bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Needs Android 14 and a keyboard app that can read handwriting.
  bool _available = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    if (_android) _available = await Scribe.isFeatureAvailable();
  }

  EditableTextState? _fieldUnder(PointerDownEvent pen) {
    // The keyboard app can be changed at any time. The answer is in before the next stroke.
    unawaited(_check());
    if (!_available) return null;
    final hit = HitTestResult();
    WidgetsBinding.instance.hitTestInView(hit, pen.position, pen.viewId);
    final under = {for (final entry in hit.path) entry.target};
    for (final node in FocusManager.instance.rootScope.descendants) {
      final field = node.context?.findAncestorStateOfType<EditableTextState>();
      if (field == null || field.widget.readOnly || !under.contains(_boxOf(field))) continue;
      // Both a tap and a stroke choose the field. Doing it now gives Android the most time to get ready.
      PenBinding._penOnField = true;
      if (field.widget.keyboardType is NumberOrPen && field.widget.focusNode.hasFocus && !NumberOrPen._asText) {
        // Android only hears about the kind of field when it is chosen, so choose it again.
        field.widget.focusNode.unfocus();
        Timer.run(() => field.mounted ? field.requestKeyboard() : null);
      } else {
        field.requestKeyboard();
      }
      return field;
    }
    return null;
  }

  /// The whole coloured box around the text, not only its lines.
  static RenderObject? _boxOf(EditableTextState field) {
    var box = field.context.findRenderObject();
    field.context.visitAncestorElements((e) {
      if (e.widget is InputDecorator) box = e.renderObject;
      return e.widget is! InputDecorator && e.widget is! TextField;
    });
    return box;
  }

  Future<void> _write(EditableTextState field, Offset from) async {
    if (field.widget.keyboardType is NumberOrPen) {
      // A new number takes the place of the old one.
      field.selectAll(SelectionChangedCause.stylusHandwriting);
    } else {
      field.renderEditable.selectPositionAt(from: from, cause: SelectionChangedCause.stylusHandwriting);
    }
    field.requestKeyboard();
    // Choosing a field tells Android about it a moment later. Writing can only start after that.
    await Future<void>.delayed(Duration.zero);
    if (field.mounted) await Scribe.startStylusHandwriting();
  }

  @override
  Widget build(BuildContext context) => !_android
      ? widget.child
      : RawGestureDetector(
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          gestures: {_PenStroke: GestureRecognizerFactoryWithHandlers<_PenStroke>(() => _PenStroke(_fieldUnder, _write), (_) {})},
          child: widget.child,
        );
}

/// A pen that touches a field and starts to move. A tap is left to the field.
class _PenStroke extends OneSequenceGestureRecognizer {
  _PenStroke(this.fieldUnder, this.onStart) : super(supportedDevices: {PointerDeviceKind.stylus, PointerDeviceKind.invertedStylus});
  final EditableTextState? Function(PointerDownEvent pen) fieldUnder;
  final void Function(EditableTextState field, Offset from) onStart;

  /// Far less than what moves a page, so writing always comes first.
  static const _slop = 3.0;

  EditableTextState? _field;
  Offset _from = Offset.zero;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    final field = fieldUnder(event);
    if (field == null) return;
    _field = field;
    _from = event.position;
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    final field = _field;
    if (field != null && event is PointerMoveEvent && (event.position - _from).distance > _slop) {
      _field = null;
      resolve(GestureDisposition.accepted);
      if (field.mounted) onStart(field, _from);
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    PenBinding._penOnField = false;
    if (_field != null) resolve(GestureDisposition.rejected);
    _field = null;
  }

  @override
  String get debugDescription => 'pen stroke';
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Lets a pen write by hand in every field of the app. Android's own keyboard
/// app reads the handwriting and types it as ordinary text.
///
/// Flutter does this too, but only once the pen has rested on the field, so a
/// quick stroke moves the page instead. It also starts before Android knows
/// which field is meant, unless that field was chosen before. So the app's own
/// fields turn it off with `stylusHandwritingEnabled: false`, and this takes over.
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
      // Fields inside the date and time pickers keep Flutter's own way for a pen that rests first. It needs a chosen field.
      if (field.widget.stylusHandwritingEnabled) field.requestKeyboard();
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
    final keyboardWasUp = View.of(context).viewInsets.bottom > 0;
    field.renderEditable.selectPositionAt(from: from, cause: SelectionChangedCause.stylusHandwriting);
    field.requestKeyboard();
    // Choosing a field tells Android about it a moment later. Writing can only start after that.
    await Future<void>.delayed(Duration.zero);
    if (!field.mounted) return;
    // Choosing it also raises the keyboard, which would push the page away under the pen.
    if (!keyboardWasUp) unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.hide'));
    await Scribe.startStylusHandwriting();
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
    if (_field != null) resolve(GestureDisposition.rejected);
    _field = null;
  }

  @override
  String get debugDescription => 'pen stroke';
}

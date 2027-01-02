import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../page_model.dart';
import '../rules/ink.dart';
import 'parchment.dart';

final _paths = Expando<(Path, Path)>();

(Path, Path) _pathsOf(Shape shape) {
  final dots = Path();
  for (final d in shape.dots) {
    dots.addOval(Rect.fromCircle(center: Offset(d.x, d.y), radius: d.r));
  }
  return (Path()..addPolygon([for (final (x, y) in shape.body) Offset(x, y)], true), dots);
}

void _paint(Canvas canvas, (Path, Path) paths, int colour) {
  final paint = Paint()..color = inkColours[colour % inkColours.length];
  // Not one path: where a stroke turns round, its outline and its round spots would cancel each other out.
  canvas
    ..drawPath(paths.$1, paint)
    ..drawPath(paths.$2, paint);
}

/// The ink that is on the paper.
class InkPainter extends CustomPainter {
  const InkPainter(this.strokes);
  final List<Stroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      _paint(canvas, _paths[s] ??= _pathsOf(s.shape), s.colour);
    }
  }

  @override
  bool shouldRepaint(InkPainter old) => !identical(old.strokes, strokes);
}

/// The stroke that is being drawn, or where the eraser is.
class _Live extends ChangeNotifier {
  final spots = <Spot>[];
  Offset? eraser;
  void changed() => notifyListeners();
}

class _LivePainter extends CustomPainter {
  _LivePainter(this.live, this.colour, this.width) : super(repaint: live);
  final _Live live;
  final int colour;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (live.spots.isNotEmpty) _paint(canvas, _pathsOf(shapeOf(live.spots, width)), colour);
    if (live.eraser case final at?) {
      canvas
        ..drawCircle(at, InkSurface.eraserReach, Paint()..color = const Color(0x55FFFFFF))
        ..drawCircle(
          at,
          InkSurface.eraserReach,
          Paint()
            ..color = paperSoft
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
    }
  }

  @override
  bool shouldRepaint(_LivePainter old) => old.colour != colour || old.width != width;
}

/// Lies over the paper and turns what the pen does into ink. Its own size is in units of the paper.
class InkSurface extends StatefulWidget {
  const InkSurface({
    super.key,
    required this.model,
    required this.eraser,
    required this.colour,
    required this.width,
    required this.fingerDraws,
    required this.onScroll,
  });
  final PageModel model;
  final bool eraser;
  final int colour;
  final double width;

  /// Whether one finger draws, so that two fingers move the page. Otherwise a finger moves the page.
  final bool fingerDraws;

  /// Two fingers moved by this much, on the screen.
  final void Function(double by) onScroll;

  static const eraserReach = 11.0;

  @override
  State<InkSurface> createState() => _InkSurfaceState();
}

class _InkSurfaceState extends State<InkSurface> {
  final _live = _Live();

  /// The pen or finger that draws, and all fingers that are down.
  int? _pointer;
  bool _rubbing = false;
  Spot? _last;
  Object _stroke = Object();
  final _fingers = <int>{};

  bool _wants(PointerDownEvent e) => switch (e.kind) {
    PointerDeviceKind.stylus || PointerDeviceKind.invertedStylus => true,
    PointerDeviceKind.mouse => e.buttons == kPrimaryButton,
    _ => widget.fingerDraws,
  };

  static bool _isPen(PointerEvent e) => e.kind == PointerDeviceKind.stylus || e.kind == PointerDeviceKind.invertedStylus;

  Spot _spot(PointerEvent e) {
    final size = context.size ?? Size.infinite, range = e.pressureMax - e.pressureMin;
    return (
      x: e.localPosition.dx.clamp(0, size.width).toDouble(),
      y: e.localPosition.dy.clamp(0, size.height).toDouble(),
      p: _isPen(e) && range > 0 ? ((e.pressure - e.pressureMin) / range).clamp(0, 1).toDouble() : .5,
    );
  }

  void _on(PointerEvent e) {
    if (e is PointerDownEvent) {
      if (!_isPen(e) && e.kind != PointerDeviceKind.mouse) {
        _fingers.add(e.pointer);
        if (_fingers.length > 1) return _drop();
      }
      if (_pointer != null) return;
      _pointer = e.pointer;
      _stroke = Object();
      _rubbing = widget.eraser || e.kind == PointerDeviceKind.invertedStylus;
      _draw(e);
    } else if (e is PointerMoveEvent) {
      if (_fingers.length > 1) return widget.onScroll(e.delta.dy / _fingers.length);
      if (e.pointer == _pointer) _draw(e);
    } else if (e is PointerUpEvent || e is PointerCancelEvent) {
      _fingers.remove(e.pointer);
      if (e.pointer != _pointer) return;
      // A finger that is broken off was a wrist. A pen that is broken off, by a call for example, keeps its ink.
      if (e is PointerCancelEvent && !_isPen(e)) return _drop();
      if (!_rubbing) {
        widget.model.draw([..._live.spots], colour: widget.colour, width: widget.width, finger: e.kind == PointerDeviceKind.touch);
      }
      _drop();
    }
  }

  void _draw(PointerEvent e) {
    final s = _spot(e);
    if (_rubbing) {
      widget.model.rubOut(_last ?? s, s, InkSurface.eraserReach, stroke: _stroke);
      _live.eraser = Offset(s.x, s.y);
    } else {
      addSpot(_live.spots, s);
    }
    _last = s;
    _live.changed();
  }

  void _drop() {
    _pointer = _last = _live.eraser = null;
    _live.spots.clear();
    _live.changed();
  }

  @override
  void dispose() {
    _live.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    key: const ValueKey('ink-surface'),
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    gestures: {_Claim: GestureRecognizerFactoryWithHandlers<_Claim>(() => _Claim(this), (_) {})},
    child: RepaintBoundary(
      child: CustomPaint(painter: _LivePainter(_live, widget.colour, widget.width), size: Size.infinite),
    ),
  );
}

/// Takes the pen before anything else can, so it never moves the page.
class _Claim extends OneSequenceGestureRecognizer {
  _Claim(this.surface);
  final _InkSurfaceState surface;

  @override
  bool isPointerAllowed(PointerDownEvent event) => surface._wants(event) && super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }

  @override
  void handleEvent(PointerEvent event) {
    surface._on(event);
    stopTrackingIfPointerNoLongerDown(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => 'ink';
}

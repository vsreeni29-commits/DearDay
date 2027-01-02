import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/day_time.dart';
import 'sky.dart';

/// The flat poster sky: rings of colour round the sun, and three layers of hills.
/// It is a still picture, so it costs nothing once drawn.
class SkyScene extends StatelessWidget {
  const SkyScene({
    super.key,
    required this.sky,
    required this.ground,
    this.gap = 150,
    this.spread = 3.4,
    this.scale = 1,
    this.small = false,
    this.words = double.infinity,
  });
  final Sky sky;

  /// Height of the open sky above the front hill, where the sun belongs.
  final double gap;

  /// How far the rings reach, in sun sizes.
  final double spread;
  final double scale;

  /// Height of the front hill, which controls sit on.
  final double ground;

  /// Leaves out the trees, birds and kite.
  final bool small;

  /// How far the words above the open sky reach to the right, so that no star lies on them.
  final double words;

  /// Where the stars are at night, and how big. One level with the words moves to their right,
  /// or is left out where that has no room.
  List<(Offset, double)> stars(Size size) {
    final w = size.width, below = size.height - ground - gap + 20, room = w - words;
    return [
      for (final (x, y, r) in const [
        (.08, .56, 2.2), (.2, .6, 1.6), (.33, .54, 2.6), (.45, .59, 1.8), (.55, .5, 1.6), //
        (.95, .28, 2.2), (.62, .3, 1.6), (.04, .3, 1.8),
      ])
        if (size.height * y > below || w * x > words + 4)
          (Offset(w * x, size.height * y), r)
        else if (room > 50)
          (Offset(words + 4 + (room - 4) * x, size.height * y), r),
    ];
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(painter: _ScenePainter(sky, ground, gap, spread, scale, small, words, stars), size: Size.infinite),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.s, this.ground, this.gap, this.spread, this.scale, this.small, this.words, this.starsIn);
  final Sky s;
  final double ground, gap, spread, scale, words;
  final bool small;
  final List<(Offset, double)> Function(Size) starsIn;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, f = h - ground;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, _fill(s.sky));
    // The sun sits in the open sky between the text and the hills.
    final (fx, up, r) = switch (s.part) {
      DayPart.morning => (.80, .60, 36.0),
      DayPart.afternoon => (.83, .78, 36.0),
      DayPart.evening => (.80, .42, 40.0),
      DayPart.night => (.83, .72, 33.0),
    };
    paintSun(canvas, s, Offset(w * fx, f - gap * up), r * scale, spread: spread);
    if (s.part == DayPart.night) {
      final star = _fill(s.sun);
      for (final (at, r) in starsIn(size)) {
        canvas.drawCircle(at, r, star);
      }
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, f - 40)
        ..cubicTo(w * .18, f - 92, w * .34, f - 66, w * .5, f - 44)
        ..cubicTo(w * .66, f - 22, w * .82, f - 104, w, f - 58)
        ..lineTo(w, h)
        ..lineTo(0, h),
      _fill(s.hills[0]),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, f - 6)
        ..cubicTo(w * .2, f - 30, w * .38, f - 58, w * .6, f - 26)
        ..cubicTo(w * .82, f + 6, w * .9, f - 34, w, f - 14)
        ..lineTo(w, h)
        ..lineTo(0, h),
      _fill(s.hills[1]),
    );
    if (!small) _details(canvas, w, h, f);
    canvas.drawPath(
      Path()
        ..moveTo(0, f + 8)
        ..cubicTo(w * .26, f - 14, w * .5, f + 16, w * .72, f + 4)
        ..cubicTo(w * .94, f - 8, w * .92, f - 8, w, f + 4)
        ..lineTo(w, h)
        ..lineTo(0, h),
      _fill(s.deep),
    );
  }

  void _details(Canvas canvas, double w, double h, double f) {
    switch (s.part) {
      case DayPart.morning || DayPart.evening:
        _palm(canvas, w * .1, f + 8, .72, false);
        _palm(canvas, w * .17, f + 10, .52, true);
        final bird = _line(s.part == DayPart.morning ? s.ink : s.deep, 2.6);
        for (final (x, y, k) in const [(.42, .52, .8), (.5, .62, .6), (.36, .66, .5)]) {
          canvas.save();
          canvas.translate(w * x, f - gap * y);
          canvas.scale(k);
          canvas.drawPath(
            Path()
              ..quadraticBezierTo(7, -9, 14, 0)
              ..quadraticBezierTo(21, -9, 28, 0),
            bird,
          );
          canvas.restore();
        }
      case DayPart.afternoon:
        final x = w * .36, y = f - gap * .56;
        canvas.drawPath(
          Path()
            ..moveTo(x, y + 22)
            ..cubicTo(x - 14, y + 50, x + 34, y + 60, w * .24, f + 4),
          _line(Colors.white, 1.6),
        );
        canvas.drawPath(
          _poly([Offset(x, y - 24), Offset(x + 17, y - 2), Offset(x, y + 24), Offset(x - 17, y - 2)]),
          _fill(const Color(0xFFFF4F5E)),
        );
        canvas.drawPath(_poly([Offset(x, y - 24), Offset(x + 17, y - 2), Offset(x - 17, y - 2)]), _fill(s.sun));
        _palm(canvas, w * .9, f + 8, .66, true);
      case DayPart.night:
    }
  }

  void _palm(Canvas canvas, double x, double y, double k, bool flip) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(flip ? -k : k, k);
    final p = Path()
      ..cubicTo(3, -26, 8, -46, 18, -66)
      ..lineTo(23, -64)
      ..cubicTo(14, -44, 9, -24, 8, 0)
      ..close();
    for (final l in const [
      [8.0, -80.0, -10.0, -80.0, -20.0, -66.0, -8.0, -72.0, 6.0, -70.0],
      [10.0, -68.0, -8.0, -60.0, -12.0, -44.0, -2.0, -56.0, 10.0, -62.0],
      [24.0, -84.0, 42.0, -90.0, 56.0, -82.0, 42.0, -82.0, 30.0, -76.0],
      [36.0, -74.0, 54.0, -66.0, 58.0, -50.0, 48.0, -62.0, 34.0, -66.0],
      [32.0, -64.0, 40.0, -52.0, 38.0, -38.0, 34.0, -52.0, 28.0, -60.0],
      [14.0, -80.0, 18.0, -94.0, 28.0, -98.0, 24.0, -88.0, 22.0, -78.0],
    ]) {
      p
        ..moveTo(20, -66)
        ..cubicTo(l[0], l[1], l[2], l[3], l[4], l[5])
        ..cubicTo(l[6], l[7], l[8], l[9], 20, -66);
    }
    canvas.drawPath(p, _fill(s.deep));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.s != s ||
      old.ground != ground ||
      old.gap != gap ||
      old.spread != spread ||
      old.scale != scale ||
      old.small != small ||
      old.words != words;
}

Paint _fill(Color c) => Paint()..color = c;
Paint _line(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;
Path _poly(List<Offset> points) => Path()..addPolygon(points, true);

/// The sun with its three rings, or the moon at night.
void paintSun(Canvas canvas, Sky s, Offset at, double r, {required double spread}) {
  final step = (spread - 1) / 3;
  for (var i = 0; i < 3; i++) {
    canvas.drawCircle(at, r * (spread - i * step), _fill(s.rings[i]));
  }
  canvas.drawCircle(at, r, _fill(s.sun));
  if (s.part == DayPart.night) canvas.drawCircle(at + Offset(r * .42, -r * .22), r * .82, _fill(s.rings[2]));
}

/// Three layers of hills along the bottom of a wide column.
class Hills extends StatelessWidget {
  const Hills({super.key, required this.sky, required this.ground});
  final Sky sky;
  final double ground;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(painter: _HillsPainter(sky, ground), size: Size.infinite),
  );
}

class _HillsPainter extends CustomPainter {
  _HillsPainter(this.s, this.ground);
  final Sky s;
  final double ground;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 300, top = size.height - ground - 124;
    void hill(List<double> v, Color c) => canvas.drawPath(
      Path()
        ..moveTo(0, top + v[0])
        ..cubicTo(x * v[1], top + v[2], x * v[3], top + v[4], x * v[5], top + v[6])
        ..cubicTo(x * v[7], top + v[8], x * v[9], top + v[10], x * 300, top + v[0])
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height),
      _fill(c),
    );
    hill([62, 60, 20, 120, 40, 170, 58, 220, 76, 260, 30], s.hills[0]);
    hill([96, 70, 66, 130, 100, 190, 84, 250, 68, 270, 74], s.hills[1]);
    hill([124, 80, 104, 150, 134, 220, 118, 290, 102, 280, 112], s.hills[2]);
  }

  @override
  bool shouldRepaint(_HillsPainter old) => old.s != s || old.ground != ground;
}

/// The dotted path across a wide sky, with the sun where the day is now.
class SunPath extends StatelessWidget {
  const SunPath({super.key, required this.sky, required this.progress, required this.top, required this.height});
  final Sky sky;

  /// 0 to 1 across the day, or null when another day is shown.
  final double? progress;
  final double top, height;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(painter: _SunPathPainter(sky, progress, top, height), size: Size.infinite),
  );
}

class _SunPathPainter extends CustomPainter {
  _SunPathPainter(this.s, this.progress, this.top, this.height);
  final Sky s;
  final double? progress;
  final double top, height;

  @override
  void paint(Canvas canvas, Size size) {
    final r = height * .19, reach = r * 1.79;
    double y(double x) => top + reach + (height - reach * 2) * math.pow(2 * x - 1, 2);
    for (var i = 3; i < 98; i += 2) {
      final x = i / 100;
      if (progress != null && (x - progress!).abs() * size.width < reach + 6) continue;
      final passed = progress != null && x <= progress!;
      canvas.drawCircle(Offset(size.width * x, y(x)), 3.4, _fill(Colors.white.withValues(alpha: passed ? .95 : .55)));
    }
    if (progress case final p?) {
      final at = Offset(size.width * p, y(p));
      canvas.drawCircle(at, reach, _fill(s.rings[1]));
      canvas.drawCircle(at, r * 1.37, _fill(s.rings[2]));
      canvas.drawCircle(at, r, _fill(s.sun));
      if (s.part == DayPart.night) canvas.drawCircle(at + Offset(r * .42, -r * .22), r * .82, _fill(s.rings[2]));
    }
  }

  @override
  bool shouldRepaint(_SunPathPainter old) => old.s != s || old.progress != progress || old.top != top || old.height != height;
}

/// A small sun that fills up as the day's activities are done.
class DaySun extends StatelessWidget {
  const DaySun({super.key, required this.fill, required this.size, required this.colour, required this.ring});

  /// 0 to 1, or null to draw nothing.
  final double? fill;
  final double size;
  final Color colour, ring;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: fill == null ? null : CustomPaint(painter: _DaySunPainter(fill!.clamp(0, 1).toDouble(), colour, ring)),
  );
}

class _DaySunPainter extends CustomPainter {
  _DaySunPainter(this.fill, this.colour, this.ring);
  final double fill;
  final Color colour, ring;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.shortestSide * .32;
    if (fill > 0) {
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(0, c.dy + r - r * 2 * fill, size.width, size.height));
      canvas.drawCircle(c, r, _fill(colour));
      canvas.restore();
    }
    canvas.drawCircle(c, r, _line(ring, size.shortestSide * .055));
    if (fill < 1) return;
    final ray = _line(ring, size.shortestSide * .055);
    for (var i = 0; i < 8; i++) {
      final d = Offset.fromDirection(i * math.pi / 4);
      canvas.drawLine(c + d * r * 1.28, c + d * r * 1.52, ray);
    }
  }

  @override
  bool shouldRepaint(_DaySunPainter old) => old.fill != fill || old.colour != colour || old.ring != ring;
}

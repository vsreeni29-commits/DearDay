import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/day_time.dart';
import '../../theme/sky.dart';

/// Where the days from [from] to [until] stand in a picture of [width]. Pictures of the same days stand exactly below each other.
class DayAxis {
  const DayAxis(this.from, this.until, this.width);
  final Day from, until;
  final double width;
  static const left = 52.0, _right = 10.0;

  double get oneDay => (width - left - _right) / math.max(1, until.number - from.number);
  double x(Day day) => left + (day.number - from.number) * oneDay;
  Day at(double x) => from.add(((x - left) / oneDay).round().clamp(0, until.number - from.number));
}

/// A column that stands on its lower edge. One that is not [whole] is only an outline, because something in it was not measured.
void paintColumn(Canvas canvas, Rect rect, Color ink, {required bool whole}) {
  const round = Radius.circular(4);
  final column = RRect.fromRectAndCorners(rect, topLeft: round, topRight: round);
  if (whole) return canvas.drawRRect(column, Paint()..color = ink);
  canvas
    ..drawRRect(column, Paint()..color = ink.withValues(alpha: .18))
    ..drawRRect(
      column.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = ink,
    );
}

/// Small words in a picture, with their middle at the height of [at].
void paintWords(
  Canvas canvas,
  Size size,
  String words,
  Offset at, {
  required Color color,
  double weight = 400,
  TextAlign align = TextAlign.left,
}) {
  final t = TextPainter(
    text: TextSpan(
      text: words,
      style: anek(15, weight: weight, color: color),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final x = switch (align) {
    TextAlign.right => at.dx - t.width,
    TextAlign.center => at.dx - t.width / 2,
    _ => at.dx,
  };
  t.paint(canvas, Offset(x.clamp(0, math.max(0, size.width - t.width)), at.dy - t.height / 2));
  t.dispose();
}

/// A thin line across the picture from the first day on, with its number beside it.
void paintLine(Canvas canvas, Size size, double y, String number, Color soft) {
  canvas.drawRect(Rect.fromLTRB(DayAxis.left, y - .5, size.width, y + .5), Paint()..color = soft.withValues(alpha: .35));
  paintWords(canvas, size, number, Offset(DayAxis.left - 10, y), color: soft, align: TextAlign.right);
}

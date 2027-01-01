import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/pen.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/calories.dart';
import '../rules/day.dart';
import '../rules/nutrients.dart';
import '../rules/weight.dart';
import '../state.dart';
import 'chart.dart';
import 'fields.dart';

enum _Span {
  month('A month', 30, 1),
  quarter('3 months', 13 * 7, 7),
  year('A year', 52 * 7, 7);

  const _Span(this.label, this.days, this.each);
  final String label;

  /// How many days it shows, and how many of them share one column of calories.
  final int days, each;
}

/// The owner's weight as a curve, above the calories of the same days. It shows numbers and has no opinion about them.
class WeightCard extends ConsumerStatefulWidget {
  const WeightCard({super.key});
  @override
  ConsumerState<WeightCard> createState() => _WeightCardState();
}

class _WeightCardState extends ConsumerState<WeightCard> {
  _Span span = _Span.quarter;

  /// The day that was pressed in one of the two pictures. Both tell about it.
  Day? _pressed;

  /// What is shown until other days are read. Without it the page would get shorter for a moment and jump.
  List<Entry> _eaten = const [];

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), day = ref.watch(shownDay), all = ref.watch(weightsProvider).value;
    if (all == null) return const SizedBox.shrink();
    final now = latestOn(all, day), change = changeWords(all, day), from = day.add(1 - span.days);
    final shown = [
      for (final w in all)
        if (w.day >= from && w.day <= day) w,
    ];
    final at = switch (_pressed) {
      final p? when p >= from && p <= day => p,
      _ => null,
    };
    if (now != null) _eaten = ref.watch(calorieDays((from, day))).value ?? _eaten;
    final calories = caloriesOf(_eaten, from, day, each: span.each, open: ref.watch(todayProvider));
    // The weight that is nearest to the pressed day.
    final pressed = at == null || shown.isEmpty
        ? null
        : shown.reduce((a, b) => (b.day.number - at.number).abs() < (a.day.number - at.number).abs() ? b : a);
    Widget picture(String key, String words, double height, CustomPainter Function(DayAxis axis) painter) => LayoutBuilder(
      builder: (context, box) {
        final axis = DayAxis(from, day, box.maxWidth);
        void press(Offset p) => setState(() => _pressed = axis.at(p.dx));
        return Semantics(
          label: words,
          child: GestureDetector(
            key: ValueKey(key),
            excludeFromSemantics: true, // the words say what is in it
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => press(d.localPosition),
            onHorizontalDragStart: (d) => press(d.localPosition),
            onHorizontalDragUpdate: (d) => press(d.localPosition),
            child: CustomPaint(size: Size(box.maxWidth, height), painter: painter(axis)),
          ),
        );
      },
    );
    return Column(
      key: const ValueKey('weight-card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TitleAndButton(
          title: 'Your weight',
          below: now == null ? 'Enter it whenever you like' : '${weightLabel(now.grams)} on ${now.day.shortLabel}',
          button: PillButton(
            key: const ValueKey('weigh'),
            label: 'Add weight',
            icon: Icons.monitor_weight_rounded,
            onTap: () => openSheet(context, _WeightSheet(day: day)),
            fill: s.action,
            ink: s.actionInk,
          ),
        ),
        if (now != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (change != null) Text(change, style: anek(18, weight: 600, color: s.ink)),
                const SizedBox(height: 12),
                Pills(options: {for (final v in _Span.values) v: v.label}, value: span, onChanged: (v) => setState(() => span = v)),
                const SizedBox(height: 12),
                if (shown.length < 2)
                  Text(
                    shown.isEmpty ? 'Nothing was entered in this time.' : 'The curve begins with the second weight.',
                    style: anek(17, color: s.soft),
                  )
                else ...[
                  Text(
                    pressed == null ? 'Press a point to see it.' : '${pressed.day.shortLabel}: ${weightLabel(pressed.grams)}',
                    key: const ValueKey('weight-words'),
                    style: anek(18, weight: pressed == null ? 400 : 700, color: s.ink),
                  ),
                  const SizedBox(height: 6),
                  picture(
                    'weight-curve',
                    'Curve of ${shown.length} weights, from ${weightLabel(shown.first.grams)} on ${shown.first.day.label} '
                        'to ${weightLabel(shown.last.grams)} on ${shown.last.day.label}',
                    200,
                    (axis) => _CurvePainter(axis, shown, pressed, line: s.ink, soft: s.soft, ground: s.ground, gold: s.gold),
                  ),
                ],
                if (calories.any((c) => c.amount != null)) ...[
                  const SizedBox(height: 16),
                  Text('What you ate', style: anek(20, weight: 750, color: s.ink)),
                  Text(
                    at != null
                        ? calories.firstWhere((c) => at <= c.until).words
                        : span.each == 1
                        ? 'A column for each day.'
                        : 'A column for each week, with its average for a day.',
                    key: const ValueKey('calories-words'),
                    style: anek(18, weight: at == null ? 400 : 700, color: s.ink, height: 1.25),
                  ),
                  const SizedBox(height: 6),
                  picture('calories-columns', _calorieWords(calories), 150, (axis) {
                    return _CaloriesPainter(axis, calories, at, ink: s.ink, soft: s.soft, gold: s.gold);
                  }),
                  if (calories.any((c) => c.amount != null && !c.complete))
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Hollow columns: the calories of something you ate are not known.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 26),
      ],
    );
  }
}

String _calorieWords(List<Stretch> all) {
  final known = [for (final c in all) ?c.amount], n = Nutrient.energy;
  return 'Calories a day in ${known.length} columns, from ${n.show(known.reduce(math.min))} to ${n.show(known.reduce(math.max))}';
}

const _below = 26.0, _top = 10.0;

class _CurvePainter extends CustomPainter {
  _CurvePainter(this.axis, this.shown, this.pressed, {required this.line, required this.soft, required this.ground, required this.gold});
  final DayAxis axis;
  final List<Weighed> shown;
  final Weighed? pressed;
  final Color line, soft, ground, gold;

  @override
  void paint(Canvas canvas, Size size) {
    final (low, high) = weightScale(shown.map((w) => w.grams));
    double y(int grams) => _top + (high - grams) / (high - low) * (size.height - _below - _top);
    Offset of(Weighed w) => Offset(axis.x(w.day), y(w.grams));
    // At most five lines, on whole kilograms.
    final step = math.max(1, ((high - low) / 4000).ceil()) * 1000;
    for (var g = low; g <= high; g += step) {
      paintLine(canvas, size, y(g), '${g ~/ 1000}', soft);
    }
    _paintEnds(canvas, size, axis, soft);

    final points = [for (final w in shown) of(w)];
    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = line,
    );
    // With many weights the points would hide the curve.
    if (points.length <= size.width / 16) {
      for (final p in points) {
        canvas
          ..drawCircle(p, 6.5, Paint()..color = ground)
          ..drawCircle(p, 4.5, Paint()..color = line);
      }
    }
    if (pressed case final w?) {
      canvas
        ..drawCircle(of(w), 11, Paint()..color = line)
        ..drawCircle(of(w), 8, Paint()..color = gold);
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) => true;
}

/// The first and the last day below a picture.
void _paintEnds(Canvas canvas, Size size, DayAxis axis, Color soft) {
  final y = size.height - 9;
  paintWords(canvas, size, axis.from.shortLabel.substring(4), Offset(DayAxis.left, y), color: soft);
  paintWords(canvas, size, axis.until.shortLabel.substring(4), Offset(size.width, y), color: soft, align: TextAlign.right);
}

class _CaloriesPainter extends CustomPainter {
  _CaloriesPainter(this.axis, this.all, this.at, {required this.ink, required this.soft, required this.gold});
  final DayAxis axis;
  final List<Stretch> all;
  final Day? at;
  final Color ink, soft, gold;

  @override
  void paint(Canvas canvas, Size size) {
    final most = all.map((c) => c.amount ?? 0).reduce(math.max), step = stepFor(most), floor = size.height - _below;
    final high = math.max(1, (most / step).ceil()) * step;
    double y(double kcal) => floor - kcal / high * (floor - _top);
    for (var line = step; line <= high; line += step) {
      paintLine(canvas, size, y(line), grouped('${line.round()}'), soft);
    }
    for (final c in all) {
      final left = axis.x(c.from) - axis.oneDay / 2, right = axis.x(c.until) + axis.oneDay / 2, middle = (left + right) / 2;
      if (at case final day? when c.from <= day && day <= c.until) {
        canvas.drawRRect(
          RRect.fromLTRBR(math.min(left, middle - 7), 0, math.max(right, middle + 7), floor, const Radius.circular(6)),
          Paint()..color = gold.withValues(alpha: .45),
        );
      }
      final half = ((right - left) * .8).clamp(3, 26) / 2;
      if (c.amount case final v? when v > 0) {
        paintColumn(canvas, Rect.fromLTRB(middle - half, math.min(y(v), floor - 3), middle + half, floor), ink, whole: c.complete);
      }
    }
    canvas.drawRect(Rect.fromLTRB(DayAxis.left - 4, floor, size.width, floor + 1.5), Paint()..color = soft);
    paintWords(canvas, size, '0', Offset(DayAxis.left - 10, floor), color: soft, align: TextAlign.right);
    _paintEnds(canvas, size, axis, soft);
  }

  @override
  bool shouldRepaint(_CaloriesPainter old) => true;
}

class _WeightSheet extends ConsumerStatefulWidget {
  const _WeightSheet({required this.day});
  final Day day;
  @override
  ConsumerState<_WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends ConsumerState<_WeightSheet> {
  late final Day today = ref.read(todayProvider);
  late Day day = widget.day > today ? today : widget.day;
  late final _text = TextEditingController(text: _there());
  String? _problem;
  bool _saving = false, _typed = false;

  Weighed? get _here => ref.read(weightsProvider).value?.where((w) => w.day == day).firstOrNull;
  String _there() => switch (_here) {
    final w? => (w.grams / 1000).toStringAsFixed(1),
    null => '',
  };

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _do(Future<void> Function() work) async {
    if (_saving) return;
    _saving = true;
    final done = await stored(work);
    _saving = done;
    if (!mounted) return;
    done ? Navigator.pop(context) : setState(() => _problem = notStored);
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), style = anek(36, weight: 750, color: s.ink, height: 1.15);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Your weight', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Named(
            'Weight in kilograms',
            child: TextField(
              stylusHandwritingEnabled: false, // PenWriting does this
              key: const ValueKey('weight'),
              controller: _text,
              keyboardType: const NumberOrPen(decimal: true),
              selectAllOnFocus: true,
              textInputAction: TextInputAction.done,
              style: style,
              decoration: InputDecoration(
                suffixText: 'kg',
                suffixStyle: style.copyWith(color: s.soft),
              ),
              onChanged: (_) => setState(() {
                _typed = true;
                _problem = null;
              }),
            ),
          ),
          const SizedBox(height: 12),
          FieldButton(
            key: const ValueKey('weight-day'),
            label: 'Day',
            value: day == today ? 'Today, ${day.label}' : day.shortLabel,
            icon: Icons.calendar_today_rounded,
            onTap: () async {
              final d = await pickDay(context, day, last: today);
              if (d == null || !mounted) return;
              setState(() {
                day = d;
                // What was typed stays. The number of another day does not.
                if (!_typed) _text.text = _there();
              });
            },
          ),
          if (_problem case final words?) Wrong(words),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {
              final grams = parseWeight(_text.text);
              grams == null
                  ? setState(() => _problem = 'Write a weight in kilograms, such as 72.4.')
                  : _do(() => ref.read(foodStore).weigh(day, grams));
            },
            child: const Text('Save'),
          ),
          if (_here != null)
            QuietButton(
              name: 'unweigh',
              label: 'Delete the weight of this day',
              icon: Icons.delete_rounded,
              danger: true,
              onTap: () => _do(() => ref.read(foodStore).unweigh(day)),
            ),
        ],
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/pen.dart';
import '../../app/press.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/calories.dart';
import '../rules/day.dart';
import '../rules/needs.dart';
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

/// What the curve shows. Both are kept as whole numbers, in grams and in millimetres.
enum _Kind {
  weight('Weight', 'Your weight', 'weights', 'kg', 1000),
  waist('Waist', 'Your waist', 'waists', 'cm', 10);

  const _Kind(this.label, this.title, this.many, this.unit, this.one);
  final String label, title, many, unit;

  /// How much one kilogram or one centimetre is.
  final int one;

  String show(int amount) => this == weight ? weightLabel(amount) : waistLabel(amount);
}

/// The owner's weight or waist as a curve, above the calories of the same days.
class WeightCard extends ConsumerStatefulWidget {
  const WeightCard({super.key});
  @override
  ConsumerState<WeightCard> createState() => _WeightCardState();
}

class _WeightCardState extends ConsumerState<WeightCard> {
  _Span span = _Span.quarter;
  _Kind kind = _Kind.weight;

  /// The day that was pressed in one of the two pictures. Both tell about it.
  Day? _pressed;

  /// What is shown until other days are read. Without it the page would get shorter for a moment and jump.
  List<Entry> _eaten = const [];

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), day = ref.watch(shownDay);
    final weights = ref.watch(weightsProvider).value, waists = ref.watch(waistsProvider).value;
    if (weights == null || waists == null) return const SizedBox.shrink();
    final all = kind == _Kind.weight
        ? [for (final w in weights) (day: w.day, amount: w.grams)]
        : [for (final w in waists) (day: w.day, amount: w.mm)];
    final now = lastOn(all, day), from = day.add(1 - span.days), person = ref.watch(personsProvider).value?.on(day);
    final change = changeWords(all, day, kind.show);
    final healthy = switch ((kind, now)) {
      (_Kind.weight, final w?) when person != null => bmiWords(person.height, w.amount),
      (_Kind.waist, _?) when person != null => waistWords(person.height, person.sex),
      _ => null,
    };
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
          title: kind.title,
          below: now == null ? 'Enter it whenever you like' : '${kind.show(now.amount)} on ${now.day.shortLabel}',
          button: PillButton(
            key: const ValueKey('weigh'),
            label: 'Add ${kind.label.toLowerCase()}',
            icon: kind == _Kind.weight ? Icons.monitor_weight_rounded : Icons.straighten_rounded,
            onTap: () => openSheet(context, _MeasureSheet(kind: kind, day: day)),
            fill: s.action,
            ink: s.actionInk,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in _Kind.values)
                PillChoice(key: ValueKey('measure-${k.name}'), label: k.label, selected: k == kind, onTap: () => setState(() => kind = k)),
            ],
          ),
        ),
        if (now == null && kind == _Kind.waist)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
            child: Text(
              'Measure it halfway between the lowest rib and the top of the hip bone, after breathing out. It tells more about belly fat '
              'than the weight does.',
              style: anek(18, color: s.ink, height: 1.3),
            ),
          ),
        if (now != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (change != null) Text(together(change), style: anek(18, weight: 600, color: s.ink)),
                if (healthy != null) Text(together(healthy), style: anek(18, color: s.ink, height: 1.3)),
                const SizedBox(height: 12),
                Pills(options: {for (final v in _Span.values) v: v.label}, value: span, onChanged: (v) => setState(() => span = v)),
                const SizedBox(height: 12),
                if (shown.length < 2)
                  Text(
                    shown.isEmpty ? 'Nothing was entered in this time.' : 'The curve begins with the second ${kind.label.toLowerCase()}.',
                    style: anek(17, color: s.soft),
                  )
                else ...[
                  Text(
                    pressed == null ? 'Press a point to see it.' : '${pressed.day.shortLabel}: ${kind.show(pressed.amount)}',
                    key: const ValueKey('weight-words'),
                    style: anek(18, weight: pressed == null ? 400 : 700, color: s.ink),
                  ),
                  const SizedBox(height: 6),
                  picture(
                    'weight-curve',
                    'Curve of ${shown.length} ${kind.many}, from ${kind.show(shown.first.amount)} on ${shown.first.day.label} '
                        'to ${kind.show(shown.last.amount)} on ${shown.last.day.label}',
                    200,
                    (axis) => _CurvePainter(axis, shown, pressed, kind.one, line: s.ink, soft: s.soft, ground: s.ground, gold: s.gold),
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
                  picture('calories-columns', pictureInWords(calories), 150, (axis) {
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

const _below = 26.0, _top = 10.0;

class _CurvePainter extends CustomPainter {
  _CurvePainter(
    this.axis,
    this.shown,
    this.pressed,
    this.one, {
    required this.line,
    required this.soft,
    required this.ground,
    required this.gold,
  });
  final DayAxis axis;
  final List<Measured> shown;
  final Measured? pressed;
  final int one;
  final Color line, soft, ground, gold;

  @override
  void paint(Canvas canvas, Size size) {
    final (low, high) = curveScale(shown.map((w) => w.amount), one);
    double y(int amount) => _top + (high - amount) / (high - low) * (size.height - _below - _top);
    Offset of(Measured w) => Offset(axis.x(w.day), y(w.amount));
    // At most five lines, on whole kilograms or centimetres.
    final step = math.max(1, ((high - low) / (4 * one)).ceil()) * one;
    for (var at = low; at <= high; at += step) {
      paintLine(canvas, size, y(at), '${at ~/ one}', soft);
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

class _MeasureSheet extends ConsumerStatefulWidget {
  const _MeasureSheet({required this.kind, required this.day});
  final _Kind kind;
  final Day day;
  @override
  ConsumerState<_MeasureSheet> createState() => _MeasureSheetState();
}

class _MeasureSheetState extends ConsumerState<_MeasureSheet> {
  late final _Kind kind = widget.kind;
  late final bool weight = kind == _Kind.weight;
  late final Day today = ref.read(todayProvider);
  late Day day = widget.day > today ? today : widget.day;
  late final _text = TextEditingController(text: _there());
  String? _problem;
  bool _saving = false, _typed = false;

  /// What is there for the chosen day.
  int? get _here => weight
      ? ref.read(weightsProvider).value?.where((w) => w.day == day).firstOrNull?.grams
      : ref.read(waistsProvider).value?.where((w) => w.day == day).firstOrNull?.mm;
  String _there() => switch (_here) {
    final amount? => (amount / kind.one).toStringAsFixed(1),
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
          Text(kind.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Named(
            weight ? 'Weight in kilograms' : 'Waist in centimetres',
            child: TextField(
              stylusHandwritingEnabled: false, // PenWriting does this
              key: ValueKey(kind.name),
              controller: _text,
              keyboardType: const NumberOrPen(decimal: true),
              selectAllOnFocus: true,
              textInputAction: TextInputAction.done,
              style: style,
              decoration: InputDecoration(
                suffixText: kind.unit,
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
              final amount = weight ? parseWeight(_text.text) : parseWaist(_text.text), store = ref.read(foodStore);
              amount == null
                  ? setState(
                      () => _problem = weight
                          ? 'Write a weight in kilograms, such as 72.4.'
                          : 'Write the waist in centimetres, such as 84.5.',
                    )
                  : _do(() => weight ? store.weigh(day, amount) : store.measureWaist(day, amount));
            },
            child: const Text('Save'),
          ),
          if (_here != null)
            QuietButton(
              name: 'unweigh',
              label: 'Delete the ${kind.name} of this day',
              icon: Icons.delete_rounded,
              danger: true,
              onTap: () => _do(() => weight ? ref.read(foodStore).unweigh(day) : ref.read(foodStore).unmeasureWaist(day)),
            ),
        ],
      ),
    );
  }
}

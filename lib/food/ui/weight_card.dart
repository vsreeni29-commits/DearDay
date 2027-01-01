import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/pen.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/weight.dart';
import '../state.dart';
import 'fields.dart';

enum _Span {
  month('A month', 30),
  quarter('3 months', 91),
  year('A year', 365);

  const _Span(this.label, this.days);
  final String label;
  final int days;
}

/// The owner's weight as a curve. It shows numbers and has no opinion about them.
class WeightCard extends ConsumerStatefulWidget {
  const WeightCard({super.key});
  @override
  ConsumerState<WeightCard> createState() => _WeightCardState();
}

class _WeightCardState extends ConsumerState<WeightCard> {
  _Span span = _Span.quarter;

  /// The weight that was pressed in the curve.
  Weighed? _pressed;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), day = ref.watch(shownDay), all = ref.watch(weightsProvider).value;
    if (all == null) return const SizedBox.shrink();
    final now = latestOn(all, day), change = changeWords(all, day), from = day.add(1 - span.days);
    final shown = [
      for (final w in all)
        if (w.day >= from && w.day <= day) w,
    ];
    final pressed = shown.contains(_pressed) ? _pressed : null;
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
                  LayoutBuilder(
                    builder: (context, box) {
                      final curve = WeightCurve(shown: shown, from: from, until: day, size: Size(box.maxWidth, 200));
                      void at(Offset p) => setState(() => _pressed = curve.nearest(p.dx));
                      return Semantics(
                        label:
                            'Curve of ${shown.length} weights, from ${weightLabel(shown.first.grams)} on ${shown.first.day.label} '
                            'to ${weightLabel(shown.last.grams)} on ${shown.last.day.label}',
                        child: GestureDetector(
                          key: const ValueKey('weight-curve'),
                          excludeFromSemantics: true, // the words above say what is in it
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (d) => at(d.localPosition),
                          onHorizontalDragStart: (d) => at(d.localPosition),
                          onHorizontalDragUpdate: (d) => at(d.localPosition),
                          child: CustomPaint(
                            size: curve.size,
                            painter: _CurvePainter(curve, pressed, line: s.ink, soft: s.soft, ground: s.ground, gold: s.gold),
                          ),
                        ),
                      );
                    },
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

/// Where the weights stand in a picture of [size]. Days without a weight keep their room.
class WeightCurve {
  WeightCurve({required this.shown, required this.from, required this.until, required this.size});
  final List<Weighed> shown;
  final Day from, until;
  final Size size;
  static const left = 44.0, below = 26.0, _top = 10.0, _right = 10.0;
  late final (int, int) scale = weightScale(shown.map((w) => w.grams));

  double x(Day day) => left + (day.number - from.number) / math.max(1, until.number - from.number) * (size.width - left - _right);
  double y(int grams) => _top + (scale.$2 - grams) / (scale.$2 - scale.$1) * (size.height - below - _top);
  Offset of(Weighed w) => Offset(x(w.day), y(w.grams));
  Weighed nearest(double at) => shown.reduce((a, b) => (x(b.day) - at).abs() < (x(a.day) - at).abs() ? b : a);
}

class _CurvePainter extends CustomPainter {
  _CurvePainter(this.curve, this.pressed, {required this.line, required this.soft, required this.ground, required this.gold});
  final WeightCurve curve;
  final Weighed? pressed;
  final Color line, soft, ground, gold;

  @override
  void paint(Canvas canvas, Size size) {
    void write(String text, Offset at, {bool right = false, bool middle = false}) {
      final t = TextPainter(
        text: TextSpan(
          text: text,
          style: anek(15, color: soft),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final x =
          at.dx -
          (right
              ? t.width
              : middle
              ? t.width / 2
              : 0);
      t.paint(canvas, Offset(x.clamp(0, math.max(0, size.width - t.width)), at.dy - t.height / 2));
      t.dispose();
    }

    final (low, high) = curve.scale;
    final grid = Paint()..color = soft.withValues(alpha: .35);
    // At most five lines, on whole kilograms.
    final step = math.max(1, ((high - low) / 4000).ceil()) * 1000;
    for (var g = low; g <= high; g += step) {
      final y = curve.y(g);
      canvas.drawRect(Rect.fromLTRB(WeightCurve.left, y - .5, size.width, y + .5), grid);
      write('${g ~/ 1000}', Offset(WeightCurve.left - 10, y), right: true);
    }
    final bottom = size.height - 9;
    write(curve.from.shortLabel.substring(4), Offset(WeightCurve.left, bottom));
    write(curve.until.shortLabel.substring(4), Offset(size.width, bottom), right: true);

    final points = [for (final w in curve.shown) curve.of(w)];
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
      final p = curve.of(w);
      canvas
        ..drawCircle(p, 11, Paint()..color = line)
        ..drawCircle(p, 8, Paint()..color = gold);
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) => true;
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

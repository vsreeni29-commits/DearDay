import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/day.dart';
import '../rules/needs.dart';
import '../rules/nutrients.dart';
import '../rules/when.dart';
import '../state.dart';
import 'chart.dart';
import 'fields.dart';
import 'nutrient_list.dart';
import 'targets_form.dart';

/// Where a nutrient of the shown day came from, and how it was on the days before.
Future<void> openNutrient(BuildContext context, WidgetRef ref, Nutrient nutrient) =>
    openPanel<void>(context, _NutrientPanel(nutrient: nutrient));

const _days = 14;

class _NutrientPanel extends ConsumerWidget {
  const _NutrientPanel({required this.nutrient});
  final Nutrient nutrient;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), text = Theme.of(context).textTheme, n = nutrient;
    final day = ref.watch(shownDay), food = ref.watch(shownFood) ?? DayOfFood(const []), target = ref.watch(shownTargets)[n];
    final total = food.total(n), sources = food.sources(n);
    final range = (day.add(1 - _days), day), entries = ref.watch(foodDays(range)).value ?? const <Entry>[];
    final days = lastDays(entries, day, _days, n), usual = usualDay(days, day);
    final person = ref.watch(personsProvider).value?.on(day), most = safeMost(n, person?.ageOn(day) ?? 30);
    return Panel(
      title: n.label,
      children: [
        Text(
          total.amount == null ? 'Not measured' : n.show(total.amount!),
          style: anek(44, weight: 750, width: 108, color: s.ink, height: 1.05),
        ),
        Text(day == ref.watch(todayProvider) ? 'Today' : day.label, style: text.bodyLarge),
        if (target case final t?) ...[
          const SizedBox(height: 10),
          Meter(part: t.part(total.amount), over: t.over(total.amount)),
          const SizedBox(height: 4),
          Text(together(t.fulfilled(total.amount)), style: anek(18, weight: 600, color: s.ink)),
          const SizedBox(height: 4),
          Text(t.why == null ? 'Your own number.' : '${t.why}.', style: text.bodySmall),
        ] else if (person?.aim != null)
          if (Plan.without[n] case final why?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('No target: $why', style: text.bodyLarge),
            ),
        if (most != null && [total.amount, usual?.amount].any((a) => a != null && a > most))
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              together('More than ${n.show(most)} every day over a long time can harm (American table). A single day is no danger.'),
              style: anek(18, weight: 650, color: Theme.of(context).colorScheme.error, height: 1.3),
            ),
          ),
        const SizedBox(height: 10),
        QuietButton(
          name: 'set-target',
          label: target == null ? 'Set a target' : 'Change the target',
          icon: Icons.flag_rounded,
          onTap: () => openTargets(context, only: n),
        ),
        if (sources.isNotEmpty) ...[
          const FieldLabel('Where it came from'),
          Column(
            key: const ValueKey('sources'),
            children: [
              for (final x in sources)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      WordsAndNumber(
                        words: Text.rich(
                          TextSpan(
                            text: x.entry.name,
                            style: anek(18, weight: 600, color: s.ink, height: 1.2),
                            children: [
                              TextSpan(
                                text: '  ${x.entry.amount.label}',
                                style: anek(16, color: s.soft),
                              ),
                            ],
                          ),
                        ),
                        number: Text('${n.show(x.amount)}, ${(x.share * 100).round()}%', style: anek(18, weight: 650, color: s.ink)),
                      ),
                      const SizedBox(height: 5),
                      Meter(part: x.share),
                    ],
                  ),
                ),
            ],
          ),
        ],
        if (total.missing.isNotEmpty) ...[
          const FieldLabel('Not measured for'),
          Text(total.missing.map((e) => e.name).toSet().join(', '), style: text.bodyLarge),
          const SizedBox(height: 4),
          Text('The real sum may be higher.', style: text.bodySmall),
        ],
        const FieldLabel('The last two weeks'),
        if (usual != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              together(
                'On an average day: ${n.show(usual.amount)}'
                '${target == null ? '' : ', ${target.percent(usual.amount)}% of it'}. '
                'From the ${usual.days == 1 ? 'one day' : '${usual.days} days'} before with entries.',
              ),
              style: text.bodyLarge,
            ),
          ),
        _LastDays(nutrient: n, days: days, target: target?.amount),
      ],
    );
  }
}

/// A column for each day. A paler one means that something was not measured.
class _LastDays extends StatefulWidget {
  const _LastDays({required this.nutrient, required this.days, required this.target});
  final Nutrient nutrient;
  final List<({Day day, Total? total})> days;
  final double? target;
  @override
  State<_LastDays> createState() => _LastDaysState();
}

class _LastDaysState extends State<_LastDays> {
  late int on = widget.days.length - 1;

  String _words(({Day day, Total? total}) d) => d.total == null
      ? 'nothing entered'
      : d.total!.amount == null
      ? 'not measured'
      : '${widget.nutrient.show(d.total!.amount!)}${d.total!.complete ? '' : ', not complete'}';

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), all = widget.days, shown = all[on];
    void show(int i) => setState(() => on = i.clamp(0, all.length - 1));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${shown.day.shortLabel}: ${_words(shown)}',
          key: const ValueKey('last-days-words'),
          style: anek(19, weight: 650, color: s.ink, height: 1.25),
        ),
        const SizedBox(height: 8),
        Semantics(
          slider: true,
          label: 'Day',
          value: '${shown.day.shortLabel}, ${_words(shown)}',
          increasedValue: all[math.min(on + 1, all.length - 1)].day.shortLabel,
          decreasedValue: all[math.max(on - 1, 0)].day.shortLabel,
          onIncrease: () => show(on + 1),
          onDecrease: () => show(on - 1),
          excludeSemantics: true,
          child: LayoutBuilder(
            builder: (context, box) {
              void at(Offset p) => show((p.dx / box.maxWidth * all.length).floor());
              return GestureDetector(
                key: const ValueKey('last-days'),
                excludeFromSemantics: true, // the words above say what is in it
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => at(d.localPosition),
                onHorizontalDragStart: (d) => at(d.localPosition),
                onHorizontalDragUpdate: (d) => at(d.localPosition),
                child: CustomPaint(
                  size: Size(box.maxWidth, 170),
                  painter: _Columns(
                    days: all,
                    on: on,
                    target: widget.target,
                    ink: s.ink,
                    soft: s.soft,
                    gold: s.gold,
                    ground: Theme.of(context).colorScheme.surface,
                  ),
                ),
              );
            },
          ),
        ),
        if (all.any((d) => d.total != null && !d.total!.complete))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Hollow columns: something eaten that day was not measured.', style: Theme.of(context).textTheme.bodySmall),
          ),
      ],
    );
  }
}

class _Columns extends CustomPainter {
  _Columns({
    required this.days,
    required this.on,
    required this.target,
    required this.ink,
    required this.soft,
    required this.gold,
    required this.ground,
  });
  final List<({Day day, Total? total})> days;
  final int on;
  final double? target;
  final Color ink, soft, gold, ground;

  @override
  void paint(Canvas canvas, Size size) {
    const below = 26.0;
    final h = size.height - below, each = size.width / days.length, wide = math.min(each - 6, 26.0);
    final most = [for (final d in days) d.total?.amount ?? 0, target ?? 0].reduce(math.max);
    for (final (i, d) in days.indexed) {
      final x = (i + .5) * each;
      if (i == on) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(i * each, 0, each, size.height), const Radius.circular(10)),
          Paint()..color = gold.withValues(alpha: .45),
        );
      }
      if (d.total?.amount case final v? when v > 0 && most > 0) {
        final top = h - math.max(3, v / most * (h - 10));
        paintColumn(canvas, Rect.fromLTRB(x - wide / 2, top, x + wide / 2, h), ink, whole: d.total!.complete);
      }
      paintWords(
        canvas,
        size,
        d.day.weekdayName[0],
        Offset(x, h + 14),
        color: i == on ? ink : soft,
        weight: i == on ? 750 : 500,
        align: TextAlign.center,
      );
    }
    canvas.drawRect(Rect.fromLTWH(0, h, size.width, 1.5), Paint()..color = soft);
    if (target case final t? when t > 0 && most > 0) {
      final y = h - t / most * (h - 10);
      for (var x = 0.0; x < size.width; x += 12) {
        canvas
          ..drawRect(Rect.fromLTWH(x, y - 2, 7, 4), Paint()..color = ground)
          ..drawRect(Rect.fromLTWH(x, y - 1, 7, 2), Paint()..color = ink);
      }
    }
  }

  @override
  bool shouldRepaint(_Columns old) => true;
}

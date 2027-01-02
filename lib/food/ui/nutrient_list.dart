import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../theme/sky.dart';
import '../rules/day.dart';
import '../rules/needs.dart';
import '../rules/nutrients.dart';
import '../rules/targets.dart';
import '../state.dart';
import 'fields.dart';
import 'nutrient_sheet.dart';

/// Everything beside the big five, down to choline and selenium.
class NutrientList extends ConsumerWidget {
  const NutrientList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), food = ref.watch(shownFood), targets = ref.watch(shownTargets);
    if (food == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PaneTitle(title: 'What is in it', below: 'Press one to see where it came from'),
        if (food.entries.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
            child: Text(
              'Add what you ate, and vitamins, minerals, choline and the kinds of fat are added up here.',
              style: anek(18, color: s.ink, height: 1.3),
            ),
          )
        else ...[
          if (targets.isNotEmpty) _DayStands(food: food, targets: targets),
          for (final g in NutrientGroup.values.skip(1)) _Group(group: g, food: food, targets: targets),
        ],
        const SizedBox(height: 10),
      ],
    );
  }
}

/// How the whole day stands, before the single numbers.
class _DayStands extends StatelessWidget {
  const _DayStands({required this.food, required this.targets});
  final DayOfFood food;
  final Map<Nutrient, Target> targets;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), day = fulfilment(targets, (n) => food.total(n).amount);
    if (day.of == 0 && day.over.isEmpty) return const SizedBox.shrink();
    String name(Nutrient n) => n.label.startsWith('Vitamin') || n.label.startsWith('Omega') ? n.label : n.label.toLowerCase();
    return Padding(
      key: const ValueKey('day-stands'),
      padding: const EdgeInsets.fromLTRB(22, 2, 22, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (day.of > 0) ...[
            Text('${day.reached} of ${day.of} targets reached', style: anek(21, weight: 750, color: s.ink, height: 1.25)),
            const SizedBox(height: 5),
            Meter(part: day.reached / day.of),
            const SizedBox(height: 6),
          ],
          if (day.behind.isNotEmpty)
            Text(
              'Furthest behind: ${day.behind.take(3).map((n) => '${name(n)} ${targets[n]!.percent(food.total(n).amount!)}%').join(', ')}',
              style: anek(18, color: s.ink, height: 1.3),
            ),
          if (day.over.isNotEmpty)
            Text(
              'Over the limit: ${day.over.map(name).join(', ')}',
              style: anek(18, weight: 650, color: Theme.of(context).colorScheme.error, height: 1.3),
            ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.group, required this.food, required this.targets});
  final NutrientGroup group;
  final DayOfFood food;
  final Map<Nutrient, Target> targets;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), all = Nutrient.of(group);
    Widget row(Nutrient n) => _NutrientRow(nutrient: n, food: food, target: targets[n]);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
            child: Semantics(
              header: true,
              child: Text(group.label, style: anek(20, weight: 700, color: s.ink)),
            ),
          ),
          LayoutBuilder(
            builder: (context, box) {
              if (box.maxWidth < 2 * 250 * MediaQuery.textScalerOf(context).scale(1)) {
                return Column(children: [for (final n in all) row(n)]);
              }
              // Read down the first column, then down the second.
              final half = (all.length + 1) ~/ 2;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  for (final part in [all.take(half), all.skip(half)]) Expanded(child: Column(children: [for (final n in part) row(n)])),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NutrientRow extends ConsumerWidget {
  const _NutrientRow({required this.nutrient, required this.food, required this.target});
  final Nutrient nutrient;
  final DayOfFood food;
  final Target? target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context),
        total = food.total(nutrient),
        missing = total.missing.length,
        over = target?.over(total.amount) ?? false;
    final below = [
      if (target case final t?) together(t.fulfilled(total.amount)),
      if (missing > 0 && total.amount != null) '$missing ${missing == 1 ? 'food' : 'foods'} not measured',
    ];
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          key: ValueKey('nutrient-${nutrient.name}'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => openNutrient(context, ref, nutrient),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  WordsAndNumber(
                    words: Text(nutrient.label, style: anek(18, color: s.ink, height: 1.2)),
                    number: Text(
                      total.amount == null ? 'Not measured' : nutrient.show(total.amount!),
                      style: total.amount == null ? anek(16, color: s.soft) : anek(18, weight: 700, color: s.ink),
                    ),
                  ),
                  if (target case final t? when total.amount != null) ...[
                    const SizedBox(height: 4),
                    Meter(part: t.part(total.amount), over: over),
                  ],
                  if (below.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        below.join('. '),
                        style: anek(16, weight: over ? 650 : 400, color: over ? Theme.of(context).colorScheme.error : s.soft, height: 1.2),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How much of a target is there.
class Meter extends StatelessWidget {
  const Meter({super.key, required this.part, this.over = false});
  final double part;
  final bool over;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: 7,
        child: DecoratedBox(
          decoration: BoxDecoration(color: s.soft.withValues(alpha: .28), borderRadius: BorderRadius.circular(4)),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: part.clamp(0, 1),
            child: DecoratedBox(
              decoration: BoxDecoration(color: over ? Theme.of(context).colorScheme.error : s.ink, borderRadius: BorderRadius.circular(4)),
            ),
          ),
        ),
      ),
    );
  }
}

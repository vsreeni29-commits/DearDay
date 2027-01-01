import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/state.dart';
import '../../theme/sky.dart';
import '../rules/nutrients.dart';
import '../rules/targets.dart';
import '../state.dart';
import 'fields.dart';

/// The owner's own daily targets. With [only] it asks for that one alone.
Future<void> openTargets(BuildContext context, WidgetRef ref, {Nutrient? only}) => openPanel<void>(context, _TargetsForm(only: only));

/// What most people want to stay below. Everyone can choose the other way.
const _below = {
  Nutrient.energy,
  Nutrient.sugar,
  Nutrient.saturated,
  Nutrient.trans,
  Nutrient.cholesterol,
  Nutrient.sodium,
  Nutrient.caffeine,
  Nutrient.alcohol,
};

class _TargetsForm extends ConsumerStatefulWidget {
  const _TargetsForm({required this.only});
  final Nutrient? only;
  @override
  ConsumerState<_TargetsForm> createState() => _TargetsFormState();
}

class _TargetsFormState extends ConsumerState<_TargetsForm> {
  late final today = ref.read(todayProvider);

  /// The targets as they count today.
  late final before = {...?ref.read(targetsProvider).value?.on(today)};
  late final amounts = {for (final t in before.values) t.nutrient: t.amount!};
  late final kinds = {for (final n in Nutrient.values) n: before[n]?.kind ?? (_below.contains(n) ? TargetKind.atMost : TargetKind.atLeast)};
  late final _open = {NutrientGroup.main, for (final n in before.keys) n.group};
  final _wrong = <Nutrient>{};
  String? _problem;
  bool _saving = false;

  Future<void> _save() async {
    if (_wrong.isNotEmpty) return setState(() => _problem = 'One of the numbers cannot be read.');
    if (_saving) return;
    _saving = true;
    final store = ref.read(foodStore);
    final changed = [
      for (final n in Nutrient.values)
        if (amounts[n] != before[n]?.amount || amounts[n] != null && kinds[n] != before[n]?.kind) Target(n, today, kinds[n]!, amounts[n]),
    ];
    final done = await stored(() => store.setTargets(changed));
    _saving = done;
    if (!mounted) return;
    done ? Navigator.pop(context) : setState(() => _problem = notStored);
  }

  Widget _field(Nutrient n) {
    final s = SkyScope.of(context), kind = kinds[n]!;
    void turn() => setState(() => kinds[n] = kind == TargetKind.atLeast ? TargetKind.atMost : TargetKind.atLeast);
    return Padding(
      key: ValueKey('targets-${n.name}'),
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: NumberField(
              name: 'target-${n.name}',
              label: n.label,
              unit: n.unit,
              value: amounts[n],
              onChanged: (v, wrong) {
                wrong ? _wrong.add(n) : _wrong.remove(n);
                v == null ? amounts.remove(n) : amounts[n] = v;
              },
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 124 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
            child: Semantics(
              button: true,
              label: '${n.label}: ${kind.label.toLowerCase()}',
              excludeSemantics: true,
              onTap: turn,
              child: OutlinedButton(
                key: ValueKey('kind-${n.name}'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 60),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  side: BorderSide(color: s.ink.withValues(alpha: .6), width: 2),
                ),
                onPressed: turn,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        kind.label,
                        textAlign: TextAlign.center,
                        style: anek(18, weight: 700, color: s.ink),
                      ),
                    ),
                    Icon(Icons.swap_vert_rounded, size: 20, color: s.ink),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme, only = widget.only;
    return Panel(
      title: only == null ? 'Your daily targets' : 'Target for ${only.label.toLowerCase()}',
      problem: _problem,
      action: 'Save',
      onAction: _save,
      children: [
        Text(
          'Type in what you or your doctor decided. Leave empty what you do not want to follow. '
          'They count from today on, and earlier days keep what they had.',
          style: text.bodyLarge,
        ),
        const SizedBox(height: 18),
        if (only != null)
          _field(only)
        else
          for (final g in NutrientGroup.values) ...[
            if (g != NutrientGroup.main)
              More(
                name: 'targets-${g.name}',
                label: g.label,
                open: _open.contains(g),
                onTap: () => setState(() => _open.contains(g) ? _open.remove(g) : _open.add(g)),
              ),
            if (_open.contains(g)) ...[if (g != NutrientGroup.main) const SizedBox(height: 8), for (final n in Nutrient.of(g)) _field(n)],
          ],
      ],
    );
  }
}

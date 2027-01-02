import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/state.dart';
import '../../theme/sky.dart';
import '../rules/needs.dart';
import '../rules/nutrients.dart';
import '../rules/targets.dart';
import '../state.dart';
import 'aim_form.dart';
import 'fields.dart';

/// The daily targets: what was worked out, and the owner's own numbers above it. With [only] it asks for that one alone.
Future<void> openTargets(BuildContext context, {Nutrient? only}) async {
  final page = lasting(context);
  if (await openPanel<bool>(context, _TargetsForm(only: only)) == true && page.mounted) await openAim(page);
}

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

  /// The owner's own targets as they count today, and below them what was worked out.
  late final before = {...?ref.read(targetsProvider).value?.on(today)};
  late final person = ref.read(personsProvider).value?.on(today);
  late final Map<Nutrient, Target> worked = (person == null ? null : planFor(person!, own: before).plan?.targets) ?? const {};
  late final amounts = {for (final t in before.values) t.nutrient: t.amount!};
  late final kinds = {
    for (final n in Nutrient.values) n: before[n]?.kind ?? worked[n]?.kind ?? (_below.contains(n) ? TargetKind.atMost : TargetKind.atLeast),
  };
  late final _open = {NutrientGroup.main, for (final n in before.keys) n.group};
  final _wrong = <Nutrient>{};
  String? _problem;
  bool _saving = false;

  /// Closes the form, and goes on to the goal when that was pressed.
  Future<void> _save({bool toAim = false}) async {
    if (_wrong.isNotEmpty) return setState(() => _problem = 'One of the numbers cannot be read.');
    if (_saving) return;
    _saving = true;
    final store = ref.read(foodStore);
    final changed = [
      for (final n in Nutrient.values)
        if (amounts[n] != before[n]?.amount || amounts[n] != null && kinds[n] != before[n]?.kind) Target(n, today, kinds[n]!, amounts[n]),
    ];
    final done = changed.isEmpty || await stored(() => store.setTargets(changed));
    _saving = done;
    if (!mounted) return;
    done ? Navigator.pop(context, toAim) : setState(() => _problem = notStored);
  }

  /// From now on nothing is worked out any more.
  Future<void> _ownOnly() async {
    if (_saving) return;
    _saving = true;
    final store = ref.read(foodStore), was = person!, page = lasting(context);
    final done = await stored(() => store.savePerson(was.stopping(today)));
    _saving = done;
    if (!mounted) return;
    if (!done) return setState(() => _problem = notStored);
    Navigator.pop(context);
    if (!page.mounted) return;
    say(page, 'Only the numbers you type in count now.', undo: () => store.savePerson(was.copyWith(from: today)));
  }

  Widget _goal(Person? p) {
    final s = SkyScope.of(context), aim = p?.aim;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (aim != null)
            Text(
              '${aim.label}${aim == Aim.keep ? '' : ', ${p!.pace.label.toLowerCase()}'}',
              style: anek(22, weight: 750, color: s.ink, height: 1.2),
            ),
          QuietButton(
            name: 'aim',
            label: aim == null ? 'Work them out from my goal' : 'Change the goal',
            icon: Icons.auto_graph_rounded,
            onTap: () => _save(toAim: true),
          ),
        ],
      ),
    );
  }

  Widget _field(Nutrient n) {
    final s = SkyScope.of(context), kind = kinds[n]!, out = worked[n];
    // Without a number of one's own there is nothing to turn around in what was worked out.
    final free = out == null || amounts[n] != null;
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
              hint: out == null ? null : n.number(out.amount!),
              help: out == null ? null : together('Worked out: ${n.show(out.amount!)}. ${out.why}.'),
              onChanged: (v, wrong) => setState(() {
                wrong ? _wrong.add(n) : _wrong.remove(n);
                v == null ? amounts.remove(n) : amounts[n] = v;
                if (v == null && out != null) kinds[n] = out.kind;
              }),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 124 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
            child: Semantics(
              button: true,
              label: '${n.label}: ${kind.label.toLowerCase()}',
              excludeSemantics: true,
              enabled: free,
              onTap: free ? turn : null,
              child: OutlinedButton(
                key: ValueKey('kind-${n.name}'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 60),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  side: BorderSide(color: free ? s.ink.withValues(alpha: .6) : Colors.transparent, width: 2),
                ),
                onPressed: free ? turn : null,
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
                    if (free) Icon(Icons.swap_vert_rounded, size: 20, color: s.ink),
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
        if (only == null) _goal(person),
        Text(
          worked.isEmpty
              ? 'Type in what you or your doctor decided. Leave empty what you do not want to follow. '
                    'They count from today on, and earlier days keep what they had.'
              : 'A number that you type in counts instead of the worked-out one, until you take it out again. '
                    'It counts from today on, and earlier days keep what they had.',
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
        if (only == null && worked.isNotEmpty) ...[
          const SizedBox(height: 10),
          QuietButton(name: 'own-only', label: 'Use only my own numbers', icon: Icons.edit_rounded, onTap: _ownOnly),
        ],
      ],
    );
  }
}

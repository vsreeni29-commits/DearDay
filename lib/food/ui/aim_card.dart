import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/state.dart';
import '../../core/settings.dart';
import '../../theme/sky.dart';
import '../rules/needs.dart';
import '../rules/nutrients.dart';
import '../state.dart';
import 'aim_form.dart';
import 'fields.dart';

/// What the Food page asks about the targets: the goal when there is none yet, and later whether new ones may take the place of the old.
class AimCard extends ConsumerWidget {
  const AimCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(shownDay) != ref.watch(todayProvider)) return const SizedBox.shrink();
    if (ref.watch(aimUnasked)) {
      return Offer(
        key: const ValueKey('aim-card'),
        margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
        text:
            'What are you aiming for? Say it once with your weight, height, age and days, '
            'and the app works out your calories, protein, vitamins and minerals.',
        buttons: {
          'Not now': () => ref.read(settingsStore).write({SettingsStore.aimLater: 'yes'}),
          'Work out my targets': () => openAim(context),
        },
      );
    }
    final p = ref.watch(proposalProvider);
    return p == null ? const SizedBox.shrink() : _NewTargets(p);
  }
}

/// Old and new targets side by side. Nothing changes until a button is pressed.
class _NewTargets extends ConsumerStatefulWidget {
  const _NewTargets(this.proposal);
  final Proposal proposal;
  @override
  ConsumerState<_NewTargets> createState() => _NewTargetsState();
}

class _NewTargetsState extends ConsumerState<_NewTargets> {
  bool _saving = false;

  Future<void> _do(Future<void> Function() work) async {
    if (_saving) return;
    _saving = true;
    final done = await stored(work);
    _saving = false;
    if (!done && mounted) say(context, notStored);
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), p = widget.proposal, today = ref.watch(todayProvider), store = ref.watch(foodStore);
    final own = ref.watch(targetsProvider).value?.on(today) ?? const {};
    final words = anek(18, weight: 600, color: s.goldInk, height: 1.3);
    final changed = [
      if (p.next case final next?)
        for (final n in Nutrient.values)
          if (!own.containsKey(n))
            if ((p.now.targets[n]?.amount, next.targets[n]?.amount) case (final was, final will) when was != will) (n, was, will),
    ];
    final main = changed.where((c) => c.$1.group == NutrientGroup.main), rest = changed.where((c) => c.$1.group != NutrientGroup.main);
    String show(Nutrient n, double? amount) => amount == null ? 'None' : together(n.show(amount));
    Widget cell(String text, {bool strong = false, bool end = true}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: LayoutBuilder(
        builder: (context, box) => Text(
          text,
          textAlign: end ? TextAlign.right : TextAlign.left,
          style: wholeWords(context, text, anek(18, weight: strong ? 800 : 550, color: s.goldInk, height: 1.2), box.maxWidth),
        ),
      ),
    );
    Widget button(String label, VoidCallback onTap) => TextButton(
      onPressed: onTap,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: anek(18, weight: 750, color: s.goldInk),
      ),
    );
    return Container(
      key: const ValueKey('new-targets'),
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
      decoration: BoxDecoration(color: s.gold, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(together(p.next == null ? '${p.reason} ${p.problem}' : p.reason), style: words),
          if (changed.isNotEmpty) ...[
            const SizedBox(height: 8),
            Table(
              columnWidths: const {0: FlexColumnWidth(1.25), 1: FlexColumnWidth(), 2: FlexColumnWidth()},
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(children: [cell('', end: false), cell('Until now'), cell('New')]),
                for (final (n, was, will) in main)
                  TableRow(children: [cell(n.label, end: false), cell(show(n, was)), cell(show(n, will), strong: true)]),
              ],
            ),
            if (rest.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${rest.length == 1 ? 'One more changes' : '${rest.length} more change'} with them: '
                  '${rest.map((c) => '${c.$1.label} ${show(c.$1, c.$3)}').join(', ')}.',
                  style: anek(16, weight: 500, color: s.goldInk, height: 1.3),
                ),
              ),
          ],
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.end,
            children: [
              button(
                'Keep the old ones',
                () => _do(() => store.decline(ref.read(personsProvider).value!.on(today)!, p.person.grams, today)),
              ),
              p.next == null
                  ? button('Choose another goal', () => openAim(context))
                  : button('Use the new ones', () => _do(() => store.savePerson(p.person))),
            ],
          ),
        ],
      ),
    );
  }
}

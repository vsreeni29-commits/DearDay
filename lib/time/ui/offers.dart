import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/plan.dart';
import '../state.dart';

/// Something the app offers. Nothing happens until a button is pressed.
class _Offer extends StatelessWidget {
  const _Offer({required this.text, required this.buttons});
  final String text;
  final Map<String, VoidCallback> buttons;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 6, 14, 8),
      padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
      decoration: BoxDecoration(color: s.gold, borderRadius: BorderRadius.circular(24)),
      // The buttons move below the words when there is no room beside them.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 6, 8, 6),
            child: Text(text, style: anek(17, weight: 600, color: s.goldInk, height: 1.25)),
          ),
          Align(
            widthFactor: 1,
            heightFactor: 1,
            alignment: Alignment.centerRight,
            child: Wrap(
              alignment: WrapAlignment.end,
              children: [
                for (final MapEntry(key: label, value: onTap) in buttons.entries)
                  TextButton(
                    onPressed: onTap,
                    style: const ButtonStyle(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: anek(18, weight: 750, color: s.goldInk),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Offered when the day no longer goes as planned.
class RestOffer extends ConsumerWidget {
  const RestOffer({super.key, required this.plan});
  final DayPlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rest = plan.rest;
    if (rest == null) return const SizedBox.shrink();
    return _Offer(
      text: rest.why == Why.late ? 'Running late' : 'Finished early',
      buttons: {
        'Plan the rest from now': () async {
          await ref.read(timeStore).planRest(plan.day, plan.setup, rest);
          if (context.mounted) say(context, 'What is left now starts from ${clock(rest.start)}.');
        },
      },
    );
  }
}

/// Offers to bring unfinished tasks from earlier days to today.
class LeftoverOffer extends ConsumerWidget {
  const LeftoverOffer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final left = ref.watch(leftovers).value ?? const <Task>[];
    if (left.isEmpty || ref.watch(shownDay) != ref.watch(todayProvider)) return const SizedBox.shrink();
    return _Offer(
      text: left.length == 1 ? '1 task left from before' : '${left.length} tasks left from before',
      buttons: {
        'Choose': () => openPanel<void>(context, _Leftovers(tasks: left)),
        'Bring to today': () => bringToday(ref, left),
      },
    );
  }
}

Future<void> bringToday(WidgetRef ref, List<Task> tasks) {
  final today = ref.read(todayProvider);
  return ref.read(timeStore).move(tasks, today, start: firstStart(today, ref.read(nowSource)(), ref.read(partsProvider)));
}

class _Leftovers extends ConsumerStatefulWidget {
  const _Leftovers({required this.tasks});
  final List<Task> tasks;
  @override
  ConsumerState<_Leftovers> createState() => _LeftoversState();
}

class _LeftoversState extends ConsumerState<_Leftovers> {
  late final Set<String> chosen = {for (final t in widget.tasks) t.id};

  Future<void> _save() async {
    final bring = [
      for (final t in widget.tasks)
        if (chosen.contains(t.id)) t,
    ];
    await bringToday(ref, bring);
    await ref.read(timeStore).leave([
      for (final t in widget.tasks)
        if (!chosen.contains(t.id)) t,
    ]);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), all = chosen.length == widget.tasks.length;
    return Panel(
      title: 'Unfinished tasks',
      action: chosen.isEmpty ? 'Leave them all' : (all ? 'Bring all to today' : 'Bring ${chosen.length} to today'),
      onAction: _save,
      children: [
        Text(
          'Ticked tasks move to today. The others stay on their own day and are not offered again.',
          style: anek(18, color: s.ink, height: 1.3),
        ),
        const SizedBox(height: 10),
        for (final t in widget.tasks)
          CheckboxListTile(
            key: ValueKey('left-${t.id}'),
            value: chosen.contains(t.id),
            onChanged: (on) => setState(() => on! ? chosen.add(t.id) : chosen.remove(t.id)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            secondary: EmojiTile(emoji: t.emoji, colour: t.colour),
            title: Text(t.name, style: anek(20, weight: 650, color: s.ink)),
            subtitle: Text('${t.day.shortLabel}, ${lengthLabel(t.length)}', style: anek(16, color: s.soft)),
          ),
      ],
    );
  }
}

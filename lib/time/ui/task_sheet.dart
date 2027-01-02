import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/length_field.dart';
import '../../app/links.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/day_plan.dart';
import '../rules/plan.dart';
import '../state.dart';
import 'questions.dart';
import 'task_editor.dart';

void toggleTask(WidgetRef ref, Task t) => ref.read(timeStore).tick(t, done: !t.done, minute: minuteOn(t.day, ref.read(nowSource)()));

/// "Does not fit today"
String doesNotFit(DayPlan day) => day.now != null ? 'Does not fit today' : 'Does not fit on ${day.day.weekdayName}';

/// "Took 50 min, estimate 35 min"
String realLine(Task t) => t.realLength == null
    ? 'Done, estimate ${lengthLabel(t.length)}'
    : 'Took ${lengthLabel(t.realLength!)}, estimate ${lengthLabel(t.length)}';

Future<void> openTask(BuildContext context, Task task) => openSheet(context, _TaskSheet(first: task));

/// One task with everything that can be done to it.
class _TaskSheet extends ConsumerWidget {
  const _TaskSheet({required this.first});
  final Task first;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme, large = MediaQuery.textScalerOf(context).scale(16) > 21;
    final plan = ref.watch(dayPlan(first.day));
    final t = plan?.tasks.where((x) => x.id == first.id).firstOrNull ?? first, slot = plan?.slotOf(t);
    final store = ref.read(timeStore), g = t.guess;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(22, isWide(context) ? 24 : 0, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmojiTile(emoji: t.emoji, colour: t.colour, size: 66),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(header: true, child: Text(t.name, style: text.headlineSmall)),
                    const SizedBox(height: 2),
                    if (plan != null)
                      Text(
                        slot == null ? doesNotFit(plan) : '${t.day.shortLabel}, ${clockRange(slot.from, slot.to)}',
                        style: text.bodyMedium,
                      ),
                    Text(
                      'Estimate ${lengthLabel(t.length)}, from ${g.optimistic}, ${g.likely} and ${g.pessimistic} min',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const ValueKey('task-done'),
            onPressed: () => toggleTask(ref, t),
            icon: Icon(t.done ? Icons.undo_rounded : Icons.check_rounded),
            label: Text(t.done ? 'Mark as not done' : 'Mark as done'),
          ),
          if (!t.done && plan != null && slot == null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const ValueKey('task-next-day'),
              onPressed: () async {
                final root = Navigator.of(context).context;
                Navigator.pop(context);
                await moveToNextDay(root, ref, t);
              },
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text('Move to ${t.day.add(1).weekdayName}'),
            ),
          ],
          if (t.done) ...[
            const SizedBox(height: 18),
            LengthField(
              label: 'Really took',
              help: 'If you want to compare',
              value: t.realLength,
              from: t.length,
              last: true,
              onChanged: (m) => store.setReal(t, m),
            ),
          ],
          if (slot != null) WriteAbout(day: t.day, spans: spansOfTask(t, slot), done: t.done),
          const SizedBox(height: 10),
          // Under each other when large text leaves no room for whole words.
          Flex(
            direction: large ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: large ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
            children: [
              for (final button in [
                TextButton.icon(
                  key: const ValueKey('task-edit'),
                  onPressed: () {
                    final root = Navigator.of(context).context;
                    Navigator.pop(context);
                    openPanel<void>(root, TaskEditor(day: t.day, editing: t));
                  },
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Change'),
                ),
                TextButton.icon(
                  key: const ValueKey('task-remove'),
                  onPressed: () async {
                    final yes = await askChoice(
                      context,
                      title: 'Remove ${t.name}?',
                      body: 'It will be gone from ${t.day.shortLabel}.',
                      answers: {true: 'Remove it'},
                    );
                    if (yes != true) return;
                    await ref.read(planner).remove(t);
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: Icon(Icons.delete_rounded, color: Theme.of(context).colorScheme.error),
                  label: Text('Remove', style: anek(18, weight: 700, color: Theme.of(context).colorScheme.error)),
                ),
              ])
                large ? button : Expanded(child: button),
            ],
          ),
        ],
      ),
    );
  }
}

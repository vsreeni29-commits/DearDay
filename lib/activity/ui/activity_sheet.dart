import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/model.dart';
import '../rules/schedule.dart';
import '../store.dart';
import 'activity_editor.dart';
import 'tiles.dart';

/// Shows one activity with everything that can be done to it.
Future<void> openActivity(BuildContext context, WidgetRef ref, Occurrence o) {
  final day = ref.read(shownSchedule)?.dayOf(o) ?? o.anchor;
  final sheet = _ActivitySheet(day: day, first: o);
  return isWide(context)
      ? showDialog(
          context: context,
          builder: (_) => Dialog(
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: sheet),
          ),
        )
      : showModalBottomSheet(context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true, builder: (_) => sheet);
}

class _ActivitySheet extends ConsumerWidget {
  const _ActivitySheet({required this.day, required this.first});
  final Day day;
  final Occurrence first;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final schedule = ref.watch(scheduleProvider(windowFor(day))).value;
    final o = schedule?.on(day).where((x) => x.key == first.key).firstOrNull ?? first;
    final store = ref.read(activityStore);
    final routine = schedule?.data.routines.where((r) => r.id == o.routineId).firstOrNull;
    final overlaps = schedule == null ? null : findOverlaps(schedule.between(day.add(-1), day.add(1)))[o.key];
    final done = o.mark == Mark.done, skipped = o.mark == Mark.skipped;
    final warning = overlapLine(overlaps), large = MediaQuery.textScalerOf(context).scale(16) > 21;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(22, isWide(context) ? 24 : 0, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmojiTile(emoji: o.details.emoji, colour: o.details.colour, size: 66),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(header: true, child: Text(o.details.name, style: text.headlineSmall)),
                    const SizedBox(height: 2),
                    Text('${day.shortLabel}, ${clockRange(o.details.start, o.details.end)}', style: text.bodyMedium),
                    Text([lengthLabel(o.details.length), if (routine != null) 'part of ${routine.name}'].join(', '), style: text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          if (o.details.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(o.details.note, style: text.bodyLarge),
            ),
          if (warning != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(warning, style: text.titleSmall),
            ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const ValueKey('done'),
            onPressed: () => store.mark(o, done ? Mark.open : Mark.done),
            icon: Icon(done ? Icons.undo_rounded : Icons.check_rounded),
            label: Text(done ? 'Mark as not done' : 'Mark as done'),
          ),
          const SizedBox(height: 10),
          if (done)
            _ActualTime(o: o)
          else
            OutlinedButton(
              key: const ValueKey('skip'),
              onPressed: () => store.mark(o, skipped ? Mark.open : Mark.skipped),
              child: Text(skipped ? 'Bring it back' : 'Skip it this time'),
            ),
          const SizedBox(height: 10),
          // Under each other when large text leaves no room for whole words.
          Flex(
            direction: large ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: large ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
            children: [
              for (final button in [
                TextButton.icon(
                  key: const ValueKey('edit'),
                  onPressed: () {
                    final root = Navigator.of(context).context;
                    Navigator.pop(context);
                    openPanel<void>(root, ActivityEditor(day: day, value: _onDay(o), editing: o));
                  },
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Change'),
                ),
                TextButton.icon(
                  key: const ValueKey('remove'),
                  onPressed: () => _remove(context, store, o),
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

  /// A one-off is stored again under the day it shows on, so count from that day.
  Details _onDay(Occurrence o) => o.repeats ? o.details : Changes(start: o.from - day.number * minutesInDay).applyTo(o.details);

  Future<void> _remove(BuildContext context, ActivityStore store, Occurrence o) async {
    final scope = o.repeats
        ? await askScope(context, title: 'Remove ${o.details.name} from which days?', day: day)
        : await askChoice(
            context,
            title: 'Remove ${o.details.name}?',
            body: 'It will be gone from ${day.shortLabel}.',
            answers: {Scope.thisDay: 'Remove it'},
          );
    if (scope == null) return;
    await store.remove(o, scope);
    if (context.mounted) Navigator.pop(context);
  }
}

/// When it really happened. The plan stays as it was.
class _ActualTime extends ConsumerWidget {
  const _ActualTime({required this.o});
  final Occurrence o;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final start = o.actualStart ?? o.details.start, length = o.actualLength ?? o.details.length;
    void save(int start, int length) => ref.read(activityStore).mark(o, Mark.done, actualStart: start, actualLength: length);
    final fields = [
      FieldButton(
        key: const ValueKey('actual-start'),
        label: 'Really started',
        value: clock(start),
        onTap: () async {
          final t = await pickTime(context, start, help: 'Really started at');
          if (t == null) return;
          // The closest such time to the plan, so 11:50 pm for a midnight plan stays on that night.
          final plan = o.details.start;
          var s = plan + (t - plan) % minutesInDay;
          if (s - plan > minutesInDay ~/ 2) s -= minutesInDay;
          save(s, length);
        },
      ),
      FieldButton(
        key: const ValueKey('actual-end'),
        label: 'Really ended',
        value: clock(start + length),
        onTap: () async {
          final t = await pickTime(context, start + length, help: 'Really ended at');
          if (t == null) return;
          final l = (t - start) % minutesInDay;
          if (l > 0) save(start, l);
        },
      ),
    ];
    return MediaQuery.textScalerOf(context).scale(16) > 22
        ? Column(children: [fields[0], const SizedBox(height: 10), fields[1]])
        : Row(
            children: [
              Expanded(child: fields[0]),
              const SizedBox(width: 10),
              Expanded(child: fields[1]),
            ],
          );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../core/busy.dart';
import '../../core/day_time.dart';
import '../rules/day_plan.dart';
import '../rules/plan.dart';
import '../state.dart';

/// "today only", or "Wednesday only"
String _only(DayPlan day) => day.now != null ? 'today only' : '${day.day.weekdayName} only';

/// Works out a change. Asks about each activity in the way: move it as well, for this day, or continue after it.
/// Null when the owner cancels or nothing changes.
Future<Change?> askActivities(BuildContext context, DayPlan day, Change? Function({Set<String> move, Set<String> keep}) work) async {
  final move = <String>{}, keep = <String>{}, told = <Busy, int>{};
  while (true) {
    final change = work(move: move, keep: keep), b = change?.asks;
    if (b == null) {
      if (change != null && context.mounted) _tell(context, change, told);
      return change;
    }
    // Its new time when the ones after it make room. Each of those is asked about next.
    final others = {
      for (final x in day.busy)
        if (x.movable && !keep.contains(x.id)) x.id,
    };
    final to = work(move: others, keep: keep)?.activities[b.id];
    if (to == null) {
      keep.add(b.id);
      continue;
    }
    if (!context.mounted) return null;
    final answer = await askChoice(
      context,
      title: 'Move ${b.name} too?',
      body: 'It is planned from ${clockRange(b.from, b.to)} and is in the way.',
      answers: {true: 'Move it to ${clock(to)}, ${_only(day)}', false: 'Keep it, and continue after it'},
    );
    if (answer == null) return null;
    (answer ? move : keep).add(b.id);
    if (answer) told[b] = to;
  }
}

/// A later answer can change where an earlier activity goes. Says so, instead of leaving the first time standing.
void _tell(BuildContext context, Change change, Map<Busy, int> told) {
  final lines = [
    for (final MapEntry(key: b, value: to) in told.entries)
      if (change.activities[b.id] case final at when at != to)
        at == null ? '${b.name} stays at ${clock(b.from)}. There is no room for it later.' : '${b.name} moves to ${clock(at)}.',
  ];
  if (lines.isNotEmpty) say(context, lines.join(' '));
}

enum _Answer { free, push, choose }

/// Puts [t] at [from]. When something is there already, says what and lets the owner choose.
/// Null when the owner cancels.
Future<Change?> askPlace(BuildContext context, DayPlan day, Task t, int from) async {
  while (true) {
    final there = day.there(t, from);
    if (there.isEmpty) return day.place(t, from);
    final free = day.freeFrom(t, from), now = day.now == from, start = now ? 'now' : 'at ${clock(from)}';
    final taken = there.any((e) => e.from <= from);
    if (!context.mounted) return null;
    final answer = await askChoice(
      context,
      title: taken ? '${clock(from)} is taken' : 'Not enough free time at ${clock(from)}',
      body: [
        for (final e in there.take(3))
          '${e.slot?.task.name ?? e.busy!.name}, ${clockRange(e.from, e.to)}${day.now != null && e.from <= day.now! && day.now! < e.to ? ', is on now' : ''}',
        if (there.length > 3) 'and ${there.length - 3} more',
        if (!taken) '${t.name} takes ${lengthLabel(t.length)}.',
      ].join('\n'),
      answers: {
        if (free != null) _Answer.free: 'Next free slot, ${clock(free)}',
        if (there.any((e) => e.open != null || (e.busy?.movable ?? false))) _Answer.push: 'Start $start and push the others',
        _Answer.choose: 'Choose another time',
      },
    );
    if (answer == null || !context.mounted) return null;
    switch (answer) {
      case _Answer.free:
        return day.place(t, free);
      case _Answer.push:
        final change = await askActivities(
          context,
          day,
          ({move = const {}, keep = const {}}) => day.place(t, from, move: move, keep: keep),
        );
        if (change != null) return change;
      case _Answer.choose:
        final picked = await pickTime(context, from, help: 'Start ${t.name} at');
        if (picked != null) from = day.minute(picked);
    }
    if (!context.mounted) return null;
  }
}

/// Changes the order or the times of [day], after asking about every activity in the way.
/// False when nothing changed.
Future<bool> rearrange(
  BuildContext context,
  WidgetRef ref,
  DayPlan day,
  Change? Function({Set<String> move, Set<String> keep}) work,
) async {
  final save = ref.read(planner).save, change = await askActivities(lasting(context), day, work);
  if (change == null) return false;
  await save(change);
  return true;
}

/// Moves a task that does not fit to the next day.
Future<void> moveToNextDay(BuildContext context, WidgetRef ref, Task t) async {
  final to = t.day.add(1), plans = ref.read(planner);
  await plans.bring([t], to);
  final slot = (await plans.read(to)).slotOf(t);
  if (!context.mounted) return;
  say(
    context,
    slot == null
        ? '${t.name} does not fit on ${to.weekdayName} either.'
        : '${t.name} is now on ${to.weekdayName}, ${clockRange(slot.from, slot.to)}.',
  );
}

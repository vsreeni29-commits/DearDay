import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../core/busy.dart';
import '../../core/day_time.dart';

/// How long a task may take, in minutes: if all goes well, usually, and if things go wrong.
@immutable
class Guess {
  const Guess(this.optimistic, this.likely, this.pessimistic);
  final int optimistic, likely, pessimistic;

  /// PERT: (optimistic + 4 x most likely + pessimistic) / 6, rounded up to a whole minute.
  int get estimate => (optimistic + 4 * likely + pessimistic + 5) ~/ 6;

  /// Why these times cannot be right, or null. A time that is not known yet is no problem.
  static String? problem(int? optimistic, int? likely, int? pessimistic) {
    final known = [?optimistic, ?likely, ?pessimistic];
    if (known.any((m) => m < 1)) return 'Each time must be at least 1 minute.';
    if (known.any((m) => m > minutesInDay)) return 'A task can take 24 hours at most.';
    if (likely != null && optimistic != null && optimistic > likely) return 'The optimistic time is longer than the most likely time.';
    if (likely != null && pessimistic != null && likely > pessimistic) return 'The pessimistic time is shorter than the most likely time.';
    if (optimistic != null && pessimistic != null && optimistic > pessimistic) {
      return 'The pessimistic time is shorter than the optimistic time.';
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is Guess && other.optimistic == optimistic && other.likely == likely && other.pessimistic == pessimistic;
  @override
  int get hashCode => Object.hash(optimistic, likely, pessimistic);
}

@immutable
class Task {
  const Task({
    required this.id,
    required this.day,
    required this.name,
    required this.emoji,
    required this.colour,
    required this.guess,
    this.done = false,
    this.doneAt,
    this.realLength,
    this.heldFrom,
    this.heldLength,
  });
  final String id;
  final Day day;
  final String name, emoji;
  final int colour;
  final Guess guess;
  final bool done;

  /// When it was ticked, in minutes from the day's midnight.
  final int? doneAt;

  /// How long it really took, if that was entered.
  final int? realLength;

  /// Where a finished task stays after the rest was planned again.
  final int? heldFrom, heldLength;

  int get length => guess.estimate;

  Task hold(int from, int length) => Task(
    id: id,
    day: day,
    name: name,
    emoji: emoji,
    colour: colour,
    guess: guess,
    done: done,
    doneAt: doneAt,
    realLength: realLength,
    heldFrom: from,
    heldLength: length,
  );
}

/// How one day is planned.
@immutable
class PlanDay {
  const PlanDay({required this.start, this.pause = 0, this.around = true, this.fill = false});

  /// Minutes from the day's midnight.
  final int start;

  /// Minutes kept free between two tasks.
  final int pause;

  /// Whether to work around the day's activities, and whether a smaller task may use a gap
  /// that is too short for a more important one.
  final bool around, fill;

  PlanDay from(int start) => PlanDay(start: start, pause: pause, around: around, fill: fill);

  @override
  bool operator ==(Object other) =>
      other is PlanDay && other.start == start && other.pause == pause && other.around == around && other.fill == fill;
  @override
  int get hashCode => Object.hash(start, pause, around, fill);
}

/// A task with its place in the day.
@immutable
class Slot {
  const Slot(this.task, this.from, this.to);
  final Task task;
  final int from, to;
  bool get pastMidnight => to > minutesInDay;
}

class Plan {
  const Plan(this.slots, this.unplaced);

  /// In time order.
  final List<Slot> slots;

  /// Tasks that need more time in one go than any gap has.
  final List<Task> unplaced;

  int? get ends => slots.isEmpty ? null : slots.map((s) => s.to).reduce(math.max);

  /// Minutes of planned work.
  int get work => slots.fold(0, (sum, s) => sum + s.to - s.from);

  /// Open tasks that run past midnight.
  int get late => slots.where((s) => s.pastMidnight && !s.task.done).length;
}

/// Gives every task one unbroken stretch, the most important first. [tasks] are in order of importance.
/// When working around activities, nothing may end after [limit].
Plan layOut({required List<Task> tasks, required PlanDay setup, List<Busy> busy = const [], required int limit}) {
  final slots = <Slot>[], unplaced = <Task>[];
  final taken = <(int, int)>[
    if (setup.around)
      for (final b in busy)
        if (b.to > b.from) (b.from, b.to),
  ];
  for (final t in tasks) {
    if (t.heldFrom case final from?) {
      final to = from + (t.heldLength ?? 0);
      slots.add(Slot(t, from, to));
      if (to > from) taken.add((from, to));
    }
  }
  var earliest = setup.start;
  for (final t in tasks) {
    if (t.heldFrom != null) continue;
    final from = _fit(earliest, t.length, taken);
    if (setup.around && from + t.length > limit) {
      unplaced.add(t);
      continue;
    }
    final to = from + t.length;
    slots.add(Slot(t, from, to));
    if (setup.fill) {
      taken.add((from - setup.pause, to + setup.pause));
    } else {
      earliest = to + setup.pause;
    }
  }
  return Plan(
    slots..sort((a, b) => a.from != b.from ? a.from.compareTo(b.from) : tasks.indexOf(a.task).compareTo(tasks.indexOf(b.task))),
    unplaced,
  );
}

/// The first moment from [start] on with [length] free minutes in one go.
int _fit(int start, int length, List<(int, int)> taken) {
  for (final (from, to) in taken..sort((a, b) => a.$1.compareTo(b.$1))) {
    if (to <= start) continue;
    if (from >= start + length) break;
    start = to;
  }
  return start;
}

enum Why { late, early }

/// What planning the rest of the day from now would do.
class Rest {
  const Rest(this.why, this.start, this.held);
  final Why why;
  final int start;

  /// Where each finished task stays: its start and length.
  final Map<String, (int, int)> held;
}

/// Offered when the day no longer goes as planned and planning again would change something. Otherwise null.
Rest? restFromNow({required List<Task> tasks, required PlanDay setup, List<Busy> busy = const [], required int limit, required int now}) {
  final plan = layOut(tasks: tasks, setup: setup, busy: busy, limit: limit);
  final open = [
        for (final s in plan.slots)
          if (!s.task.done) s,
      ],
      done = [
        for (final s in plan.slots)
          if (s.task.done) s,
      ];
  if (open.isEmpty) return null;
  final next = open.first;
  final late = open.any((s) => s.to <= now) || done.any((d) => d.from < next.from && d.task.doneAt != null && d.task.doneAt! > next.from);
  final early = !late && next.from > now && done.any((d) => d.from < next.from && d.to > now);
  if (!late && !early) return null;

  (int, int) past(Slot s) {
    final from = math.min(s.from, now);
    return (from, math.min(s.to, now) - from);
  }

  final held = {
    for (final s in done)
      if (s.task.heldFrom == null) s.task.id: past(s),
    for (final t in plan.unplaced)
      if (t.done) t.id: (now, 0),
  };
  final again = layOut(
    tasks: [for (final t in tasks) held[t.id] == null ? t : t.hold(held[t.id]!.$1, held[t.id]!.$2)],
    setup: setup.from(now),
    busy: busy,
    limit: limit,
  );
  final was = {for (final s in open) s.task.id: s.from};
  final moves = again.slots.any((s) => !s.task.done && was[s.task.id] != s.from);
  return moves ? Rest(late ? Why.late : Why.early, now, held) : null;
}

/// When a new plan starts, until the owner chooses: the next quarter hour today, 9 am on another day.
int firstStart(Day day, DateTime now, DayParts parts) {
  if (day != parts.dayOf(now)) return math.max(540, parts.morning);
  return ((minuteOn(day, now)) / 15).ceil() * 15;
}

/// Minutes from the day's midnight to [now].
int minuteOn(Day day, DateTime now) => (Day.of(now).number - day.number) * minutesInDay + now.hour * 60 + now.minute;

/// The whole list after the open tasks were dragged into the order [open]. Finished tasks keep their places.
List<String> reordered(List<String> all, {required Set<String> done, required List<String> open}) {
  final next = open.iterator;
  return [for (final id in all) done.contains(id) ? id : (next..moveNext()).current];
}

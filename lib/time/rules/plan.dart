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
    this.at,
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

  /// Its own start, in minutes from the day's midnight. It never starts sooner, and later only when
  /// something needs its place. Null when it follows directly after the one before it.
  final int? at;
  final bool done;

  /// When it was ticked, in minutes from the day's midnight.
  final int? doneAt;

  /// How long it really took, if that was entered.
  final int? realLength;

  /// Where a finished task stays after the rest was planned again.
  final int? heldFrom, heldLength;

  int get length => guess.estimate;

  Task startingAt(int? at) => _with(at, heldFrom, heldLength);
  Task hold(int from, int length) => _with(at, from, length);

  Task _with(int? at, int? heldFrom, int? heldLength) => Task(
    id: id,
    day: day,
    name: name,
    emoji: emoji,
    colour: colour,
    guess: guess,
    at: at,
    done: done,
    doneAt: doneAt,
    realLength: realLength,
    heldFrom: heldFrom,
    heldLength: heldLength,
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

  /// Tasks that do not fit into the day any more.
  final List<Task> unplaced;

  int? get ends => slots.isEmpty ? null : slots.map((s) => s.to).reduce(math.max);

  /// Minutes of planned work.
  int get work => slots.fold(0, (sum, s) => sum + s.to - s.from);

  /// Open tasks that run past midnight.
  int get late => slots.where((s) => s.pastMidnight && !s.task.done).length;
}

/// Gives every task one unbroken stretch, the most important first. [tasks] are in order of importance.
/// Nothing ends after [limit], when the next day starts.
Plan layOut({required List<Task> tasks, required PlanDay setup, List<Busy> busy = const [], required int limit}) {
  final slots = <Slot>[], unplaced = <Task>[], day = Layout(setup, busy: busy, limit: limit);
  for (final t in tasks) {
    if (t.heldFrom case final from?) slots.add(day.hold(t, from, t.heldLength ?? 0));
  }
  for (final t in tasks) {
    if (t.heldFrom != null) continue;
    final slot = day.spot(t);
    slot == null ? unplaced.add(t) : slots.add(day.take(slot));
  }
  return Plan(
    slots..sort((a, b) => a.from != b.from ? a.from.compareTo(b.from) : tasks.indexOf(a.task).compareTo(tasks.indexOf(b.task))),
    unplaced,
  );
}

/// Fills a day with tasks, one after the other.
class Layout {
  Layout(this.setup, {List<Busy> busy = const [], required this.limit})
    : _taken = [
        if (setup.around)
          for (final b in busy)
            if (b.to > b.from) (b.from, b.to),
      ];
  final PlanDay setup;
  final int limit;
  final List<(int, int)> _taken;
  int? _end;

  /// Keeps a finished task's place.
  Slot hold(Task t, int from, int length) {
    if (length > 0) _taken.add((from, from + length));
    return Slot(t, from, from + length);
  }

  /// Where [t] goes when it comes next. Null when it does not fit any more.
  Slot? spot(Task t) {
    final wish = t.at ?? setup.start, from = firstFree(math.max(wish, _end ?? wish), t.length, _taken);
    return from + t.length > limit ? null : Slot(t, from, from + t.length);
  }

  Slot take(Slot s) {
    setup.fill ? _taken.add((s.from - setup.pause, s.to + setup.pause)) : _end = s.to + setup.pause;
    return s;
  }
}

/// The first moment from [start] on with [length] free minutes in one go.
int firstFree(int start, int length, Iterable<(int, int)> taken) {
  for (final (from, to) in taken.toList()..sort((a, b) => a.$1.compareTo(b.$1))) {
    if (to <= start) continue;
    if (from >= start + length) break;
    start = to;
  }
  return start;
}

/// When a new plan starts, until the owner chooses: now today, 9 am on another day.
int firstStart(Day day, DateTime now, DayParts parts) => day == parts.dayOf(now) ? minuteOn(day, now) : math.max(540, parts.morning);

/// Minutes from the day's midnight to [now].
int minuteOn(Day day, DateTime now) => (Day.of(now).number - day.number) * minutesInDay + now.hour * 60 + now.minute;

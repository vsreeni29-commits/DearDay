import 'package:flutter/foundation.dart';

import '../../core/day_time.dart';

/// What the owner said about an activity. [open] means nothing yet.
enum Mark { open, done, skipped }

/// The minutes before the start that a reminder can fire.
const reminderLeads = [0, 5, 10, 15, 30, 60];

const activityColours = 6;

/// Everything the owner types for an activity.
@immutable
class Details {
  const Details({
    required this.name,
    required this.emoji,
    required this.colour,
    required this.start,
    required this.length,
    this.note = '',
    this.lead,
  });

  final String name, emoji, note;

  /// Index into the activity colours.
  final int colour;

  /// Minutes from midnight of the date the activity is anchored to. More than
  /// 1440 means after midnight, on the same day in the app.
  final int start;

  /// Minutes. Always between 1 and 1439.
  final int length;

  /// Minutes before the start to remind, or null for no reminder.
  final int? lead;

  int get end => start + length;

  @override
  bool operator ==(Object other) =>
      other is Details &&
      other.name == name &&
      other.emoji == emoji &&
      other.note == note &&
      other.colour == colour &&
      other.start == start &&
      other.length == length &&
      other.lead == lead;
  @override
  int get hashCode => Object.hash(name, emoji, note, colour, start, length, lead);
  @override
  String toString() => '$emoji $name ${clockRange(start, end)}';
}

/// Only the fields that differ from the routine. A null field follows the routine.
@immutable
class Changes {
  const Changes({this.name, this.emoji, this.note, this.colour, this.start, this.length, this.lead});

  factory Changes.between(Details from, Details to) => Changes(
    name: from.name == to.name ? null : to.name,
    emoji: from.emoji == to.emoji ? null : to.emoji,
    note: from.note == to.note ? null : to.note,
    colour: from.colour == to.colour ? null : to.colour,
    start: from.start == to.start ? null : to.start,
    length: from.length == to.length ? null : to.length,
    lead: from.lead == to.lead ? null : to.lead ?? noReminder,
  );

  /// Stored as [lead] when a reminder was switched off.
  static const noReminder = -1;

  final String? name, emoji, note;
  final int? colour, start, length, lead;

  bool get isEmpty => [name, emoji, note, colour, start, length, lead].every((f) => f == null);

  Details applyTo(Details d) => Details(
    name: name ?? d.name,
    emoji: emoji ?? d.emoji,
    note: note ?? d.note,
    colour: colour ?? d.colour,
    start: start ?? d.start,
    length: length ?? d.length,
    lead: lead == null ? d.lead : (lead == noReminder ? null : lead),
  );

  /// These changes with [later] on top.
  Changes plus(Changes later) => Changes(
    name: later.name ?? name,
    emoji: later.emoji ?? emoji,
    note: later.note ?? note,
    colour: later.colour ?? colour,
    start: later.start ?? start,
    length: later.length ?? length,
    lead: later.lead ?? lead,
  );

  /// These changes, except for the fields that [other] sets.
  Changes without(Changes other) => Changes(
    name: other.name == null ? name : null,
    emoji: other.emoji == null ? emoji : null,
    note: other.note == null ? note : null,
    colour: other.colour == null ? colour : null,
    start: other.start == null ? start : null,
    length: other.length == null ? length : null,
    lead: other.lead == null ? lead : null,
  );
}

/// Which weekdays, from when, and until when. Bit 0 of [weekdays] is Monday.
@immutable
class Repeat {
  const Repeat({required this.from, this.until, required this.weekdays});

  static const everyDay = 127, mondayToFriday = 31, weekend = 96;

  final Day from;
  final Day? until;
  final int weekdays;

  bool hasWeekday(int weekday) => weekdays & (1 << (weekday - 1)) != 0;
  bool covers(Day day) => day >= from && (until == null || day <= until!) && hasWeekday(day.weekday);

  @override
  bool operator ==(Object other) => other is Repeat && other.from == from && other.until == until && other.weekdays == weekdays;
  @override
  int get hashCode => Object.hash(from, until, weekdays);
}

@immutable
class OneOff {
  const OneOff({required this.id, required this.day, required this.details, this.mark = Mark.open, this.actualStart, this.actualLength});
  final String id;
  final Day day;
  final Details details;
  final Mark mark;
  final int? actualStart, actualLength;
}

@immutable
class Routine {
  const Routine({required this.id, required this.name, required this.emoji, required this.spans});
  final String id, name, emoji;

  /// Oldest first. A schedule change adds a span, so earlier days keep theirs.
  final List<Repeat> spans;

  bool covers(Day day) => spans.any((s) => s.covers(day));
  Repeat get latest => spans.last;
}

/// One version of a repeated activity. Versions share a [seriesId].
@immutable
class RoutineItem {
  const RoutineItem({required this.id, required this.seriesId, required this.routineId, this.from, this.until, required this.details});
  final String id, seriesId, routineId;
  final Day? from, until;
  final Details details;

  bool validOn(Day day) => (from == null || day >= from!) && (until == null || day <= until!);
}

/// What is special about one series on one date.
@immutable
class ItemDay {
  const ItemDay({
    required this.seriesId,
    required this.day,
    this.cancelled = false,
    this.changes = const Changes(),
    this.mark = Mark.open,
    this.actualStart,
    this.actualLength,
  });
  final String seriesId;
  final Day day;
  final bool cancelled;
  final Changes changes;
  final Mark mark;
  final int? actualStart, actualLength;
}

/// The owner chose [winner] to replace [loser] on every day they share.
@immutable
class Takeover {
  const Takeover({required this.winner, required this.loser, required this.decided});
  final String winner, loser;
  final DateTime decided;
}

/// One activity on one day, ready to show. Or a task of Time that stands among them.
@immutable
class Occurrence {
  const Occurrence({
    this.oneOffId,
    this.seriesId,
    this.taskId,
    this.routineId,
    required this.anchor,
    required this.details,
    this.mark = Mark.open,
    this.actualStart,
    this.actualLength,
    this.estimate,
  }) : assert((oneOffId == null ? 0 : 1) + (seriesId == null ? 0 : 1) + (taskId == null ? 0 : 1) == 1);

  final String? oneOffId, seriesId, routineId;

  /// Set for a task, which only Time can change.
  final String? taskId;

  /// The date that [Details.start] counts from.
  final Day anchor;
  final Details details;
  final Mark mark;
  final int? actualStart, actualLength;

  /// How long a task was meant to take. A finished one can have a shorter place than that.
  final int? estimate;

  bool get isTask => taskId != null;
  bool get repeats => seriesId != null;
  String get key => oneOffId ?? taskId ?? '$seriesId@${anchor.number}';

  /// Minutes as planned.
  int get planned => estimate ?? details.length;

  DateTime get begins => anchor.at(details.start);
  DateTime get ends => anchor.at(details.end);

  /// Minutes on one continuous line, for comparing across days.
  int get from => anchor.number * minutesInDay + details.start;
  int get to => from + details.length;

  bool runningAt(DateTime now) => !now.isBefore(begins) && now.isBefore(ends);
  bool overlaps(Occurrence other) => from < other.to && other.from < to;

  static int byTime(Occurrence a, Occurrence b) {
    final c = a.from.compareTo(b.from);
    return c != 0 ? c : a.key.compareTo(b.key);
  }
}

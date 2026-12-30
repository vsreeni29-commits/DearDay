import '../core/busy.dart';
import '../core/day_time.dart';
import 'rules/model.dart';
import 'rules/schedule.dart';
import 'store.dart';

/// What takes up [day], for modules that plan around the activities. Skipped ones leave their time free.
/// One from the day before that is still going on after this day's Morning has started is there too, but cannot move from here.
List<Busy> busyFrom(Schedule schedule, Day day) => [
  for (final o in schedule.between(day.add(-1), day))
    if (o.mark != Mark.skipped && (schedule.dayOf(o) == day || o.to > day.number * minutesInDay + schedule.parts.morning))
      Busy(
        id: o.key,
        name: o.details.name,
        emoji: o.details.emoji,
        colour: o.details.colour,
        from: o.from - day.number * minutesInDay,
        to: o.to - day.number * minutesInDay,
        movable: o.mark == Mark.open && schedule.dayOf(o) == day,
      ),
];

/// Gives activities of [day] new starts, by the ids that [busyFrom] gave them, in minutes from the day's midnight.
/// Only that day changes. A repeated activity stays as it is on every other day.
Future<void> moveActivities(ActivityStore store, Schedule schedule, Day day, Map<String, int> starts) async {
  for (final o in schedule.on(day)) {
    if (starts[o.key] case final from?) {
      final later = day.number * minutesInDay + from - o.from;
      await store.edit(o, Changes(start: o.details.start + later).applyTo(o.details), Scope.thisDay);
    }
  }
}

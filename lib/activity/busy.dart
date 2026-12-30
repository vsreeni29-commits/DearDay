import '../core/busy.dart';
import '../core/day_time.dart';
import 'rules/model.dart';
import 'rules/schedule.dart';

/// What the day's activities take up, from [day] until two mornings later, for modules that plan around them.
/// Skipped activities leave their time free.
List<Busy> busyFrom(Schedule schedule, Day day) => [
  for (final o in schedule.between(day.add(-1), day.add(2)))
    if (o.mark != Mark.skipped && o.to > day.number * minutesInDay)
      Busy(
        name: o.details.name,
        emoji: o.details.emoji,
        colour: o.details.colour,
        from: o.from - day.number * minutesInDay,
        to: o.to - day.number * minutesInDay,
      ),
];

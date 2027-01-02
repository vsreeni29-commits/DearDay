import '../../core/day_time.dart';
import 'model.dart';
import 'schedule.dart';

/// Everything that stands on a day's page: the activities, and the tasks that are planned for it in Time.
///
/// The tasks are for looking at only. Whoever plans around the activities uses the [schedule], or a task would be in its own way.
class Agenda {
  Agenda(this.schedule, [this.tasks = const {}]);
  final Schedule schedule;

  /// The tasks of each day that have a time.
  final Map<Day, List<Occurrence>> tasks;
  final _days = <Day, List<Occurrence>>{};

  DayParts get parts => schedule.parts;

  /// Everything on [day], earliest first.
  List<Occurrence> on(Day day) => _days[day] ??= switch (tasks[day]) {
    null || [] => schedule.on(day),
    final planned => [...schedule.on(day), ...planned]..sort(Occurrence.byTime),
  };

  List<Occurrence> between(Day first, Day last) => [for (var d = first; d <= last; d = d.add(1)) ...on(d)];
}

import '../activity/rules/model.dart';
import '../activity/rules/schedule.dart';
import '../core/day_time.dart';
import 'planner.dart';
import 'rules/plan.dart';
import 'store.dart';

/// The tasks of every day as they stand among the activities, at the times the Time page gives them.
/// Those that do not fit their day have no time and are left out.
Map<Day, List<Occurrence>> tasksAmong(Map<Day, DayTasks> days, Schedule schedule, DateTime now) => {
  for (final MapEntry(key: day, value: saved) in days.entries)
    if (saved.tasks.isNotEmpty) day: [for (final s in planFor(day, saved, schedule, now).plan.slots) _among(day, s)],
};

Occurrence _among(Day day, Slot s) => Occurrence(
  taskId: s.task.id,
  anchor: day,
  details: Details(name: s.task.name, emoji: s.task.emoji, colour: s.task.colour, start: s.from, length: s.to - s.from),
  mark: s.task.done ? Mark.done : Mark.open,
  estimate: s.task.length,
  actualLength: s.task.realLength,
);

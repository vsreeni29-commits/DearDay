import '../activity/busy.dart';
import '../activity/rules/schedule.dart';
import '../activity/store.dart';
import '../core/day_time.dart';
import 'rules/day_plan.dart';
import 'rules/plan.dart';
import 'store.dart';

/// Puts a day together from its tasks and its activities.
DayPlan planFor(Day day, DayTasks saved, Schedule schedule, DateTime now) {
  final parts = schedule.parts;
  return DayPlan(
    day: day,
    tasks: saved.tasks,
    setup: saved.setup ?? PlanDay(start: firstStart(day, now, parts)),
    busy: busyFrom(schedule, day),
    limit: minutesInDay + parts.morning,
    now: day == parts.dayOf(now) ? minuteOn(day, now) : null,
  );
}

/// Reads whole days, and saves changes to them all at once or not at all.
class Planner {
  Planner(this.tasks, this.activities, {required this.now, required this.parts});
  final TimeStore tasks;
  final ActivityStore activities;
  final DateTime Function() now;
  final DayParts Function() parts;

  /// The day as it is stored at this moment.
  Future<DayPlan> read(Day day) async => planFor(day, await tasks.read(day), await _schedule(day), now());

  Future<Schedule> _schedule(Day day) async => Schedule(await activities.read(day.add(-1), day), parts());

  /// Saves [change]. The tasks in [put] are new or come from another day, where their time stays free.
  Future<void> save(Change change, {List<Task> put = const []}) => tasks.db.transaction(() async {
    final day = change.after.day, ids = {for (final t in put) t.id}, from = {for (final id in ids) ?await tasks.dayOf(id)}..remove(day);
    for (final d in from) {
      await tasks.arrange((await read(d)).without(ids).after);
    }
    if (change.activities.isNotEmpty) await moveActivities(activities, await _schedule(day), day, change.activities);
    await tasks.arrange(change.after, put: put);
  });

  /// Moves open tasks to the first free times of [day]. Nothing that is there moves.
  Future<void> bring(List<Task> all, Day day) => tasks.db.transaction(() async {
    if (all.isEmpty) return;
    var change = Change(await read(day));
    for (final t in all) {
      final task = t.startingAt(null);
      change = change.after.place(task, change.after.firstFreeFor(task));
    }
    await save(change, put: all);
  });

  Future<void> remove(Task t) => tasks.db.transaction(() async {
    await tasks.arrange((await read(t.day)).without({t.id}).after);
    await tasks.remove(t);
  });
}

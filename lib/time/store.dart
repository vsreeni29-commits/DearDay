import 'package:drift/drift.dart';

import '../core/day_time.dart';
import '../core/db/database.dart';
import 'rules/day_plan.dart';
import 'rules/plan.dart';

/// What the owner enters for a task.
typedef TaskDetails = ({String name, String emoji, int colour, Guess guess});

/// One day's tasks, the most important first, and how the day is planned.
class DayTasks {
  const DayTasks(this.tasks, this.setup);
  final List<Task> tasks;

  /// Null until the first task was added or something was chosen.
  final PlanDay? setup;
}

/// The only code that touches the Time tables.
class TimeStore {
  TimeStore(this.db);
  final AppDatabase db;

  // Reading

  /// The day's tasks, again after every change.
  Stream<DayTasks> watch(Day day) => db.onChange({db.tasks, db.planDays}).asyncMap((_) => read(day));

  /// The same for every day from [first] to [last] that has tasks.
  Stream<Map<Day, DayTasks>> watchDays(Day first, Day last) => db.onChange({db.tasks, db.planDays}).asyncMap((_) => readDays(first, last));

  /// Open tasks from days before [today] that the owner was not asked about yet, oldest first.
  Stream<List<Task>> watchLeftovers(Day today) =>
      (db.select(db.tasks)
            ..where((t) => t.day.isSmallerThanValue(today.number) & t.done.not() & t.left.not())
            ..orderBy([(t) => OrderingTerm(expression: t.day), (t) => OrderingTerm(expression: t.position)]))
          .watch()
          .map((rows) => [for (final r in rows) _task(r)]);

  Stream<bool> watchAny() =>
      db.customSelect('SELECT EXISTS(SELECT 1 FROM tasks) AS found', readsFrom: {db.tasks}).watchSingle().map((r) => r.read<bool>('found'));

  Future<DayTasks> read(Day day) =>
      db.transaction(() async => DayTasks([for (final r in await _rows(day)) _task(r)], (await _setups(day, day))[day]));

  Future<Map<Day, DayTasks>> readDays(Day first, Day last) => db.transaction(() async {
    final tasks = <Day, List<Task>>{}, setups = await _setups(first, last);
    for (final r in await _rows(first, last)) {
      (tasks[Day(r.day)] ??= []).add(_task(r));
    }
    return {for (final MapEntry(key: day, value: all) in tasks.entries) day: DayTasks(all, setups[day])};
  });

  Future<Map<Day, PlanDay>> _setups(Day first, Day last) async => {
    for (final r in await (db.select(db.planDays)..where((t) => t.day.isBetweenValues(first.number, last.number))).get())
      Day(r.day): PlanDay(start: r.start, pause: r.pause, around: r.around, fill: r.fill),
  };

  /// In the order of each day's list.
  Future<List<TaskRow>> _rows(Day first, [Day? last]) =>
      (db.select(db.tasks)
            ..where((t) => t.day.isBetweenValues(first.number, (last ?? first).number))
            ..orderBy([(t) => OrderingTerm(expression: t.position), (t) => OrderingTerm(expression: t.createdAt)]))
          .get();

  static Task _task(TaskRow r) => Task(
    id: r.id,
    day: Day(r.day),
    name: r.name,
    emoji: r.emoji,
    colour: r.colour,
    guess: Guess(r.optimistic, r.likely, r.pessimistic),
    at: r.at,
    done: r.done,
    doneAt: r.doneAt,
    realLength: r.realLength,
    heldFrom: r.heldFrom,
    heldLength: r.heldLength,
  );

  // Changing

  /// Adds a task to the end of the list. [start] is when a day begins that has no plan yet.
  Future<void> add(Day day, TaskDetails d, {required int start}) => db.transaction(() async {
    await _begin(day, start);
    await db
        .into(db.tasks)
        .insert(
          TasksCompanion.insert(
            day: day.number,
            position: await _end(day),
            name: d.name,
            emoji: d.emoji,
            colour: d.colour,
            optimistic: d.guess.optimistic,
            likely: d.guess.likely,
            pessimistic: d.guess.pessimistic,
          ),
        );
  });

  Future<void> edit(Task task, TaskDetails d) => _write(
    [task.id],
    TasksCompanion(
      name: Value(d.name),
      emoji: Value(d.emoji),
      colour: Value(d.colour),
      optimistic: Value(d.guess.optimistic),
      likely: Value(d.guess.likely),
      pessimistic: Value(d.guess.pessimistic),
    ),
  );

  Future<void> remove(Task task) => (db.delete(db.tasks)..where((t) => t.id.equals(task.id))).go();

  /// Saves a whole day: the order, the starts, and where finished tasks stay. The tasks in [put] are new
  /// or come from another day, and are saved with everything that was entered.
  Future<void> arrange(DayPlan day, {List<Task> put = const []}) => db.transaction(() async {
    await setUp(day.day, day.setup);
    final fresh = {for (final t in put) t.id};
    for (final (i, t) in day.tasks.indexed) {
      final place = TasksCompanion(position: Value(i), at: Value(t.at), heldFrom: Value(t.heldFrom), heldLength: Value(t.heldLength));
      if (!fresh.contains(t.id)) {
        await _write([t.id], place);
        continue;
      }
      final all = place.copyWith(
        id: Value(t.id),
        day: Value(day.day.number),
        name: Value(t.name),
        emoji: Value(t.emoji),
        colour: Value(t.colour),
        optimistic: Value(t.guess.optimistic),
        likely: Value(t.guess.likely),
        pessimistic: Value(t.guess.pessimistic),
        left: const Value(false),
        updatedAt: Value(DateTime.now()),
      );
      await db.into(db.tasks).insert(all, onConflict: DoUpdate((_) => all));
    }
  });

  /// The day a task is stored on.
  Future<Day?> dayOf(String id) async {
    final row = await (db.select(db.tasks)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : Day(row.day);
  }

  /// Leaves unfinished tasks on their own days, so they are not offered again.
  Future<void> leave(List<Task> tasks) => _write([for (final t in tasks) t.id], const TasksCompanion(left: Value(true)));

  /// Ticks a task at [minute] of its day, or takes the tick away. Nothing else in the plan moves.
  Future<void> tick(Task task, {required bool done, required int minute}) => _write(
    [task.id],
    done
        ? TasksCompanion(done: const Value(true), doneAt: Value(minute))
        : TasksCompanion(
            done: const Value(false),
            doneAt: const Value(null),
            at: task.heldFrom == null ? const Value.absent() : Value(task.heldFrom),
            heldFrom: const Value(null),
            heldLength: const Value(null),
          ),
  );

  /// How long it really took. Null when that is not known.
  Future<void> setReal(Task task, int? minutes) => _write([task.id], TasksCompanion(realLength: Value(minutes)));

  Future<void> setUp(Day day, PlanDay setup) => db.transaction(() async {
    await _begin(day, setup.start);
    await (db.update(db.planDays)..where((t) => t.day.equals(day.number))).write(
      PlanDaysCompanion(
        start: Value(setup.start),
        pause: Value(setup.pause),
        around: Value(setup.around),
        fill: Value(setup.fill),
        updatedAt: Value(DateTime.now()),
      ),
    );
  });

  Future<void> _write(List<String> ids, TasksCompanion change) =>
      (db.update(db.tasks)..where((t) => t.id.isIn(ids))).write(change.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> _begin(Day day, int start) => db
      .into(db.planDays)
      .insert(
        PlanDaysCompanion.insert(day: day.number, start: start),
        mode: InsertMode.insertOrIgnore,
      );

  Future<int> _end(Day day) async => ((await _rows(day)).lastOrNull?.position ?? -1) + 1;
}

import 'package:drift/drift.dart';

import '../core/day_time.dart';
import '../core/db/database.dart';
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
  Stream<DayTasks> watch(Day day) => _onChange().asyncMap((_) => read(day));

  /// Open tasks from days before [today] that the owner was not asked about yet, oldest first.
  Stream<List<Task>> watchLeftovers(Day today) =>
      (db.select(db.tasks)
            ..where((t) => t.day.isSmallerThanValue(today.number) & t.done.not() & t.left.not())
            ..orderBy([(t) => OrderingTerm(expression: t.day), (t) => OrderingTerm(expression: t.position)]))
          .watch()
          .map((rows) => [for (final r in rows) _task(r)]);

  Stream<bool> watchAny() =>
      db.customSelect('SELECT EXISTS(SELECT 1 FROM tasks) AS found', readsFrom: {db.tasks}).watchSingle().map((r) => r.read<bool>('found'));

  Stream<void> _onChange() => db.customSelect('SELECT 1', readsFrom: {db.tasks, db.planDays}).watch();

  Future<DayTasks> read(Day day) => db.transaction(() async {
    final setup = await (db.select(db.planDays)..where((t) => t.day.equals(day.number))).getSingleOrNull();
    return DayTasks([
      for (final r in await _rows(day)) _task(r),
    ], setup == null ? null : PlanDay(start: setup.start, pause: setup.pause, around: setup.around, fill: setup.fill));
  });

  Future<List<TaskRow>> _rows(Day day) =>
      (db.select(db.tasks)
            ..where((t) => t.day.equals(day.number))
            ..orderBy([(t) => OrderingTerm(expression: t.position), (t) => OrderingTerm(expression: t.createdAt)]))
          .get();

  static Task _task(TaskRow r) => Task(
    id: r.id,
    day: Day(r.day),
    name: r.name,
    emoji: r.emoji,
    colour: r.colour,
    guess: Guess(r.optimistic, r.likely, r.pessimistic),
    done: r.done,
    doneAt: r.doneAt,
    realLength: r.realLength,
    heldFrom: r.heldFrom,
    heldLength: r.heldLength,
  );

  // Changing. [start] is when a day begins that has no plan yet.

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

  /// Moves open tasks to the end of another day's list.
  Future<void> move(List<Task> tasks, Day to, {required int start}) => db.transaction(() async {
    if (tasks.isEmpty) return;
    await _begin(to, start);
    var position = await _end(to);
    for (final t in tasks) {
      await _write([t.id], TasksCompanion(day: Value(to.number), position: Value(position++), left: const Value(false)));
    }
  });

  /// Leaves unfinished tasks on their own days, so they are not offered again.
  Future<void> leave(List<Task> tasks) => _write([for (final t in tasks) t.id], const TasksCompanion(left: Value(true)));

  /// Ticks a task at [minute] of its day, or takes the tick away. Nothing else in the plan moves.
  Future<void> tick(Task task, {required bool done, required int minute}) => _write(
    [task.id],
    done
        ? TasksCompanion(done: const Value(true), doneAt: Value(minute))
        : const TasksCompanion(done: Value(false), doneAt: Value(null), heldFrom: Value(null), heldLength: Value(null)),
  );

  /// How long it really took. Null when that is not known.
  Future<void> setReal(Task task, int? minutes) => _write([task.id], TasksCompanion(realLength: Value(minutes)));

  /// Saves the order after the open tasks were dragged into the order [open].
  Future<void> reorder(Day day, List<String> open) => db.transaction(() async {
    final rows = await _rows(day);
    final all = reordered(
      [for (final r in rows) r.id],
      done: {
        for (final r in rows)
          if (!open.contains(r.id)) r.id,
      },
      open: open,
    );
    for (final (i, id) in all.indexed) {
      if (rows[i].id != id || rows[i].position != i) await _write([id], TasksCompanion(position: Value(i)));
    }
  });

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

  /// Lays out the open tasks from [rest]'s start and keeps the finished ones where they are.
  Future<void> planRest(Day day, PlanDay setup, Rest rest) => db.transaction(() async {
    for (final MapEntry(key: id, value: (from, length)) in rest.held.entries) {
      await _write([id], TasksCompanion(heldFrom: Value(from), heldLength: Value(length)));
    }
    await setUp(day, setup.from(rest.start));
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

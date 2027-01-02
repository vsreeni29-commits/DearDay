import 'package:dear_day/activity/rules/model.dart';
import 'package:dear_day/activity/store.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/time/rules/day_plan.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:dear_day/time/store.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final mon = Day.ymd(2027, 1, 4), tue = mon.add(1);

TaskDetails d(String name, [int minutes = 30]) => (name: name, emoji: '📌', colour: 1, guess: Guess(minutes, minutes, minutes));

void main() {
  late AppDatabase db;
  late TimeStore store;
  setUp(() => store = TimeStore(db = AppDatabase(NativeDatabase.memory())));
  tearDown(() => db.close());

  Future<List<Task>> on(Day day) async => (await store.read(day)).tasks;
  Future<void> addAll(Day day, List<String> all) async {
    for (final n in all) {
      await store.add(day, d(n), start: 540);
    }
  }

  test('a task can be added, changed, ticked and removed', () async {
    expect((await store.read(mon)).setup, isNull);
    await store.add(mon, (name: 'Report', emoji: '📄', colour: 3, guess: const Guess(20, 30, 70)), start: 495);
    var t = (await on(mon)).single;
    expect((t.name, t.emoji, t.colour, t.guess, t.length, t.done), ('Report', '📄', 3, const Guess(20, 30, 70), 35, false));
    expect((await store.read(mon)).setup, const PlanDay(start: 495));

    await store.edit(t, d('Final report', 40));
    t = (await on(mon)).single;
    expect((t.name, t.length), ('Final report', 40));

    await store.tick(t, done: true, minute: 550);
    await store.setReal(t, 50);
    t = (await on(mon)).single;
    expect((t.done, t.doneAt, t.realLength), (true, 550, 50));
    await store.tick(t, done: false, minute: 551);
    t = (await on(mon)).single;
    expect((t.done, t.doneAt), (false, null));

    await store.remove(t);
    expect(await on(mon), isEmpty);
  });

  test('many days are read and watched at once, each with its own order and choices', () async {
    await addAll(mon, ['A', 'B']);
    await addAll(tue.add(30), ['Far away']);
    await store.setUp(tue, const PlanDay(start: 600, pause: 10));
    final seen = <Map<Day, DayTasks>>[];
    final listening = store.watchDays(mon.add(-1), tue.add(1)).listen(seen.add);
    await pumpEventQueue();
    expect(
      {
        for (final MapEntry(:key, :value) in seen.last.entries) key: [for (final t in value.tasks) t.name],
      },
      {
        mon: ['A', 'B'],
      },
    );
    expect(seen.last[mon]!.setup, (await store.read(mon)).setup);

    await addAll(tue, ['C']);
    await pumpEventQueue();
    expect(seen.last.keys, {mon, tue});
    expect(seen.last[tue]!.setup, const PlanDay(start: 600, pause: 10));
    await store.tick(seen.last[tue]!.tasks.single, done: true, minute: 700);
    await pumpEventQueue();
    expect(seen.last[tue]!.tasks.single.done, isTrue);
    await listening.cancel();
  });

  test('the first start time stays when more tasks are added later', () async {
    await store.add(mon, d('A'), start: 495);
    await store.add(mon, d('B'), start: 600);
    expect((await store.read(mon)).setup!.start, 495);
    expect((await store.read(tue)).setup, isNull);
  });

  test('the choices for a day are kept, also before the first task', () async {
    const setup = PlanDay(start: 600, pause: 10, around: false, fill: true);
    await store.setUp(mon, setup);
    expect((await store.read(mon)).setup, setup);
    await store.setUp(mon, setup.from(630));
    await store.add(mon, d('A'), start: 495);
    expect((await store.read(mon)).setup, setup.from(630));
  });

  test('a whole day is saved at once: order, own starts and finished tasks, but nothing else', () async {
    await addAll(mon, ['A', 'B', 'C']);
    final [a, b, c] = await on(mon);
    final day = DayPlan(day: mon, tasks: [c.startingAt(900), a.hold(540, 20), b], setup: const PlanDay(start: 530, pause: 5), limit: 1740);
    await store.tick(a, done: true, minute: 560);
    await store.arrange(day);
    final now = await store.read(mon);
    expect(
      [for (final t in now.tasks) (t.name, t.at, t.heldFrom, t.heldLength)],
      [('C', 900, null, null), ('A', null, 540, 20), ('B', null, null, null)],
    );
    expect(now.tasks[1].done, isTrue, reason: 'a tick from a moment ago is not lost');
    expect(now.setup, const PlanDay(start: 530, pause: 5));
  });

  test('a task that is not stored yet is added with the day, one from another day comes with what was entered', () async {
    await addAll(mon, ['A']);
    await addAll(tue, ['B']);
    final a = (await on(mon)).single, b = (await on(tue)).single;
    await store.leave([b]);
    final n = Task(id: 'new', day: mon, name: 'N', emoji: '⭐', colour: 2, guess: const Guess(20, 30, 70), at: 700);
    final changed = Task(id: b.id, day: mon, name: 'B2', emoji: '⭐', colour: 2, guess: const Guess(1, 2, 3));
    await store.arrange(
      DayPlan(day: mon, tasks: [a, n, changed], setup: const PlanDay(start: 540), limit: 1740),
      put: [n, changed],
    );
    expect([for (final t in await on(mon)) (t.name, t.at, t.length)], [('A', null, 30), ('N', 700, 35), ('B2', null, 2)]);
    expect(await on(tue), isEmpty);
    expect([for (final t in await store.watchLeftovers(tue).first) t.name], ['A', 'N', 'B2'], reason: 'moved by hand, so offered again');
  });

  test('unfinished tasks from earlier days are offered until they are brought or left', () async {
    await addAll(mon.add(-3), ['Old']);
    await addAll(mon, ['A', 'B', 'C']);
    await addAll(tue, ['T']);
    await store.tick((await on(mon))[1], done: true, minute: 600);
    Future<List<Task>> left(Day today) => store.watchLeftovers(today).first;
    expect([for (final t in await left(tue)) t.name], ['Old', 'A', 'C']);
    expect([for (final t in await left(mon)) t.name], ['Old'], reason: 'today is not over yet');

    final [old, _, c] = await left(tue);
    await store.leave([old, c]);
    expect([for (final t in await left(tue)) t.name], ['A']);
    expect([for (final t in await left(tue.add(1))) t.name], ['A', 'T']);
  });

  test('taking a tick away lets a finished task go, but keeps its time', () async {
    await addAll(mon, ['A', 'B']);
    final [a, b] = await on(mon);
    await store.tick(a, done: true, minute: 600);
    await store.arrange(DayPlan(day: mon, tasks: [a.hold(540, 30), b], setup: const PlanDay(start: 600), limit: 1740));
    await store.tick((await on(mon)).first, done: false, minute: 610);
    final now = (await on(mon)).first;
    expect((now.done, now.at, now.heldFrom, now.heldLength), (false, 540, null, null));
    await store.tick(b, done: true, minute: 640);
    await store.tick((await on(mon)).last, done: false, minute: 641);
    expect((await on(mon)).last.at, isNull);
  });

  for (final timeFirst in [true, false]) {
    test('Activity and Time both hear about their own changes, ${timeFirst ? 'Time' : 'Activity'} opened first', () async {
      final activities = ActivityStore(db), tasks = <int>[], entries = <int>[];
      void time() => addTearDown(store.watch(mon).listen((x) => tasks.add(x.tasks.length)).cancel);
      void activity() => addTearDown(activities.watch(mon, mon).listen((x) => entries.add(x.oneOffs.length)).cancel);
      timeFirst ? time() : activity();
      await pumpEventQueue();
      timeFirst ? activity() : time();
      await pumpEventQueue();
      await addAll(mon, ['A']);
      await pumpEventQueue();
      expect((tasks.last, entries.last), (1, 0));
      await activities.addOneOff(mon, const Details(name: 'Call', emoji: '📞', colour: 1, start: 540, length: 30));
      await pumpEventQueue();
      expect((tasks.last, entries.last), (1, 1));
    });
  }

  test('screens hear about every change', () async {
    final seen = <int>[], any = <bool>[];
    final a = store.watch(mon).listen((x) => seen.add(x.tasks.length)), b = store.watchAny().listen(any.add);
    await pumpEventQueue();
    await addAll(mon, ['A']);
    await pumpEventQueue();
    await store.setUp(mon, const PlanDay(start: 600));
    await pumpEventQueue();
    expect((seen.first, seen.last), (0, 1));
    expect((any.first, any.last), (false, true));
    await a.cancel();
    await b.cancel();
  });
}

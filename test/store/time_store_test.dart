import 'package:dear_day/activity/rules/model.dart';
import 'package:dear_day/activity/store.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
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
  Future<List<String>> names(Day day) async => [for (final t in await on(day)) t.name];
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

  test('dragging changes the order, and finished tasks keep their places', () async {
    await addAll(mon, ['A', 'B', 'C', 'D']);
    final [a, b, c, e] = await on(mon);
    await store.reorder(mon, [e.id, a.id, b.id, c.id]);
    expect(await names(mon), ['D', 'A', 'B', 'C']);
    await store.tick(a, done: true, minute: 600);
    await store.reorder(mon, [c.id, e.id, b.id]);
    expect(await names(mon), ['C', 'A', 'D', 'B']);
    await store.remove(e);
    await addAll(mon, ['E']);
    expect(await names(mon), ['C', 'A', 'B', 'E'], reason: 'a new task is the least important until it is dragged');
  });

  test('unfinished tasks from earlier days are offered until they are brought or left', () async {
    await addAll(mon.add(-3), ['Old']);
    await addAll(mon, ['A', 'B', 'C']);
    await addAll(tue, ['T']);
    await store.tick((await on(mon))[1], done: true, minute: 600);
    Future<List<Task>> left(Day today) => store.watchLeftovers(today).first;
    expect([for (final t in await left(tue)) t.name], ['Old', 'A', 'C']);
    expect([for (final t in await left(mon)) t.name], ['Old'], reason: 'today is not over yet');

    final [old, a, c] = await left(tue);
    await store.move([a], tue, start: 540);
    await store.leave([old, c]);
    expect(await left(tue), isEmpty);
    expect(await names(tue), ['T', 'A']);
    expect(await names(mon), ['B', 'C']);
    expect([for (final t in await left(tue.add(1))) t.name], ['T', 'A'], reason: 'what was brought and not finished is offered again');
  });

  test('bringing tasks to a day without a plan gives it a start time', () async {
    await addAll(mon, ['A']);
    await store.move(await on(mon), tue, start: 510);
    expect((await store.read(tue)).setup, const PlanDay(start: 510));
    await store.move([], tue.add(1), start: 510);
    expect((await store.read(tue.add(1))).setup, isNull);
  });

  test('planning the rest holds finished tasks, and taking a tick away lets go', () async {
    await addAll(mon, ['A', 'B']);
    await store.tick((await on(mon)).first, done: true, minute: 600);
    final before = await store.read(mon);
    final rest = restFromNow(tasks: before.tasks, setup: before.setup!, limit: 5000, now: 600)!;
    await store.planRest(mon, before.setup!, rest);
    var now = await store.read(mon);
    expect(now.setup!.start, 600);
    expect((now.tasks[0].heldFrom, now.tasks[0].heldLength, now.tasks[1].heldFrom), (540, 30, null));
    final plan = layOut(tasks: now.tasks, setup: now.setup!, limit: 5000);
    expect([for (final s in plan.slots) (s.task.name, s.from)], [('A', 540), ('B', 600)]);
    await store.tick(now.tasks[0], done: false, minute: 610);
    now = await store.read(mon);
    expect((now.tasks[0].heldFrom, now.tasks[0].heldLength), (null, null));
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

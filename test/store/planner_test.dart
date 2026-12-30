import 'package:dear_day/activity/rules/model.dart';
import 'package:dear_day/activity/rules/schedule.dart';
import 'package:dear_day/activity/store.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/time/planner.dart';
import 'package:dear_day/time/rules/day_plan.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:dear_day/time/store.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final tue = Day.ymd(2026, 12, 29), wed = tue.add(1);

void main() {
  late AppDatabase db;
  late TimeStore tasks;
  late ActivityStore activities;
  late Planner planner;
  var now = tue.at(720);
  setUp(() {
    now = tue.at(720);
    db = AppDatabase(NativeDatabase.memory());
    tasks = TimeStore(db);
    activities = ActivityStore(db);
    planner = Planner(tasks, activities, now: () => now, parts: () => DayParts.standard);
  });
  tearDown(() => db.close());

  Task task(String name, int minutes, {Day? day}) =>
      Task(id: name, day: day ?? tue, name: name, emoji: '⭐', colour: 0, guess: Guess(minutes, minutes, minutes));
  Future<void> put(Task t, int? from) async => planner.save((await planner.read(t.day)).place(t, from), put: [t]);
  Future<List<String>> times(Day day) async => [for (final s in (await planner.read(day)).plan.slots) '${s.task.name} ${s.from}-${s.to}'];
  Future<List<Occurrence>> on(Day day) async => Schedule(await activities.read(day, day), DayParts.standard).on(day);
  Future<List<String>> shown(Day day) async => [for (final o in await on(day)) o.details.toString()];
  Details act(String name, int start, int length, {int? lead}) =>
      Details(name: name, emoji: '🍛', colour: 1, start: start, length: length, lead: lead);

  test('today and another day are read with their activities, but never with those of the next day', () async {
    await activities.createRoutine(
      name: 'Daily',
      emoji: '',
      repeat: Repeat(from: tue.add(-7), weekdays: Repeat.everyDay),
      items: [act('Breakfast', 480, 30), act('Sleep', 1350, 420), act('Late film', 1470, 60)],
    );
    final day = await planner.read(tue);
    expect((day.now, day.limit, day.setup.start), (720, 1740, 720));
    expect(
      [for (final b in day.busy) ('${b.name} ${b.from}-${b.to}', b.movable)],
      [('Sleep -90-330', false), ('Breakfast 480-510', true), ('Sleep 1350-1770', true), ('Late film 1470-1530', true)],
      reason: "last night's sleep takes time this morning, but belongs to yesterday",
    );
    expect({for (final b in day.busy) b.id}, hasLength(4));
    final next = await planner.read(wed);
    expect((next.now, next.setup.start), (null, 540));
  });

  test('a skipped activity leaves its time free, and a finished one does not move', () async {
    await activities.addOneOff(tue, act('Call', 780, 30));
    await activities.addOneOff(tue, act('Lunch', 820, 30));
    final [call, lunch] = await on(tue);
    await activities.mark(call, Mark.skipped);
    await activities.mark(lunch, Mark.done);
    expect([for (final b in (await planner.read(tue)).busy) (b.name, b.movable)], [('Lunch', false)]);
  });

  test('moving a repeated activity changes that one day only, and its reminder stays on', () async {
    await activities.createRoutine(
      name: 'Daily',
      emoji: '',
      repeat: Repeat(from: tue.add(-7), weekdays: Repeat.everyDay),
      items: [act('Lunch', 780, 45, lead: 10)],
    );
    await put(task('A', 60), 720);
    final day = await planner.read(tue), n = task('N', 30), lunch = day.busy.single;
    expect(day.place(n, 720).asks, lunch);
    final change = day.place(n, 720, move: {lunch.id});
    expect(change.activities, {lunch.id: 810});
    await planner.save(change, put: [n]);
    expect(await times(tue), ['N 720-750', 'A 750-810']);
    expect(await shown(tue), ['🍛 Lunch 1:30 to 2:15 pm']);
    expect((await on(tue)).single.details.lead, 10);
    expect(await shown(wed), ['🍛 Lunch 1:00 to 1:45 pm']);
    expect(await shown(tue.add(-1)), ['🍛 Lunch 1:00 to 1:45 pm']);
  });

  test('an activity that does not repeat moves on its own day, also after midnight', () async {
    await activities.addOneOff(wed, act('Film', 30, 60));
    expect(await shown(tue), ['🍛 Film 12:30 to 1:30 am'], reason: "half past twelve is still Tuesday's night");
    final day = await planner.read(tue), n = task('N', 30);
    expect(day.busy.single.from, 1470);
    final change = day.place(n, 1480, move: {day.busy.single.id});
    await planner.save(change, put: [n]);
    expect(await shown(tue), ['🍛 Film 1:10 to 2:10 am']);
    expect(await shown(wed), isEmpty);
  });

  test('tasks brought to today go into the next free slots from now, and move nobody', () async {
    now = tue.add(-1).at(600);
    for (final t in [task('Old', 30, day: tue.add(-1)), task('Done', 20, day: tue.add(-1)), task('Left', 10, day: tue.add(-1))]) {
      await put(t, 600 + 30 * ['Old', 'Done', 'Left'].indexOf(t.name));
    }
    await tasks.tick((await planner.read(tue.add(-1))).tasks[1], done: true, minute: 650);
    final before = await times(tue.add(-1));
    now = tue.at(725);
    await put(task('Report', 60), 720);
    await put(task('Call', 15), 800);
    final [old, left] = await tasks.watchLeftovers(tue).first;
    await planner.bring([old, left], tue);
    expect(await times(tue), ['Report 720-780', 'Left 780-790', 'Call 800-815', 'Old 815-845']);
    expect(await times(tue.add(-1)), [before[1]], reason: 'what stays keeps its time');
    expect(await tasks.watchLeftovers(tue).first, isEmpty);
  });

  test('a task that does not fit goes to the next day, after the tasks there', () async {
    await put(task('Long', 600), 720);
    await put(task('W', 45, day: wed), 540);
    final big = task('Big', 600);
    expect((await planner.read(tue)).firstFreeFor(big), isNull);
    await put(big, null);
    expect([for (final t in (await planner.read(tue)).plan.unplaced) t.name], ['Big']);
    await planner.bring([big], wed);
    expect(await times(wed), ['W 540-585', 'Big 585-1185']);
    expect((await planner.read(tue)).tasks, hasLength(1));
  });

  test('a day that has no plan yet starts with its first task', () async {
    await put(task('A', 30, day: wed), 900);
    expect((await tasks.read(wed)).setup, const PlanDay(start: 900));
    final Change earlier = (await planner.read(wed)).place(task('B', 30, day: wed), 600);
    await planner.save(earlier, put: [task('B', 30, day: wed)]);
    expect((await planner.read(wed)).start, 600);
    expect(await times(wed), ['B 600-630', 'A 900-930']);
  });

  test('removing a task leaves its time free', () async {
    await put(task('A', 30), 720);
    await put(task('B', 30), 750);
    await planner.remove((await planner.read(tue)).tasks.first);
    expect(await times(tue), ['B 750-780']);
  });

  test('when something goes wrong, nothing at all is changed', () async {
    await activities.addOneOff(tue, act('Lunch', 780, 45));
    await put(task('A', 60), 720);
    await db.customStatement("CREATE TRIGGER stop BEFORE UPDATE ON plan_days BEGIN SELECT RAISE(ABORT, 'full'); END");
    final day = await planner.read(tue), n = task('N', 30);
    await expectLater(planner.save(day.place(n, 720, move: {day.busy.single.id}), put: [n]), throwsA(anything));
    await db.customStatement('DROP TRIGGER stop');
    expect(await times(tue), ['A 720-780']);
    expect(await shown(tue), ['🍛 Lunch 1:00 to 1:45 pm']);
  });
}

import '../activity/busy.dart';
import '../activity/rules/model.dart';
import '../activity/rules/schedule.dart';
import '../activity/store.dart';
import '../core/day_time.dart';
import '../core/db/database.dart';
import '../time/rules/plan.dart';
import '../time/store.dart';

/// Made-up entries for the preview and the screenshots. Never used in the installed app.
Future<void> fillWithSamples(AppDatabase db, DateTime now) async {
  final store = ActivityStore(db);
  const parts = DayParts.standard;
  final today = parts.dayOf(now), start = today.add(-24);
  Details d(String emoji, String name, int colour, int start, int length, {int? lead, String note = ''}) =>
      Details(name: name, emoji: emoji, colour: colour, start: start, length: length, lead: lead, note: note);

  final daily = await store.createRoutine(
    name: 'Every day',
    emoji: '🌞',
    repeat: Repeat(from: start, weekdays: Repeat.everyDay),
    items: [
      d('🧘', 'Yoga', 4, 360, 30, lead: 10),
      d('🚶', 'Morning walk', 1, 405, 45),
      d('☕', 'Breakfast', 0, 480, 30),
      d('🍛', 'Lunch', 3, 780, 45),
      d('🥗', 'Dinner', 3, 1200, 45),
      d('✍️', 'Write reflections', 0, 1275, 30, lead: 0),
      d('😴', 'Sleep', 4, 1350, 420),
    ],
  );
  await store.createRoutine(
    name: 'Office days',
    emoji: '💼',
    repeat: Repeat(from: start, weekdays: Repeat.mondayToFriday),
    items: [
      d('💻', 'Deep work', 2, 570, 150, note: 'Phone away, one thing at a time.'),
      d('📊', 'Project review', 4, 840, 120),
      d('🫖', 'Tea and a stretch', 1, 975, 30),
    ],
  );
  await store.createRoutine(
    name: 'Weekend',
    emoji: '🪁',
    repeat: Repeat(from: start, weekdays: Repeat.weekend),
    items: [d('🧺', 'Laundry', 5, 600, 60), d('🎬', 'Film with friends', 2, 960, 150)],
  );
  final holiday = await store.createRoutine(
    name: 'Beach week',
    emoji: '🏖️',
    repeat: Repeat(from: today.monday.add(14), until: today.monday.add(20), weekdays: Repeat.everyDay),
    items: [d('🌊', 'Swim', 2, 420, 60), d('🏖️', 'Beach and a book', 3, 960, 120)],
  );
  await store.setTakeover(winner: holiday, loser: daily, on: true);
  for (final (days, a) in [
    (0, d('🏸', 'Badminton', 1, 1050, 60)),
    (0, d('📞', 'Call home', 5, 1140, 30, lead: 5)),
    (0, d('🗓️', 'Plan tomorrow', 2, 1320, 20)),
    (1, d('🦷', 'Dentist', 0, 1080, 45, lead: 60, note: 'Bring the last report.')),
    (3, d('🎂', 'Birthday dinner', 5, 1170, 120)),
    (-2, d('🛒', 'Groceries', 1, 1080, 45)),
  ]) {
    await store.addOneOff(today.add(days), a);
  }

  // Past days are partly marked, in a fixed pattern.
  final all = Schedule(await store.read(start, today), parts).between(start, today);
  var i = 0;
  for (final o in all) {
    i++;
    if (o.ends.isAfter(now)) continue;
    final day = o.anchor.number % 7;
    final miss = o.anchor < today && (day == 3 ? i % 2 == 0 : (day == 5 ? i % 4 == 0 : false));
    if (miss) {
      if (i % 3 == 0) await store.mark(o, Mark.skipped);
    } else {
      await store.mark(o, Mark.done);
    }
  }
  await _tasks(TimeStore(db), Schedule(await store.read(today.add(-1), today.add(2)), parts), today, now);
}

/// Today's tasks start at 8:30. The one that should be finished by now is still open,
/// and two of yesterday's are left.
Future<void> _tasks(TimeStore store, Schedule schedule, Day today, DateTime now) async {
  TaskDetails t(String emoji, String name, int colour, int a, int b, int c) =>
      (name: name, emoji: emoji, colour: colour, guess: Guess(a, b, c));
  for (final (days, d) in [
    (-1, t('🧾', 'Pay the electricity bill', 3, 5, 10, 20)),
    (-1, t('📚', 'Return the library books', 5, 15, 20, 45)),
    (-1, t('🪴', 'Water the plants', 1, 5, 10, 15)),
    (0, t('🎫', 'Book the train tickets', 2, 10, 15, 30)),
    (0, t('📝', 'Write the project summary', 4, 30, 45, 100)),
    (0, t('🖼️', 'Sort old photos', 5, 20, 30, 70)),
    (0, t('🔧', 'Fix the kitchen shelf', 0, 15, 25, 35)),
    (0, t('☎️', 'Call the bank', 3, 5, 10, 15)),
    (1, t('🧹', 'Clean the desk', 1, 10, 20, 30)),
    (1, t('✈️', 'Plan the summer trip', 2, 40, 60, 110)),
  ]) {
    await store.add(today.add(days), d, start: 510);
  }
  await store.tick((await store.read(today.add(-1))).tasks.last, done: true, minute: 1000);
  await store.setUp(today, const PlanDay(start: 510, pause: 5));

  final day = await store.read(today), minute = minuteOn(today, now);
  final plan = layOut(
    tasks: day.tasks,
    setup: day.setup!,
    busy: busyFrom(schedule, today),
    limit: 2 * minutesInDay + schedule.parts.morning,
  );
  final over = [
    for (final s in plan.slots)
      if (s.to <= minute) s,
  ];
  for (final s in over.length > 1 ? over.take(over.length - 1) : over) {
    await store.tick(s.task, done: true, minute: s.to);
    if (s == over.first) await store.setReal(s.task, s.task.length + 8);
  }
}

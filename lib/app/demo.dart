import '../activity/rules/model.dart';
import '../activity/rules/schedule.dart';
import '../activity/store.dart';
import '../core/day_time.dart';
import '../core/db/database.dart';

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
}

import 'dart:math' as math;

import '../activity/busy.dart';
import '../activity/rules/model.dart';
import '../activity/rules/schedule.dart';
import '../activity/store.dart';
import '../core/day_time.dart';
import '../core/db/database.dart';
import '../reflect/rules/ink.dart';
import '../reflect/rules/reflection.dart';
import '../reflect/rules/span.dart';
import '../reflect/store.dart';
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
  await _reflections(ReflectionStore(db), today, now);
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
  final plan = layOut(tasks: day.tasks, setup: day.setup!, busy: busyFrom(schedule, today), limit: minutesInDay + schedule.parts.morning);
  final over = [
    for (final s in plan.slots)
      if (s.to <= minute) s,
  ];
  for (final s in over.length > 1 ? over.take(over.length - 1) : over) {
    await store.tick(s.task, done: true, minute: s.to);
    if (s == over.first) await store.setReal(s.task, s.task.length + 8);
  }
}

/// What was written about today so far, and about yesterday.
Future<void> _reflections(ReflectionStore store, Day today, DateTime now) async {
  final minute = minuteOn(today, now);
  for (final (days, from, to, mood, text, reactions, strokes) in [
    (0, 375, 480, '😌', 'Mist over the lake this morning. I walked without headphones and heard three kinds of birds.', ['🌿'], <Stroke>[]),
    (
      0,
      570,
      720,
      '😊',
      'The summary is almost done. Starting with the hardest part worked: by eleven the rest felt light.',
      ['💪', '☕'],
      <Stroke>[],
    ),
    (
      0,
      840,
      960,
      '🤩',
      'The review went better than I feared. I spoke slowly, and the one question I had prepared for came up. 🎉 '
          'Afterwards I walked twice around the lake and felt my shoulders come down.\n'
          'I want to remember this: preparing the evening before is worth more than an extra hour of sleep.',
      ['💪', '🌿', '☕'],
      _landscape(),
    ),
    (0, 1080, 1140, '🥰', 'Badminton again after two weeks. We lost, and laughed all the way home.', ['🏸'], <Stroke>[]),
    (-1, 1260, 1320, '😴', 'A long day with many small things. Tomorrow I will do one thing at a time.', <String>[], <Stroke>[]),
  ]) {
    if (days == 0 && to > minute) continue;
    await store.save(
      Reflection(
        id: newId(),
        day: today.add(days),
        span: Span(from, to),
        text: text,
        mood: mood,
        reactions: reactions,
        paper: strokes.isEmpty ? 0 : 990,
        strokes: strokes,
      ),
    );
  }
}

/// Two mountains over water, a sun, a plant and a heart, as if drawn with a pen.
List<Stroke> _landscape() {
  final all = <Stroke>[];
  void draw(int colour, double width, List<(double, double)> corners) {
    final spots = <Spot>[];
    for (var i = 1; i < corners.length; i++) {
      final (ax, ay) = corners[i - 1];
      final (bx, by) = corners[i];
      final n = math.max(1, (math.sqrt(math.pow(bx - ax, 2) + math.pow(by - ay, 2)) / 5).round());
      for (var k = i == 1 ? 0 : 1; k <= n; k++) {
        final t = k / n, along = (i - 1 + t) / (corners.length - 1);
        spots.add((
          x: ax + (bx - ax) * t + math.sin(k * .9 + i) * .5,
          y: ay + (by - ay) * t + math.cos(k * .7 + i) * .5,
          p: .25 + .45 * math.sin(math.pi * along),
        ));
      }
    }
    all.add(Stroke(id: newId(), z: all.length, colour: colour, width: width, spots: spots));
  }

  List<(double, double)> curve(double Function(double t) x, double Function(double t) y, [int n = 40]) => [
    for (var i = 0; i <= n; i++) (x(i / n), y(i / n)),
  ];
  draw(0, 3.5, const [(170, 420), (236, 302), (262, 268), (296, 330), (318, 352), (352, 306), (374, 292), (410, 352), (448, 418)]);
  draw(0, 2, const [(240, 300), (252, 312), (262, 300), (274, 314), (284, 304)]);
  for (final (y, from, to) in const [(440.0, 140.0, 520.0), (458.0, 180.0, 400.0), (474.0, 236.0, 330.0)]) {
    draw(1, 3.5, curve((t) => from + (to - from) * t, (t) => y + 4 * math.sin(t * (to - from) / 34)));
  }
  draw(5, 3.5, curve((t) => 452 + 17 * math.cos(2 * math.pi * t), (t) => 260 + 17 * math.sin(2 * math.pi * t)));
  for (var i = 0; i < 8; i++) {
    final c = math.cos(i * math.pi / 4), s = math.sin(i * math.pi / 4);
    draw(5, 3.5, [(452 + 27 * c, 260 + 27 * s), (452 + 39 * c, 260 + 39 * s)]);
  }
  draw(2, 3.5, curve((t) => 620 + 3 * math.sin(t * 3), (t) => 440 - 96 * t));
  draw(2, 3.5, curve((t) => 621 - 34 * math.sin(math.pi * t) * (1 + .2 * t), (t) => 392 - 30 * t + 14 * math.sin(2 * math.pi * t)));
  draw(2, 3.5, curve((t) => 622 + 36 * math.sin(math.pi * t) * (1 + .2 * t), (t) => 372 - 34 * t + 14 * math.sin(2 * math.pi * t)));
  draw(
    3,
    3.5,
    curve((t) => 770 + 2.4 * 16 * math.pow(math.sin(2 * math.pi * t), 3).toDouble(), (t) {
      final a = 2 * math.pi * t;
      return 370 - 2.4 * (13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a));
    }, 60),
  );
  return all;
}

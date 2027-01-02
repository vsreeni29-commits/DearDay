import 'dart:math';

import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/reflect/rules/ink.dart';
import 'package:dear_day/reflect/rules/reflection.dart';
import 'package:dear_day/reflect/rules/span.dart';
import 'package:dear_day/reflect/store.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final mon = Day.ymd(2027, 1, 4), tue = mon.add(1);

Stroke stroke(String id, {int z = 0, int points = 5}) =>
    Stroke(id: id, z: z, colour: 2, width: 3.5, spots: [for (var i = 0; i < points; i++) (x: i * 7.5, y: 100.5 - i, p: 51 / 255)]);

void main() {
  late AppDatabase db;
  late ReflectionStore store;
  setUp(() => store = ReflectionStore(db = AppDatabase(NativeDatabase.memory())));
  tearDown(() => db.close());

  Future<Map<String, DateTime>> made() async => {for (final r in await db.select(db.strokes).get()) r.id: r.createdAt};

  test('everything on the page comes back', () async {
    final r = Reflection(
      id: newId(),
      day: mon,
      span: const Span(840, 960),
      text: '\n\nA good talk. 🎉\nThen home, ₹ and "quotes".',
      mood: '😊',
      reactions: const ['💪', '👨‍👩‍👧', '💪'],
      paper: 990,
      strokes: [stroke('b', z: 7), stroke('a', z: 2)],
    );
    await store.save(r);
    final back = (await store.read(mon)).single;
    expect((back.id, back.day, back.span, back.text, back.mood, back.paper), (r.id, mon, r.span, r.text, '😊', 990));
    expect(back.reactions, r.reactions);
    expect([for (final s in back.strokes) (s.id, s.z, s.colour, s.width)], [('a', 2, 2, 3.5), ('b', 7, 2, 3.5)]);
    expect(back.strokes.first.spots, r.strokes.first.spots);
    expect(await store.read(tue), isEmpty);
  });

  test('a day is in the order of the times', () async {
    for (final from in [900, 210, 1500, 900]) {
      await store.save(Reflection(id: newId(), day: mon, span: Span(from, from + 30), text: '$from'));
    }
    expect([for (final r in await store.read(mon)) r.span.from], [210, 900, 900, 1500]);
  });

  test('saving again only writes new ink and removes what was rubbed out', () async {
    final a = stroke('a'), b = stroke('b', z: 1), c = stroke('c', z: 2);
    final r = Reflection(id: 'r', day: mon, span: const Span(600, 660), strokes: [a, b]);
    await store.save(r);
    await db.customStatement('UPDATE strokes SET created_at = 1000');
    await store.save(r.copyWith(strokes: [b, c]));
    final now = await made();
    expect(now.keys.toSet(), {'b', 'c'});
    expect(now['b']!.millisecondsSinceEpoch, 1000000, reason: 'b was not written again');
    // Undo brings the same stroke back.
    await store.save(r);
    expect((await store.read(mon)).single.strokes.map((s) => s.id), ['a', 'b']);
  });

  test('changing the words keeps the ink and the time it was made', () async {
    final r = Reflection(id: 'r', day: mon, span: const Span(600, 660), text: 'One', strokes: [stroke('a')]);
    await store.save(r);
    final was = await db.select(db.reflections).getSingle();
    await store.save(r.copyWith(text: 'Two', span: const Span(600, 720)));
    final now = await db.select(db.reflections).getSingle();
    expect((now.body, now.finish, now.createdAt), ('Two', 720, was.createdAt));
    expect((await store.read(mon)).single.strokes, hasLength(1));
  });

  test('two reflections keep their ink apart, and removing one removes its ink', () async {
    await store.save(Reflection(id: 'r', day: mon, span: const Span(600, 660), strokes: [stroke('a')]));
    await store.save(Reflection(id: 's', day: mon, span: const Span(700, 760), strokes: [stroke('b')]));
    expect([for (final r in await store.read(mon)) r.strokes.single.id], ['a', 'b']);
    await store.remove('r');
    expect((await store.read(mon)).single.id, 's');
    expect((await made()).keys, ['b']);
  });

  test('the day page hears about words and about ink, and about nothing else', () async {
    var heard = 0;
    final sub = store.watch(mon).listen((_) => heard++);
    await pumpEventQueue();
    expect(heard, 1);
    final r = Reflection(id: 'r', day: mon, span: const Span(600, 660), text: 'One');
    await store.save(r);
    await pumpEventQueue();
    expect(heard, 2);
    await store.save(r.copyWith(strokes: [stroke('a')]));
    await pumpEventQueue();
    expect(heard, 3);
    await db.into(db.settings).insert(SettingsCompanion.insert(key: 'x', value: 'y'));
    await pumpEventQueue();
    expect(heard, 3);
    await sub.cancel();
  });

  test('says whether there is anything to back up', () async {
    expect(await store.watchAny().first, isFalse);
    await store.save(const Reflection(id: 'r', day: Day(20000), span: Span(1, 2), text: 'One'));
    expect(await store.watchAny().first, isTrue);
  });

  test('a page full of ink is saved quickly, and one more stroke hardly takes time', () async {
    final r = Random(1);
    final full = [
      for (var i = 0; i < 1500; i++)
        Stroke(
          id: 'full-$i',
          z: i,
          colour: 0,
          width: 3,
          spots: [for (var k = 0; k < 60; k++) (x: r.nextDouble() * 900, y: r.nextDouble() * 900, p: .5)],
        ),
    ];
    final page = Reflection(id: 'r', day: mon, span: const Span(600, 660), strokes: full);
    await store.save(page);
    final watch = Stopwatch()..start();
    await store.save(page.copyWith(strokes: [...full, stroke('one more', z: 2000)]));
    expect(watch.elapsedMilliseconds, lessThan(400));
    expect((await store.read(mon)).single.strokes, hasLength(1501));
  });

  test('empty means that nothing at all is on the page', () {
    const r = Reflection(id: 'r', day: Day(1), span: Span(1, 2));
    expect(r.isEmpty, isTrue);
    expect(r.copyWith(text: ' \n ').isEmpty, isTrue);
    for (final full in [
      r.copyWith(text: 'a'),
      r.copyWith(mood: '😊'),
      r.copyWith(reactions: ['💪']),
      r.copyWith(strokes: [stroke('a')]),
    ]) {
      expect(full.isEmpty, isFalse);
    }
    expect(r.copyWith(mood: '😊').copyWith(mood: null).mood, isNull);
    expect(r.copyWith(mood: '😊').copyWith(text: 'a').mood, '😊');
  });
}

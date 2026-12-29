import 'dart:io';

import 'package:dear_day/activity/rules/model.dart';
import 'package:dear_day/activity/rules/schedule.dart';
import 'package:dear_day/activity/store.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/core/settings.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final mon = Day.ymd(2027, 1, 4), wed = mon.add(2), fri = mon.add(4);

Details act(String name, int start, {int length = 30, int? lead, String note = ''}) =>
    Details(name: name, emoji: '⭐', colour: 0, start: start, length: length, lead: lead, note: note);

void main() {
  late AppDatabase db;
  late ActivityStore store;
  setUp(() => store = ActivityStore(db = AppDatabase(NativeDatabase.memory())));
  tearDown(() => db.close());

  Future<List<Occurrence>> on(Day day) async => Schedule(await store.read(day, day), DayParts.standard).on(day);
  Future<Occurrence> one(Day day) async => (await on(day)).single;
  Future<List<String>> show(Day day) async => [for (final o in await on(day)) '${o.details.name} ${clock(o.details.start)}'];
  Future<String> daily([Details? d]) => store.createRoutine(
    name: 'Daily',
    emoji: '🔁',
    repeat: Repeat(from: mon, weekdays: Repeat.everyDay),
    items: [d ?? act('Yoga', 360)],
  );
  Details at(Occurrence o, int start) => Changes(start: start).applyTo(o.details);

  test('a one-off can be added, moved to another day, marked and removed', () async {
    await store.addOneOff(mon, act('Dentist', 600, note: 'Bring the file', lead: 15));
    var o = await one(mon);
    expect((o.details.note, o.details.lead), ('Bring the file', 15));

    await store.edit(o, act('Dentist', 660), Scope.thisDay, moveTo: wed);
    expect(await show(mon), isEmpty);
    o = await one(wed);
    expect((o.details.start, o.details.lead, o.details.note), (660, null, ''));

    await store.mark(o, Mark.done, actualStart: 670, actualLength: 50);
    o = await one(wed);
    expect((o.mark, o.actualStart, o.actualLength), (Mark.done, 670, 50));
    await store.mark(o, Mark.open);
    o = await one(wed);
    expect((o.mark, o.actualStart, o.actualLength), (Mark.open, null, null));

    await store.remove(o, Scope.thisDay);
    expect(await show(wed), isEmpty);
  });

  group('changing a repeated activity', () {
    test('this day only', () async {
      await daily();
      await store.edit(await one(wed), at(await one(wed), 420), Scope.thisDay);
      expect(
        [await show(mon), await show(wed), await show(fri)],
        [
          ['Yoga 6:00 am'],
          ['Yoga 7:00 am'],
          ['Yoga 6:00 am'],
        ],
      );
    });

    test('this day onwards leaves earlier days alone', () async {
      await daily();
      await store.edit(await one(wed), at(await one(wed), 420), Scope.onwards);
      expect(
        [await show(mon), await show(wed), await show(fri)],
        [
          ['Yoga 6:00 am'],
          ['Yoga 7:00 am'],
          ['Yoga 7:00 am'],
        ],
      );
      await store.edit(await one(wed), at(await one(wed), 480), Scope.onwards);
      expect(
        [await show(mon.add(1)), await show(wed)],
        [
          ['Yoga 6:00 am'],
          ['Yoga 8:00 am'],
        ],
      );
      await store.edit(await one(mon), Changes(name: 'Stretch').applyTo((await one(mon)).details), Scope.onwards);
      expect(
        [await show(mon), await show(fri)],
        [
          ['Stretch 6:00 am'],
          ['Stretch 8:00 am'],
        ],
      );
    });

    test('all days, but a day changed by hand keeps its own change', () async {
      await daily();
      await store.edit(await one(fri), at(await one(fri), 420), Scope.thisDay);
      final m = await one(mon);
      await store.edit(m, Changes(name: 'Stretch', start: 390).applyTo(m.details), Scope.allDays);
      expect(
        [await show(mon), await show(wed), await show(fri)],
        [
          ['Stretch 6:30 am'],
          ['Stretch 6:30 am'],
          ['Stretch 7:00 am'],
        ],
      );
    });

    test('all days, made from the day that was changed by hand, shows on that day too', () async {
      await daily();
      await store.edit(await one(fri), at(await one(fri), 420), Scope.thisDay);
      await store.edit(await one(fri), at(await one(fri), 480), Scope.allDays);
      expect(
        [await show(mon), await show(fri)],
        [
          ['Yoga 8:00 am'],
          ['Yoga 8:00 am'],
        ],
      );
    });

    test('a reminder can be switched off for one day', () async {
      await daily(act('Yoga', 360, lead: 10));
      await store.edit(await one(wed), act('Yoga', 360), Scope.thisDay);
      expect([(await one(mon)).details.lead, (await one(wed)).details.lead], [10, null]);
    });

    test('marks stay when it is changed onwards or for all days', () async {
      await daily();
      await store.mark(await one(fri), Mark.done);
      await store.edit(await one(wed), at(await one(wed), 420), Scope.onwards);
      await store.edit(await one(mon), Changes(name: 'Stretch').applyTo((await one(mon)).details), Scope.allDays);
      final f = await one(fri);
      expect((f.mark, f.details.name, f.details.start), (Mark.done, 'Stretch', 420));
    });

    test('removing: this day, onwards, and all days', () async {
      await daily();
      await store.remove(await one(mon.add(1)), Scope.thisDay);
      expect([await on(mon), await on(mon.add(1)), await on(wed)].map((d) => d.length), [1, 0, 1]);
      await store.mark(await one(fri), Mark.done);
      await store.remove(await one(wed), Scope.onwards);
      expect([await on(mon), await on(wed), await on(fri)].map((d) => d.length), [1, 0, 0]);
      await store.remove(await one(mon), Scope.allDays);
      expect(await on(mon), isEmpty);
    });
  });

  group('changing when a routine runs', () {
    Future<Routine> load() async => (await store.read(mon, mon)).routines.single;

    test('starts today and keeps the past as it was', () async {
      final id = await store.createRoutine(
        name: 'Work',
        emoji: '💼',
        repeat: Repeat(from: mon, weekdays: Repeat.mondayToFriday),
        items: [act('Office', 600)],
      );
      final today = mon.add(9), sat = mon.add(5);
      await store.updateRoutine(
        id,
        name: 'Work',
        emoji: '💼',
        repeat: Repeat(from: mon, weekdays: Repeat.mondayToFriday | 1 << 5),
        today: today,
      );
      expect(await on(sat), isEmpty);
      expect((await on(sat.add(7))).length, 1);
      expect((await on(mon)).length, 1);
    });

    test('several changes on one day do not pile up or lose the past', () async {
      final id = await daily();
      for (final w in [1, 2, Repeat.everyDay, Repeat.weekend]) {
        await store.updateRoutine(
          id,
          name: 'Daily',
          emoji: '🔁',
          repeat: Repeat(from: mon, weekdays: w),
          today: wed,
        );
      }
      expect((await load()).spans, [
        Repeat(from: mon, until: mon.add(1), weekdays: Repeat.everyDay),
        Repeat(from: wed, weekdays: Repeat.weekend),
      ]);
    });

    test('before it starts, everything can be changed', () async {
      final id = await daily();
      final next = Repeat(from: wed, until: fri, weekdays: Repeat.everyDay);
      await store.updateRoutine(id, name: 'New', emoji: '🌞', repeat: next, today: mon.add(-3));
      final r = await load();
      expect((r.name, r.emoji), ('New', '🌞'));
      expect(r.spans, [next]);
    });

    test('ending it keeps the past, and deleting it removes everything', () async {
      final id = await daily();
      await store.mark(await one(mon), Mark.done);
      await store.endRoutine(id, today: wed);
      expect([await on(mon), await on(mon.add(1)), await on(wed)].map((d) => d.length), [1, 1, 0]);
      await store.deleteRoutine(id);
      expect(await on(mon), isEmpty);
      for (final t in db.allTables) {
        expect(await db.select(t).get(), isEmpty, reason: t.actualTableName);
      }
    });

    test('an activity added to a running routine starts on the chosen day', () async {
      final id = await daily();
      await store.addToRoutine(id, act('Walk', 400), from: wed);
      expect([(await on(mon)).length, (await on(wed)).length], [1, 2]);
    });
  });

  test('a takeover can be chosen, reversed and undone', () async {
    final a = await store.createRoutine(
      name: 'A',
      emoji: '',
      repeat: Repeat(from: mon, weekdays: 127),
      items: [act('A', 600)],
    );
    final b = await store.createRoutine(
      name: 'B',
      emoji: '',
      repeat: Repeat(from: wed, weekdays: 127),
      items: [act('B', 600)],
    );
    await store.setTakeover(winner: b, loser: a, on: true);
    expect(
      [await show(mon), await show(wed)],
      [
        ['A 10:00 am'],
        ['B 10:00 am'],
      ],
    );
    await store.setTakeover(winner: a, loser: b, on: true);
    expect(await show(wed), ['A 10:00 am']);
    await store.setTakeover(winner: a, loser: b, on: false);
    expect(await show(wed), hasLength(2));
  });

  test('screens hear about every change', () async {
    final counts = <int>[];
    final sub = store.watch(mon, mon).listen((d) => counts.add(Schedule(d, DayParts.standard).on(mon).length));
    await pumpEventQueue();
    await store.addOneOff(mon, act('A', 600));
    await pumpEventQueue();
    await daily();
    await pumpEventQueue();
    await sub.cancel();
    expect((counts.first, counts.last), (0, 2));
  });

  test('entries and settings are still there after closing and reopening', () async {
    final dir = Directory.systemTemp.createTempSync('dear_day');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/a.sqlite');
    const parts = DayParts(morning: 360, afternoon: 720, evening: 1080, night: 1300);
    final first = AppDatabase(NativeDatabase(file));
    await ActivityStore(first).addOneOff(mon, act('Kept 🌻', 600));
    await SettingsStore(first).saveParts(parts);
    await first.close();
    final second = AppDatabase(NativeDatabase(file));
    addTearDown(second.close);
    expect((await ActivityStore(second).read(mon, mon)).oneOffs.single.details.name, 'Kept 🌻');
    expect(SettingsStore.partsFrom(await SettingsStore(second).read()), parts);
  });

  test('unusable period times are refused, and bad stored ones fall back', () {
    expect(
      () => SettingsStore(db).saveParts(const DayParts(morning: 800, afternoon: 720, evening: 1020, night: 1260)),
      throwsArgumentError,
    );
    expect(SettingsStore.partsFrom({'start_morning': 'x'}), DayParts.standard);
  });
}

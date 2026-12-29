import 'package:dear_day/activity/rules/model.dart';
import 'package:dear_day/activity/rules/reminders.dart';
import 'package:dear_day/activity/rules/schedule.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/reminders.dart';
import 'package:flutter_test/flutter_test.dart';

final mon = Day.ymd(2027, 1, 4), tue = mon.add(1), wed = mon.add(2), sat = mon.add(5), sun = mon.add(6);

Details act(String name, int start, [int length = 30, int? lead]) =>
    Details(name: name, emoji: '⭐', colour: 0, start: start, length: length, lead: lead);

Routine routine(String id, {Day? from, Day? until, int weekdays = Repeat.everyDay}) => Routine(
  id: id,
  name: id,
  emoji: '🔁',
  spans: [Repeat(from: from ?? mon, until: until, weekdays: weekdays)],
);

RoutineItem item(String routineId, String name, int start, {Day? from, Day? until, String? series, int length = 30, int? lead}) =>
    RoutineItem(
      id: '$name-${from?.number}',
      seriesId: series ?? name,
      routineId: routineId,
      from: from,
      until: until,
      details: act(name, start, length, lead),
    );

List<String> names(ActivityData data, Day day, [DayParts parts = DayParts.standard]) => [
  for (final o in Schedule(data, parts).on(day)) o.details.name,
];

void main() {
  group('what is on a day', () {
    test('a routine shows on its weekdays, between its dates', () {
      final data = ActivityData(
        routines: [routine('Work', from: mon, until: sun.add(1), weekdays: Repeat.mondayToFriday)],
        items: [item('Work', 'Standup', 600)],
      );
      expect(names(data, mon.add(-3)), isEmpty);
      expect(names(data, mon), ['Standup']);
      expect(names(data, sat), isEmpty);
      expect(names(data, sun.add(1)), ['Standup']);
      expect(names(data, sun.add(2)), isEmpty);
    });

    test('activities are in time order, whatever their source', () {
      final data = ActivityData(
        oneOffs: [OneOff(id: 'a', day: mon, details: act('Dentist', 660))],
        routines: [routine('Daily')],
        items: [item('Daily', 'Sleep', 1350, length: 420), item('Daily', 'Yoga', 360)],
      );
      expect(names(data, mon), ['Yoga', 'Dentist', 'Sleep']);
    });

    test('1 am after Monday night is on Monday, in the Night', () {
      final data = ActivityData(
        oneOffs: [OneOff(id: 'a', day: mon, details: act('Late film', 1500))],
      );
      expect(names(data, mon), ['Late film']);
      expect(names(data, tue), isEmpty);
      expect(Schedule(data, DayParts.standard).on(mon).single.begins, DateTime(2027, 1, 5, 1));
    });

    test('changing the Morning start keeps the real clock time', () {
      final data = ActivityData(
        oneOffs: [OneOff(id: 'a', day: tue, details: act('Flight', 330))],
      );
      const later = DayParts(morning: 360, afternoon: 720, evening: 1020, night: 1260);
      expect(names(data, tue), ['Flight']);
      expect(names(data, tue, later), isEmpty);
      expect(names(data, mon, later), ['Flight']);
      expect(Schedule(data, later).on(mon).single.begins, DateTime(2027, 1, 5, 5, 30));
    });

    test('one day can be cancelled, changed and marked without touching the others', () {
      final data = ActivityData(
        routines: [routine('Daily')],
        items: [item('Daily', 'Yoga', 360)],
        itemDays: [
          ItemDay(seriesId: 'Yoga', day: mon, cancelled: true),
          ItemDay(seriesId: 'Yoga', day: tue, changes: const Changes(start: 420), mark: Mark.done, actualLength: 20),
        ],
      );
      expect(names(data, mon), isEmpty);
      final t = Schedule(data, DayParts.standard).on(tue).single;
      expect((t.details.start, t.mark, t.actualLength), (420, Mark.done, 20));
      final w = Schedule(data, DayParts.standard).on(wed).single;
      expect((w.details.start, w.mark), (360, Mark.open));
    });

    test('versions of an activity each cover their own dates', () {
      final data = ActivityData(
        routines: [routine('Daily')],
        items: [
          item('Daily', 'Yoga', 360, series: 's', until: tue),
          item('Daily', 'Gym', 400, series: 's', from: wed),
        ],
      );
      expect(
        [names(data, tue), names(data, wed)],
        [
          ['Yoga'],
          ['Gym'],
        ],
      );
    });

    test('each schedule change only covers its own dates', () {
      final data = ActivityData(
        routines: [
          Routine(
            id: 'R',
            name: 'R',
            emoji: '',
            spans: [
              Repeat(from: mon, until: sun, weekdays: Repeat.mondayToFriday),
              Repeat(from: sun.add(1), weekdays: Repeat.everyDay),
            ],
          ),
        ],
        items: [item('R', 'Walk', 400)],
      );
      expect(names(data, sat), isEmpty);
      expect(names(data, sat.add(7)), ['Walk']);
    });
  });

  group('two routines on one day', () {
    final work = routine('Work'), holiday = routine('Holiday', from: tue, until: wed);
    final items = [item('Work', 'Office', 600), item('Holiday', 'Beach', 600)];
    Takeover over(String a, String b, [int at = 0]) => Takeover(winner: a, loser: b, decided: DateTime(2027, 1, 1, at));

    test('both show unless one was chosen to take over', () {
      expect(names(ActivityData(routines: [work, holiday], items: items), tue), unorderedEquals(['Office', 'Beach']));
    });

    test('the old routine returns by itself when the new one ends', () {
      final data = ActivityData(routines: [work, holiday], items: items, takeovers: [over('Holiday', 'Work')]);
      expect(names(data, mon), ['Office']);
      expect(names(data, tue), ['Beach']);
      expect(names(data, wed), ['Beach']);
      expect(names(data, wed.add(1)), ['Office']);
    });

    test('something already marked done stays visible after a takeover', () {
      final data = ActivityData(
        routines: [work, holiday],
        items: items,
        takeovers: [over('Holiday', 'Work')],
        itemDays: [ItemDay(seriesId: 'Office', day: tue, mark: Mark.done)],
      );
      expect(names(data, tue), unorderedEquals(['Office', 'Beach']));
    });

    test('a hidden routine does not hide others, and a loop never empties the day', () {
      final all = [
        for (final n in ['A', 'B', 'C']) routine(n),
      ];
      final some = [
        for (final n in ['A', 'B', 'C']) item(n, n, 600),
      ];
      expect(names(ActivityData(routines: all, items: some, takeovers: [over('A', 'B'), over('B', 'C', 1)]), mon), ['A', 'C']);
      final loop = [over('A', 'B'), over('B', 'C', 1), over('C', 'A', 2)];
      expect(names(ActivityData(routines: all, items: some, takeovers: loop), mon), isNotEmpty);
    });

    test('clashing days are listed per routine', () {
      final gym = routine('Gym', weekdays: 1 << 5);
      final clashes = findClashes(Repeat(from: mon, until: sun, weekdays: Repeat.everyDay), [work, gym, holiday], self: 'Work');
      expect(
        {for (final c in clashes) c.routine.id: c.days},
        {
          'Gym': [sat],
          'Holiday': [tue, wed],
        },
      );
      final endless = findClashes(const Repeat(from: Day(20000), weekdays: 1), [routine('X', from: const Day(20000), weekdays: 1)]);
      expect(endless.single.goesOn, isTrue);
      expect(findClashes(const Repeat(from: Day(20000), weekdays: 1), [routine('X', from: const Day(20000), weekdays: 2)]), isEmpty);
    });
  });

  group('overlaps', () {
    test('touching is fine, crossing is not, and skipped activities do not count', () {
      final data = ActivityData(
        oneOffs: [
          OneOff(id: 'a', day: mon, details: act('A', 600, 60)),
          OneOff(id: 'b', day: mon, details: act('B', 660, 60)),
          OneOff(id: 'c', day: mon, details: act('C', 700, 60)),
          OneOff(id: 'd', day: mon, details: act('D', 610, 10), mark: Mark.skipped),
        ],
      );
      final found = findOverlaps(Schedule(data, DayParts.standard).on(mon));
      expect(
        {
          for (final e in found.entries) e.key: [for (final o in e.value) o.key],
        },
        {
          'b': ['c'],
          'c': ['b'],
        },
      );
    });

    test('sleep past the Morning start overlaps the next day', () {
      final data = ActivityData(
        oneOffs: [
          OneOff(id: 'sleep', day: mon, details: act('Sleep', 1350, 420)),
          OneOff(id: 'run', day: tue, details: act('Run', 310)),
        ],
      );
      final found = findOverlaps(Schedule(data, DayParts.standard).between(mon, tue));
      expect(found.keys, unorderedEquals(['sleep', 'run']));
    });
  });

  test('summaries count marks and minutes, using actual time when it was given', () {
    final data = ActivityData(
      oneOffs: [
        OneOff(id: 'a', day: mon, details: act('A', 600, 60), mark: Mark.done),
        OneOff(id: 'b', day: mon, details: act('B', 700, 60), mark: Mark.done, actualStart: 700, actualLength: 20),
        OneOff(id: 'c', day: mon, details: act('C', 800, 30), mark: Mark.skipped),
        OneOff(id: 'd', day: mon, details: act('D', 900, 30)),
      ],
    );
    final s = Summary.of(Schedule(data, DayParts.standard).on(mon));
    expect((s.planned, s.done, s.skipped, s.open), (4, 2, 1, 1));
    expect((s.plannedMinutes, s.doneMinutes), (180, 80));
    expect(s.fill, 0.5);
    expect(Summary.of(const []).fill, isNull);
  });

  group('reminders', () {
    List<Reminder> plan(ActivityData data, DateTime now, {int limit = 400}) =>
        planReminders(Schedule(data, DayParts.standard).between(mon, mon.add(30)), now, limit: limit);

    test('fire at the chosen time before the start', () {
      final data = ActivityData(
        oneOffs: [
          OneOff(id: 'a', day: mon, details: act('Call', 600, 30, 15)),
          OneOff(id: 'b', day: mon, details: act('Quiet', 600)),
        ],
      );
      final r = plan(data, DateTime(2027, 1, 4, 8)).single;
      expect(r.at, DateTime(2027, 1, 4, 9, 45));
      expect(r.title, contains('Call'));
    });

    test('never for something done, skipped, cancelled or already past', () {
      final data = ActivityData(
        oneOffs: [
          OneOff(id: 'a', day: mon, details: act('A', 600, 30, 0), mark: Mark.done),
          OneOff(id: 'b', day: mon, details: act('B', 600, 30, 0), mark: Mark.skipped),
          OneOff(id: 'c', day: mon, details: act('C', 400, 30, 0)),
        ],
        routines: [routine('R', until: tue)],
        items: [item('R', 'D', 700, lead: 0)],
        itemDays: [ItemDay(seriesId: 'D', day: mon, cancelled: true)],
      );
      expect([for (final r in plan(data, DateTime(2027, 1, 4, 8))) r.at], [DateTime(2027, 1, 5, 11, 40)]);
    });

    test('stay under the device limit, soonest first, and say when to open the app again', () {
      final data = ActivityData(routines: [routine('R')], items: [item('R', 'D', 700, lead: 0)]);
      final all = plan(data, DateTime(2027, 1, 4), limit: 10);
      expect(all.length, 10);
      expect(all.first.at, DateTime(2027, 1, 4, 11, 40));
      expect(all.last.title, contains('Open Dear Day'));
      expect(all.map((r) => r.id).toSet().length, 10);
    });

    test('say so when a routine carries on past the days that were handed over', () {
      final end = mon.add(30).date;
      List<Reminder> until(Day? last) {
        final data = ActivityData(
          routines: [routine('R', until: last)],
          items: [item('R', 'D', 700, lead: 0)],
        );
        return planReminders(Schedule(data, DayParts.standard).between(mon, mon.add(29)), mon.date, windowEnd: end);
      }

      expect(until(null).last.title, contains('Open Dear Day'));
      expect(until(wed).last.title, contains('D'));
      expect(until(wed).length, 3);
    });

    test('keep the same id while nothing changes, and get a new one when it does', () {
      ActivityData at(int start) => ActivityData(
        oneOffs: [OneOff(id: 'a', day: mon, details: act('A', start, 30, 0))],
      );
      final now = DateTime(2027, 1, 4, 8);
      expect(plan(at(600), now).single.id, plan(at(600), now).single.id);
      expect(plan(at(600), now).single.id, isNot(plan(at(630), now).single.id));
      expect(plan(at(600), now).single.id, inInclusiveRange(0, 0x7fffffff));
    });
  });
}

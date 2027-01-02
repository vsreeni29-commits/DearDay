import 'package:dear_day/core/busy.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:flutter_test/flutter_test.dart';

final tue = Day.ymd(2026, 12, 29);

/// When Wednesday's Morning starts, the last moment a task of Tuesday may end.
const end = minutesInDay + 300;

Task task(String name, int minutes, {int? at, bool done = false, int? doneAt, int? heldFrom, int? heldLength}) => Task(
  id: name,
  day: tue,
  name: name,
  emoji: '⭐',
  colour: 0,
  guess: Guess(minutes, minutes, minutes),
  at: at,
  done: done,
  doneAt: doneAt,
  heldFrom: heldFrom,
  heldLength: heldLength,
);

Busy busy(String name, int from, int to, {bool movable = true}) =>
    Busy(id: name, name: name, emoji: '⭐', colour: 0, from: from, to: to, movable: movable);

/// "A 540-575" for every task, in time order.
List<String> times(Plan plan) => [for (final s in plan.slots) '${s.task.name} ${s.from}-${s.to}'];

Plan lay(List<Task> tasks, {int start = 540, int pause = 0, bool around = true, bool fill = false, List<Busy> taken = const []}) => layOut(
  tasks: tasks,
  setup: PlanDay(start: start, pause: pause, around: around, fill: fill),
  busy: taken,
  limit: end,
);

void main() {
  group('the estimate', () {
    test('20, 30 and 70 minutes give 35', () => expect(const Guess(20, 30, 70).estimate, 35));
    test('is a whole minute, never less than the formula', () {
      expect(const Guess(10, 20, 31).estimate, 21); // 20.17
      expect(const Guess(5, 5, 6).estimate, 6); // 5.17
      expect(const Guess(1, 1, 1).estimate, 1);
      expect(const Guess(60, 90, 120).estimate, 90);
    });
    test('guesses in the wrong order are explained', () {
      expect(Guess.problem(20, 30, 70), isNull);
      expect(Guess.problem(30, 30, 30), isNull);
      expect(Guess.problem(40, 30, 70), contains('optimistic'));
      expect(Guess.problem(20, 80, 70), contains('pessimistic'));
      expect(Guess.problem(80, null, 70), contains('pessimistic'));
      expect(Guess.problem(0, 30, 70), contains('1 minute'));
      expect(Guess.problem(20, 30, 1441), contains('24 hours'));
      expect(Guess.problem(null, null, null), isNull, reason: 'nothing is wrong before something is typed');
      expect(Guess.problem(20, null, 70), isNull);
    });
  });

  group('laying out tasks', () {
    test('one after the other from the start time', () {
      final plan = lay([task('A', 35), task('B', 60)]);
      expect(times(plan), ['A 540-575', 'B 575-635']);
      expect(plan.unplaced, isEmpty);
      expect((plan.ends, plan.work), (635, 95));
    });

    test('nothing to plan', () {
      expect(lay([]).slots, isEmpty);
      expect(lay([]).ends, isNull);
    });

    test('a break is kept between tasks, not before the first or beside an activity', () {
      expect(times(lay([task('A', 30), task('B', 30)], pause: 10)), ['A 540-570', 'B 580-610']);
      final plan = lay([task('A', 30), task('B', 30)], pause: 10, taken: [busy('Tea', 570, 600)]);
      expect(times(plan), ['A 540-570', 'B 600-630']);
    });

    test('a task that does not fit moves whole to the next gap', () {
      final lunch = busy('Lunch', 600, 645);
      expect(times(lay([task('A', 61)], taken: [lunch])), ['A 645-706']);
      expect(times(lay([task('A', 60)], taken: [lunch])), ['A 540-600'], reason: 'an exact fit is fine');
    });

    test('strict order never puts a less important task first', () {
      final plan = lay([task('Big', 90), task('Small', 20)], taken: [busy('Lunch', 570, 600)]);
      expect(times(plan), ['Big 600-690', 'Small 690-710']);
    });

    test('filling gaps puts the small task before lunch', () {
      final plan = lay([task('Big', 90), task('Small', 20)], fill: true, taken: [busy('Lunch', 570, 600)]);
      expect(times(plan), ['Small 540-560', 'Big 600-690']);
    });

    test('filling keeps the break on both sides', () {
      final lunch = busy('Lunch', 630, 660);
      expect(times(lay([task('Big', 60), task('Small', 25)], fill: true, pause: 10, taken: [lunch])), ['Big 540-600', 'Small 660-685']);
      expect(times(lay([task('Big', 60), task('Small', 20)], fill: true, pause: 10, taken: [lunch])), ['Big 540-600', 'Small 610-630']);
    });

    test('straight through ignores activities', () {
      expect(times(lay([task('A', 90)], around: false, taken: [busy('Lunch', 570, 600)])), ['A 540-630']);
    });

    test('a start inside an activity waits for its end, also when activities overlap each other', () {
      final plan = lay([task('A', 30)], start: 490, taken: [busy('Breakfast', 480, 510), busy('News', 500, 530), busy('Empty', 535, 535)]);
      expect(times(plan), ['A 530-560']);
    });

    test('the day ends when the next Morning starts, working around activities or not', () {
      for (final around in [true, false]) {
        expect(times(lay([task('A', 60)], start: end - 60, around: around)), ['A 1680-1740'], reason: 'an exact fit is fine');
        final plan = lay([task('A', 61), task('B', 60)], start: end - 60, around: around);
        expect(times(plan), ['B 1680-1740'], reason: 'one that does not fit does not stop the others');
        expect(plan.unplaced.single.name, 'A');
      }
    });

    test('a night of sleep leaves no time for a task, and it does not move to the next day', () {
      final plan = lay([task('A', 60)], start: 1320, taken: [busy('Sleep', 1350, 1770)]);
      expect(times(plan), isEmpty);
      expect(plan.unplaced.single.name, 'A');
    });

    test('a task with its own start never starts sooner, and moves only when it has to', () {
      expect(times(lay([task('A', 15), task('B', 30), task('C', 60, at: 960)])), ['A 540-555', 'B 555-585', 'C 960-1020']);
      expect(times(lay([task('A', 500), task('C', 60, at: 960)])), ['A 540-1040', 'C 1040-1100']);
      expect(times(lay([task('A', 30, at: 480)])), ['A 480-510'], reason: 'its own start counts more than the start of the day');
      expect(times(lay([task('C', 60, at: 960), task('D', 10)])), ['C 960-1020', 'D 1020-1030'], reason: 'without one it follows directly');
    });

    test('a task with its own start keeps the break and goes around activities', () {
      expect(times(lay([task('A', 30), task('B', 30, at: 575)], pause: 10)), ['A 540-570', 'B 580-610']);
      expect(times(lay([task('A', 30, at: 600)], taken: [busy('Tea', 590, 620)])), ['A 620-650']);
    });

    test('filling gaps leaves a task with its own start in place', () {
      final plan = lay([task('Big', 90), task('Late', 30, at: 900), task('Small', 20)], fill: true, taken: [busy('Lunch', 570, 600)]);
      expect(times(plan), ['Small 540-560', 'Big 600-690', 'Late 900-930']);
    });

    test('only what ends after midnight is flagged', () {
      final plan = lay([task('A', 60), task('B', 1)], start: 1380);
      expect([for (final s in plan.slots) s.pastMidnight], [false, true]);
      expect(plan.late, 1);
    });

    test('a task longer than every gap is listed, and does not stop the others', () {
      final day = [busy('Morning', 600, 900), busy('Rest', 960, end)];
      final plan = lay([task('Huge', 120), task('A', 60)], taken: day);
      expect(times(plan), ['A 540-600']);
      expect(plan.unplaced.single.name, 'Huge');
    });

    test('ticking a task moves nothing', () {
      final before = lay([task('A', 35), task('B', 60)]);
      final after = lay([task('A', 35, done: true, doneAt: 560), task('B', 60)]);
      expect(times(after), times(before));
    });

    test('a held task stays where it was and the others go around it', () {
      final plan = lay([task('A', 60, done: true, heldFrom: 540, heldLength: 40), task('B', 30)], start: 560);
      expect(times(plan), ['A 540-580', 'B 580-610']);
    });
  });

  test('a new plan starts now today, and at 9 on another day', () {
    const parts = DayParts.standard;
    int start(int hour, int minute, Day day) => firstStart(day, DateTime(2026, 12, 29, hour, minute), parts);
    expect(start(8, 10, tue), 490);
    expect(start(8, 11, tue), 491);
    expect(start(23, 50, tue), 1430);
    expect(start(0, 20, tue.add(-1)), 1460, reason: 'still Monday night');
    expect(start(8, 10, tue.add(1)), 540);
    expect(
      firstStart(tue.add(1), DateTime(2026, 12, 29, 8), const DayParts(morning: 600, afternoon: 720, evening: 1020, night: 1260)),
      600,
    );
  });
}

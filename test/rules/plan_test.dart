import 'dart:math';

import 'package:dear_day/core/busy.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:flutter_test/flutter_test.dart';

final tue = Day.ymd(2026, 12, 29);

/// Two days after Tuesday's Morning, the last moment a task may end when it works around activities.
const end = 2 * minutesInDay + 300;

Task task(String name, int minutes, {bool done = false, int? doneAt, int? heldFrom, int? heldLength}) => Task(
  id: name,
  day: tue,
  name: name,
  emoji: '⭐',
  colour: 0,
  guess: Guess(minutes, minutes, minutes),
  done: done,
  doneAt: doneAt,
  heldFrom: heldFrom,
  heldLength: heldLength,
);

Busy busy(String name, int from, int to) => Busy(name: name, emoji: '⭐', colour: 0, from: from, to: to);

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

    test('sleep over midnight pushes a task to the next morning, and it is flagged', () {
      final plan = lay([task('A', 60)], start: 1320, taken: [busy('Sleep', 1350, 1770)]);
      expect(times(plan), ['A 1770-1830']);
      expect(plan.slots.single.pastMidnight, isTrue);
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
      expect(times(lay([task('Huge', 5000)], around: false)), ['Huge 540-5540'], reason: 'straight through has no limit');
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

  group('planning the rest from now', () {
    const setup = PlanDay(start: 540);
    Rest? rest(List<Task> tasks, int now, {PlanDay setup = setup, List<Busy> taken = const []}) =>
        restFromNow(tasks: tasks, setup: setup, busy: taken, limit: end, now: now);

    /// What the plan looks like after the button is tapped.
    List<String> after(Rest rest, List<Task> tasks, {PlanDay setup = setup, List<Busy> taken = const []}) => times(
      layOut(
        tasks: [for (final t in tasks) rest.held[t.id] == null ? t : t.hold(rest.held[t.id]!.$1, rest.held[t.id]!.$2)],
        setup: setup.from(rest.start),
        busy: taken,
        limit: end,
      ),
    );

    test('is not offered while everything is on time', () {
      final tasks = [task('A', 60), task('B', 60)];
      expect(rest(tasks, 500), isNull, reason: 'before the start');
      expect(rest(tasks, 540), isNull);
      expect(rest(tasks, 599), isNull);
      expect(rest([task('A', 60, done: true, doneAt: 600), task('B', 60)], 601), isNull);
      expect(rest([task('A', 60, done: true, doneAt: 600)], 700), isNull, reason: 'nothing is left');
      expect(rest([], 700), isNull);
    });

    test('finished 20 minutes late', () {
      final tasks = [task('A', 60, done: true, doneAt: 620), task('B', 60), task('C', 30)];
      final r = rest(tasks, 620)!;
      expect(r.why, Why.late);
      expect(after(r, tasks), ['A 540-600', 'B 620-680', 'C 680-710']);
    });

    test('a task whose time has passed without a tick', () {
      final tasks = [task('A', 60), task('B', 60)];
      final r = rest(tasks, 605)!;
      expect(r.why, Why.late);
      expect(after(r, tasks), ['A 605-665', 'B 665-725']);
    });

    test('finished early, and only when the next one can really start sooner', () {
      final tasks = [task('A', 60, done: true, doneAt: 580), task('B', 60)];
      final r = rest(tasks, 580)!;
      expect(r.why, Why.early);
      expect(after(r, tasks), ['A 540-580', 'B 580-640']);
      expect(rest(tasks, 580, taken: [busy('Tea', 570, 575), busy('Call', 610, 625)]), isNotNull);
      final blocked = [task('A', 60, done: true, doneAt: 580), task('B', 60)];
      expect(rest(blocked, 580, taken: [busy('Call', 600, 625)]), isNull, reason: 'B still has to wait until the call is over');
    });

    test('is not offered again right after it was used', () {
      final tasks = [task('A', 60, done: true, doneAt: 620), task('B', 60)];
      final r = rest(tasks, 625)!;
      final held = [tasks[0].hold(r.held['A']!.$1, r.held['A']!.$2), tasks[1]];
      expect(rest(held, 625, setup: setup.from(r.start)), isNull);
      expect(rest(held, 640, setup: setup.from(r.start)), isNull);
    });

    test('something done ahead of its turn does not block the rest', () {
      final tasks = [task('A', 60), task('B', 60), task('C', 60, done: true, doneAt: 550)];
      final r = rest(tasks, 610)!;
      expect(r.held['C'], (610, 0));
      expect(after(r, tasks), unorderedEquals(['A 610-670', 'B 670-730', 'C 610-610']));
    });

    test('works after midnight, when the day is still going', () {
      final tasks = [task('A', 60, done: true, doneAt: 1500), task('B', 30)];
      final r = rest(tasks, 1500, setup: const PlanDay(start: 1400))!;
      expect(after(r, tasks, setup: const PlanDay(start: 1400)), ['A 1400-1460', 'B 1500-1530']);
    });
  });

  test('in 3000 random days nothing is lost, split, overlapping or out of order', () {
    final random = Random(7);
    for (var i = 0; i < 3000; i++) {
      final tasks = [for (var t = 0; t < random.nextInt(9); t++) task('$t', 1 + random.nextInt(200))];
      final taken = [
        for (var b = 0; b < random.nextInt(9); b++)
          if (random.nextInt(2400) - 200 case final from) busy('$b', from, from + random.nextInt(300)),
      ];
      final setup = PlanDay(
        start: 300 + random.nextInt(1100),
        pause: [0, 5, 10, 15][random.nextInt(4)],
        around: random.nextBool(),
        fill: random.nextBool(),
      );
      final plan = layOut(tasks: tasks, setup: setup, busy: taken, limit: end);
      final why = 'day $i';
      expect({for (final s in plan.slots) s.task.id, for (final t in plan.unplaced) t.id}, {for (final t in tasks) t.id}, reason: why);
      expect(plan.slots.length + plan.unplaced.length, tasks.length, reason: why);
      for (final (n, s) in plan.slots.indexed) {
        expect(s.to - s.from, s.task.length, reason: why);
        expect(s.from, greaterThanOrEqualTo(setup.start), reason: why);
        if (n > 0) expect(s.from - plan.slots[n - 1].to, greaterThanOrEqualTo(setup.pause), reason: why);
        if (setup.around) {
          expect(s.to, lessThanOrEqualTo(end), reason: why);
          expect(taken.any((b) => b.to > b.from && b.from < s.to && s.from < b.to), isFalse, reason: why);
        }
      }
      if (!setup.fill) {
        final order = [for (final s in plan.slots) int.parse(s.task.id)];
        expect(order, [...order]..sort(), reason: why);
      }
      // Whatever was ticked, planning again never moves finished work into the future or offers itself twice.
      final now = setup.start + random.nextInt(900);
      final ticked = [for (final t in tasks) random.nextBool() ? task(t.name, t.length, done: true, doneAt: now - random.nextInt(60)) : t];
      final rest = restFromNow(tasks: ticked, setup: setup, busy: taken, limit: end, now: now);
      if (rest == null) continue;
      final held = [for (final t in ticked) rest.held[t.id] == null ? t : t.hold(rest.held[t.id]!.$1, rest.held[t.id]!.$2)];
      final again = layOut(tasks: held, setup: setup.from(rest.start), busy: taken, limit: end);
      for (final s in again.slots) {
        s.task.done ? expect(s.to, lessThanOrEqualTo(now), reason: why) : expect(s.from, greaterThanOrEqualTo(now), reason: why);
      }
      expect(
        restFromNow(tasks: held, setup: setup.from(rest.start), busy: taken, limit: end, now: now),
        isNull,
        reason: why,
      );
    }
  });

  test('a new plan starts at the next quarter hour today, and at 9 on another day', () {
    const parts = DayParts.standard;
    int start(int hour, int minute, Day day) => firstStart(day, DateTime(2026, 12, 29, hour, minute), parts);
    expect(start(8, 10, tue), 495);
    expect(start(8, 15, tue), 495);
    expect(start(23, 50, tue), 1440);
    expect(start(0, 20, tue.add(-1)), 1470, reason: 'still Monday night');
    expect(start(8, 10, tue.add(1)), 540);
    expect(
      firstStart(tue.add(1), DateTime(2026, 12, 29, 8), const DayParts(morning: 600, afternoon: 720, evening: 1020, night: 1260)),
      600,
    );
  });

  test('an order after dragging leaves finished tasks in their places', () {
    expect(reordered(['a', 'B', 'c', 'D'], done: {'B', 'D'}, open: ['c', 'a']), ['c', 'B', 'a', 'D']);
  });
}

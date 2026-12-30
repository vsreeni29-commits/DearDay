import 'dart:math';

import 'package:dear_day/core/busy.dart';
import 'package:dear_day/time/rules/day_plan.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:flutter_test/flutter_test.dart';

import 'plan_test.dart' show busy, end, task, times, tue;

DayPlan day(
  List<Task> tasks, {
  int start = 540,
  int pause = 0,
  bool around = true,
  bool fill = false,
  List<Busy> taken = const [],
  int? now,
}) => DayPlan(
  day: tue,
  tasks: tasks,
  setup: PlanDay(start: start, pause: pause, around: around, fill: fill),
  busy: taken,
  limit: end,
  now: now,
);

List<String> after(Change? c) => times(c!.after.plan);

/// "A 540-575", "free 575-600", "Lunch 600-645" for everything on the page, in order.
List<String> lines(DayPlan d) => [for (final e in d.timeline) '${e.slot?.task.name ?? e.busy?.name ?? 'free'} ${e.from}-${e.to}'];

void main() {
  /// Slides [id] to just above [above], or to the end.
  Change? slide(DayPlan d, String id, {String? above, Set<String> move = const {}, Set<String> keep = const {}}) {
    final to = above == null ? d.timeline.length : lines(d).indexWhere((l) => l.startsWith('$above ') || l.startsWith('$above-'));
    expect(to, isNot(-1), reason: '$above is on the page');
    return d.slide(id, to, move: move, keep: keep);
  }

  group('sliding', () {
    test("the owner's example: B slid above A takes 12:00, and A follows", () {
      final d = day([task('A', 15), task('B', 30)], start: 720);
      expect(times(d.plan), ['A 720-735', 'B 735-765']);
      expect(after(slide(d, 'B', above: 'A')), ['B 720-750', 'A 750-765']);
    });

    test('sliding A below B gives the same day', () {
      final d = day([task('A', 15), task('B', 30)], start: 720);
      expect(after(slide(d, 'A')), ['B 720-750', 'A 750-765']);
    });

    test('a task after free time keeps its time', () {
      final d = day([task('A', 15), task('B', 30), task('C', 60, at: 960)]);
      expect(after(slide(d, 'B', above: 'A')), ['B 540-570', 'A 570-585', 'C 960-1020']);
    });

    test('a task after free time moves when it has to', () {
      final d = day([task('A', 15), task('B', 30, at: 560), task('C', 60, at: 600), task('D', 10)]);
      expect(after(slide(d, 'C', above: 'A')), ['C 540-600', 'A 600-615', 'B 615-645', 'D 660-670'], reason: 'D stays where it was');
    });

    test('the place it came from stays free', () {
      final d = day([task('A', 15), task('B', 30, at: 960), task('C', 60)]);
      expect(times(d.plan), ['A 540-555', 'B 960-990', 'C 990-1050']);
      expect(after(slide(d, 'B', above: 'A')), ['B 540-570', 'A 570-585', 'C 990-1050']);
    });

    test('inside an unbroken run only the order changes', () {
      final d = day([task('A', 15), task('B', 30), task('C', 10), task('D', 20)]);
      expect(after(slide(d, 'A', above: 'D')), ['B 540-570', 'C 570-580', 'A 580-595', 'D 595-615']);
      expect(after(slide(d, 'D', above: 'B')), ['A 540-555', 'D 555-575', 'B 575-605', 'C 605-615']);
    });

    test('out of its run, the others keep their times', () {
      final d = day([task('A', 15), task('B', 30), task('C', 60, at: 960)]);
      expect(after(slide(d, 'A')), ['B 555-585', 'C 960-1020', 'A 1020-1035']);
      expect(after(slide(d, 'A', above: 'C')), ['B 555-585', 'A 960-975', 'C 975-1035']);
    });

    test('onto free time it starts where the free time starts, or now', () {
      final d = day([task('A', 15), task('C', 60, at: 960), task('D', 10)]);
      expect(lines(d), ['A 540-555', 'free 555-960', 'C 960-1020', 'D 1020-1030']);
      expect(after(slide(d, 'D', above: 'free')), ['A 540-555', 'D 555-565', 'C 960-1020']);
      final later = day([task('A', 15), task('C', 60, at: 960), task('D', 10)], now: 700);
      expect(after(slide(later, 'D', above: 'free')), ['A 540-555', 'D 700-710', 'C 960-1020']);
    });

    test('breaks are kept', () {
      final d = day([task('A', 15), task('B', 30), task('C', 20)], pause: 10);
      expect(times(d.plan), ['A 540-555', 'B 565-595', 'C 605-625']);
      expect(after(slide(d, 'C', above: 'A')), ['C 540-560', 'A 570-585', 'B 595-625']);
      expect(after(slide(d, 'A', above: 'free 595')), ['B 540-570', 'A 580-595', 'C 605-625']);
    });

    test('dropped where it was, nothing changes', () {
      final d = day([task('A', 15), task('B', 30), task('C', 60, at: 960)]);
      expect(slide(d, 'A', above: 'A'), isNull);
      expect(slide(d, 'A', above: 'B'), isNull);
      expect(slide(d, 'B', above: 'free'), isNull);
      expect(slide(d, 'C'), isNull);
    });

    test('finished tasks stay where they are', () {
      final d = day([task('A', 60, done: true, doneAt: 600), task('B', 30), task('C', 15)], now: 605);
      final c = slide(d, 'C', above: 'B')!;
      expect(after(c), ['A 540-600', 'C 600-615', 'B 615-645']);
      expect(after(slide(d, 'C', above: 'A')), ['A 540-600', 'C 600-615', 'B 615-645'], reason: 'above a finished one is after it');
    });

    test('pushed out of the day, a task is listed instead of moving to the next', () {
      final d = day([task('A', 60), task('B', 200), task('C', 100, at: end - 100)], start: end - 400);
      expect(times(d.plan), ['A 1340-1400', 'B 1400-1600', 'C 1640-1740']);
      final c = slide(d, 'C', above: 'A')!;
      expect(after(c), ['C 1340-1440', 'A 1440-1500', 'B 1500-1700']);
      final tea = day(
        [task('A', 60), task('B', 200), task('C', 100, at: end - 100)],
        start: end - 400,
        taken: [busy('Tea', 1600, 1610)],
      );
      final out = slide(tea, 'C', above: 'A', keep: {'Tea'})!;
      expect(after(out), ['C 1340-1440', 'A 1440-1500']);
      expect([for (final t in out.after.plan.unplaced) t.name], ['B']);
    });

    test('pushed out of the day, it does not jump back to an earlier gap', () {
      final d = day([task('A', 30), task('B', 60, at: end - 60)], fill: true, taken: [busy('Work', 700, 1500, movable: false)], now: 1600);
      final c = d.place(task('N', 30), end - 60);
      expect(after(c), ['A 540-570', 'N 1680-1710']);
      expect([for (final t in c.after.plan.unplaced) t.name], ['B']);
      final full = c.after.place(task('M', 200), null);
      expect([for (final t in full.after.plan.unplaced) t.name], ['B', 'M'], reason: 'there is room this morning, but that is over');
    });

    test('a task that did not fit can be slid into the day', () {
      final d = day([task('A', 60), task('B', 300), task('C', 100)], start: end - 400);
      expect([for (final t in d.plan.unplaced) t.name], ['C']);
      final c = slide(d, 'C', above: 'A')!;
      expect(after(c), ['C 1340-1440', 'A 1440-1500']);
      expect([for (final t in c.after.plan.unplaced) t.name], ['B']);
    });

    test('straight through, activities are not in the way', () {
      final d = day([task('A', 15), task('B', 90)], around: false, taken: [busy('Lunch', 560, 600)]);
      expect(lines(d), ['A 540-555', 'B 555-645']);
      final c = slide(d, 'B', above: 'A')!;
      expect(after(c), ['B 540-630', 'A 630-645']);
      expect(c.asks, isNull);
    });
  });

  group('an activity in the way', () {
    final lunch = busy('Lunch', 780, 825);

    test('is asked about, then moved or kept', () {
      final d = day([task('A', 60), task('B', 30)], start: 720, taken: [lunch]);
      expect(times(d.plan), ['A 720-780', 'B 825-855']);
      final asked = slide(d, 'B', above: 'A')!;
      expect(asked.asks!.name, 'Lunch');

      final moved = slide(d, 'B', above: 'A', move: {'Lunch'})!;
      expect(moved.asks, isNull);
      expect(moved.activities, {'Lunch': 810});
      expect(after(moved), ['B 720-750', 'A 750-810']);
      expect(lines(moved.after), ['B 720-750', 'A 750-810']);

      final kept = slide(d, 'B', above: 'A', keep: {'Lunch'})!;
      expect(kept.asks, isNull);
      expect(kept.activities, isEmpty);
      expect(after(kept), ['B 720-750', 'A 825-885']);
    });

    test('what comes after a moved activity moves on too, but only when it has to', () {
      final d = day([task('A', 60), task('B', 30), task('C', 30), task('D', 15, at: 1000)], start: 720, taken: [lunch]);
      expect(times(d.plan), ['A 720-780', 'B 825-855', 'C 855-885', 'D 1000-1015']);
      final n = d.place(task('N', 20), 730, move: {'Lunch'});
      expect(n.activities, {'Lunch': 810});
      expect(after(n), ['N 730-750', 'A 750-810', 'B 855-885', 'C 885-915', 'D 1000-1015']);
    });

    test('a moved activity can reach another one, which is asked about too', () {
      final d = day([task('A', 60)], start: 720, taken: [lunch, busy('Call', 840, 870)]);
      final n = d.place(task('N', 30), 720, move: {'Lunch'});
      expect(n.asks!.name, 'Call');
      expect(d.place(task('N', 30), 720, move: {'Lunch', 'Call'}).activities, {'Lunch': 810, 'Call': 855});
      expect(d.place(task('N', 30), 720, move: {'Lunch'}, keep: {'Call'}).activities, {'Lunch': 870});
    });

    test('is not asked about when the tasks were already after it', () {
      final d = day([task('A', 60), task('B', 30), task('C', 10)], start: 720, taken: [lunch]);
      expect(slide(d, 'C', above: 'B')!.asks, isNull);
      expect(d.place(task('N', 20), 825).asks, isNull);
    });

    test('is not asked about when it cannot move', () {
      final d = day([task('A', 60), task('B', 30)], start: 720, taken: [busy('Lunch', 780, 825, movable: false)]);
      final c = slide(d, 'B', above: 'A')!;
      expect(c.asks, isNull);
      expect(after(c), ['B 720-750', 'A 825-885']);
      expect(slide(d, 'B', above: 'A', move: {'Lunch'})!.activities, isEmpty);
    });

    test('never moves into the next day', () {
      final d = day([task('A', 60)], start: end - 90, taken: [busy('Tea', end - 30, end - 20)]);
      final c = d.place(task('N', 30), end - 90, move: {'Tea'});
      expect(c.activities, isEmpty);
      expect(c.asks, isNull);
      expect(after(c), ['N 1650-1680']);
    });

    test('a task slid to just below it starts when it ends', () {
      final d = day([task('A', 30), task('B', 30, at: 900)], start: 740, taken: [lunch]);
      expect(lines(d), ['A 740-770', 'free 770-780', 'Lunch 780-825', 'free 825-900', 'B 900-930']);
      final c = d.slide('A', 3)!;
      expect(after(c), ['A 825-855', 'B 900-930']);
    });

    test('a task slid to just above it takes the free time before it', () {
      final d = day([task('A', 20), task('B', 15, at: 900)], start: 740, taken: [lunch]);
      expect(after(slide(d, 'B', above: 'Lunch')), ['A 740-760', 'B 760-775']);
      final long = day([task('A', 20), task('B', 40, at: 900)], start: 740, taken: [lunch]);
      expect(slide(long, 'B', above: 'Lunch')!.asks!.name, 'Lunch');
      expect(after(slide(long, 'B', above: 'Lunch', keep: {'Lunch'})), ['A 740-760', 'B 825-865']);
    });
  });

  group('a new task', () {
    test('starts right now when nothing is there', () {
      final d = day([], start: 552, now: 552);
      expect(d.there(task('N', 30), 552), isEmpty);
      final c = d.place(task('N', 30), 552);
      expect(after(c), ['N 552-582']);
      expect(c.after.setup.start, 552);
    });

    test('goes before a later task when there is room, and that one keeps its time', () {
      final d = day([task('C', 60, at: 960)], start: 540, now: 600);
      expect(d.there(task('N', 30), 600), isEmpty);
      expect(after(d.place(task('N', 30), 600)), ['N 600-630', 'C 960-1020']);
    });

    test('says what is there: the task going on, and one it would run into', () {
      final d = day([task('A', 35), task('B', 30, at: 600), task('C', 30, at: 900)], now: 550);
      List<String> there(int minutes, int from) => [for (final e in d.there(task('N', minutes), from)) e.slot!.task.name];
      expect(there(10, 550), ['A']);
      expect(there(60, 550), ['A', 'B']);
      expect(there(25, 575), isEmpty, reason: 'an exact fit');
      expect(there(26, 575), ['B']);
    });

    test('an activity counts only when working around them', () {
      final lunch = [busy('Lunch', 780, 825)];
      expect(day([], now: 790, taken: lunch).there(task('N', 30), 790).single.busy!.name, 'Lunch');
      expect(day([], now: 790, taken: lunch, around: false).there(task('N', 30), 790), isEmpty);
    });

    test('takes the next free slot, which can be before a later task', () {
      final d = day([task('A', 35), task('B', 30, at: 600), task('C', 30, at: 900)], now: 550);
      expect(d.freeFrom(task('N', 25), 550), 575);
      expect(d.freeFrom(task('N', 26), 550), 630);
      expect(after(d.place(task('N', 26), 630)), ['A 540-575', 'B 600-630', 'N 630-656', 'C 900-930']);
      expect(d.freeFrom(task('N', 1000), 550), isNull, reason: 'the day is over before that');
    });

    test('pushes the others only as far as needed', () {
      final d = day([task('A', 35), task('B', 30, at: 600), task('C', 30, at: 900)], now: 550);
      expect(after(d.place(task('N', 20), 550)), ['N 550-570', 'A 570-605', 'B 605-635', 'C 900-930']);
    });

    test('waits for the break, without a question', () {
      final d = day([task('A', 35)], pause: 10, now: 577);
      expect(d.there(task('N', 20), 577), isEmpty);
      expect(after(d.place(task('N', 20), 577)), ['A 540-575', 'N 585-605']);
    });

    test('a break that no longer fits before the next task counts as taken', () {
      final d = day([task('B', 30, at: 600)], pause: 10, now: 550);
      expect(d.there(task('N', 40), 550), isEmpty);
      expect(d.there(task('N', 41), 550).single.slot!.task.name, 'B');
      expect(d.freeFrom(task('N', 41), 550), 640);
    });

    test('a task that was finished early leaves its time free', () {
      final d = day([task('A', 60, done: true, doneAt: 560)], now: 560);
      expect(d.there(task('N', 30), 560), isEmpty);
      expect(d.freeFrom(task('N', 30), 560), 560);
      expect(after(d.place(task('N', 30), 560)), ['A 540-560', 'N 560-590']);
    });

    test('a finished task keeps the time it really used', () {
      final early = [task('A', 60, done: true, doneAt: 560)];
      expect(day(early, now: 700).there(task('N', 30), 545).single.slot!.task.name, 'A');
      expect(day(early).there(task('N', 30), 570).single.slot!.task.name, 'A', reason: 'on another day than today');
    });

    test('on another day it follows the tasks from the start of the day', () {
      expect(day([]).firstFreeFor(task('N', 30)), 540);
      expect(day([task('A', 35), task('B', 30)]).firstFreeFor(task('N', 30)), 605);
      expect(day([task('A', 35), task('C', 60, at: 960), task('D', 5)]).firstFreeFor(task('N', 30)), 575);
      expect(day([task('C', 60, at: 960)]).firstFreeFor(task('N', 30)), 540);
      final lunch = [busy('Lunch', 570, 600)];
      expect(day([task('Big', 90)], taken: lunch).firstFreeFor(task('N', 20)), 690, reason: 'strictly in my order');
      expect(day([task('Big', 90)], taken: lunch, fill: true).firstFreeFor(task('N', 20)), 540, reason: 'filling short gaps');
    });

    test('one that fits nowhere is listed', () {
      final d = day([task('A', 600)], start: 1100);
      expect(d.firstFreeFor(task('N', 100)), isNull);
      final c = d.place(task('N', 100), null);
      expect(after(c), ['A 1100-1700']);
      expect(c.after.plan.unplaced.single.name, 'N');
    });

    test('an existing task can be given another time', () {
      final d = day([task('A', 15), task('B', 30), task('C', 10)]);
      expect(d.there(task('A', 15), 540), isEmpty, reason: 'it is not in its own way');
      expect(after(d.place(task('A', 15), 900)), ['B 555-585', 'C 585-595', 'A 900-915']);
      expect([for (final e in d.there(task('A', 15), 590)) e.slot!.task.name], ['C']);
    });
  });

  test('dragging in the list is the same as sliding in the plan', () {
    final d = day([task('A', 15), task('B', 30), task('C', 60, at: 960)]);
    expect(after(d.drag('B', 0)), ['B 540-570', 'A 570-585', 'C 960-1020']);
    expect(after(d.drag('A', 1)), ['B 540-570', 'A 570-585', 'C 960-1020']);
    expect(after(d.drag('A', 2)), ['B 555-585', 'C 960-1020', 'A 1020-1035']);
    expect(after(d.drag('C', 1)), ['A 540-555', 'C 555-615', 'B 615-645']);
    expect(d.drag('B', 1), isNull);
  });

  test('when short gaps are filled, dragging in the list says what is most important', () {
    final d = day([task('Big', 90), task('Small', 20), task('Late', 30, at: 900)], fill: true, taken: [busy('Lunch', 570, 600)]);
    expect(times(d.plan), ['Small 540-560', 'Big 600-690', 'Late 900-930']);
    final wide = day([task('Big', 90), task('Small', 20)], fill: true);
    expect(times(wide.plan), ['Big 540-630', 'Small 630-650']);
    final c = wide.drag('Small', 0)!;
    expect([for (final t in c.after.tasks) t.name], ['Small', 'Big']);
    expect(after(c), ['Small 540-560', 'Big 560-650']);
  });

  test('without dragging, a task moves past its neighbour', () {
    final d = day([task('A', 15), task('B', 30), task('C', 60, at: 960)]);
    expect(after(d.step('B', up: true)), ['B 540-570', 'A 570-585', 'C 960-1020']);
    expect(after(d.step('A', up: false)), ['B 540-570', 'A 570-585', 'C 960-1020']);
    expect(d.step('A', up: true), isNull);
    expect(d.step('C', up: false), isNull);
  });

  test('a new task starts now, unless a later start was chosen for an empty day', () {
    expect(day([], start: 540, now: 600).newStart, 600);
    expect(day([], start: 840, now: 600).newStart, 840);
    expect(day([task('A', 10)], start: 840, now: 600).newStart, 600);
    expect(day([]).newStart, isNull);
    expect((day([]).minute(30), day([]).minute(300), day([]).minute(720)), (1470, 300, 720));
  });

  test('an activity that only makes room when the next one moves too leads to a question about the next one', () {
    final d = day([], now: 880, taken: [busy('Review', 840, 960), busy('Tea', 975, 1005), busy('Work', 1100, end, movable: false)]);
    Change put(Set<String> move, [Set<String> keep = const {}]) => d.place(task('N', 60), 880, move: move, keep: keep);
    expect(put({}).asks!.name, 'Review');
    expect(put({'Review'}).asks!.name, 'Tea', reason: 'not dropped, although the review cannot move yet');
    final both = put({'Review', 'Tea'});
    expect(both.asks, isNull);
    expect(both.activities, {'Review': 940, 'Tea': 1060});
    expect(after(both), ['N 880-940']);
    final kept = put({'Review'}, {'Tea'});
    expect(kept.asks, isNull);
    expect(kept.activities, isEmpty);
    expect(after(kept), ['N 1005-1065']);
    // A short task would fit between the two. The review was allowed to move, so the tea is still asked about.
    final short = d.place(task('S', 10), 880, move: {'Review'});
    expect(short.asks!.name, 'Tea');
    expect(d.place(task('S', 10), 880, move: {'Review', 'Tea'}).activities, {'Review': 890, 'Tea': 1010});
  });

  test('removing a task leaves its time free', () {
    final d = day([task('A', 15), task('B', 30), task('C', 10)]);
    expect(after(d.without({'A'})), ['B 555-585', 'C 585-595']);
    expect(after(d.without({'B'})), ['A 540-555', 'C 585-595']);
    expect(
      [
        for (final t in d.without({'B'}).after.tasks) t.name,
      ],
      ['A', 'C'],
    );
    final done = day([task('A', 15, done: true, doneAt: 555), task('B', 30)], pause: 10);
    expect(after(done.without({'A'})), ['B 565-595']);
  });

  test('a new start for the day takes the first run of tasks along', () {
    final d = day([task('A', 15), task('B', 30), task('C', 60, at: 960)]);
    expect(after(d.startingAt(600)), ['A 600-615', 'B 615-645', 'C 960-1020']);
    expect(after(d.startingAt(480)), ['A 480-495', 'B 495-525', 'C 960-1020']);
    expect(after(d.startingAt(950)), ['A 950-965', 'B 965-995', 'C 995-1055']);
    final gap = d.without({'A'}).after;
    expect(gap.start, 540);
    expect(after(gap.startingAt(540)), ['B 540-570', 'C 960-1020']);
    final done = day([task('A', 15, done: true, doneAt: 555), task('B', 30)]);
    expect(after(done.startingAt(700)), ['A 540-555', 'B 700-730']);
  });

  test('a change of one task lets the ones right after it follow', () {
    final d = day([task('A', 15), task('B', 30), task('C', 60, at: 960)]);
    final slid = slide(d, 'B', above: 'A')!.after;
    final longer = day([for (final t in slid.tasks) t.name == 'B' ? task('B', 50) : t]);
    expect(times(longer.plan), ['B 540-590', 'A 590-605', 'C 960-1020']);
  });

  test('switches still work after a slide', () {
    final d = slide(day([task('A', 15), task('B', 30), task('C', 90)], taken: [busy('Lunch', 600, 630)]), 'B', above: 'A')!.after;
    expect(times(d.plan), ['B 540-570', 'A 570-585', 'C 630-720']);
    expect(times(day(d.tasks, around: false, taken: d.busy).plan), ['B 540-570', 'A 570-585', 'C 585-675']);
    expect(times(day(d.tasks, pause: 5, taken: d.busy).plan), ['B 540-570', 'A 575-590', 'C 630-720']);
  });

  test('the page of a day ends with its last task', () {
    final d = day([task('A', 15), task('B', 30, at: 600)], taken: [busy('Tea', 560, 570), busy('Dinner', 1200, 1260)]);
    expect(lines(d), ['A 540-555', 'free 555-560', 'Tea 560-570', 'free 570-600', 'B 600-630']);
    expect(day([]).timeline, isEmpty);
    expect(lines(day([task('A', 15, at: 600)], start: 540)), ['free 540-600', 'A 600-615']);
  });

  group('planning the rest from now', () {
    test('is not offered while everything is on time', () {
      final tasks = [task('A', 60), task('B', 60)];
      expect(day(tasks, now: 500).rest, isNull, reason: 'before the start');
      expect(day(tasks, now: 540).rest, isNull);
      expect(day(tasks, now: 599).rest, isNull);
      expect(day(tasks).rest, isNull, reason: 'only today');
      expect(day([task('A', 60, done: true, doneAt: 600), task('B', 60)], now: 601).rest, isNull);
      expect(day([task('A', 60, done: true, doneAt: 600)], now: 700).rest, isNull, reason: 'nothing is left');
      expect(day([], now: 700).rest, isNull);
    });

    test('finished 20 minutes late', () {
      final r = day([task('A', 60, done: true, doneAt: 620), task('B', 60), task('C', 30)], now: 620).rest!;
      expect(r.why, Why.late);
      expect(times(r.after.plan), ['A 540-600', 'B 620-680', 'C 680-710']);
    });

    test('a task whose time has passed without a tick', () {
      final r = day([task('A', 60), task('B', 60)], now: 605).rest!;
      expect(r.why, Why.late);
      expect(times(r.after.plan), ['A 605-665', 'B 665-725']);
    });

    test('a task after free time keeps its time, unless something needs it', () {
      final r = day([task('A', 60, at: 540), task('B', 60), task('C', 60, at: 960)], now: 605).rest!;
      expect(times(r.after.plan), ['A 605-665', 'B 665-725', 'C 960-1020']);
      final late = day([task('A', 60, at: 540), task('B', 60), task('C', 60, at: 700)], now: 605).rest!;
      expect(times(late.after.plan), ['A 605-665', 'B 665-725', 'C 725-785']);
    });

    test('finished early, and only when the next one can really start sooner', () {
      final tasks = [task('A', 60, done: true, doneAt: 580), task('B', 60)];
      final r = day(tasks, now: 580).rest!;
      expect(r.why, Why.early);
      expect(times(r.after.plan), ['A 540-580', 'B 580-640']);
      expect(day(tasks, now: 580, taken: [busy('Tea', 570, 575), busy('Call', 610, 625)]).rest, isNotNull);
      expect(day(tasks, now: 580, taken: [busy('Call', 600, 625)]).rest, isNull, reason: 'B still has to wait until the call is over');
      final own = [task('A', 60, done: true, doneAt: 580), task('C', 60, at: 960)];
      expect(day(own, now: 580).rest, isNull, reason: 'C has its own time');
    });

    test('is not offered again right after it was used', () {
      final r = day([task('A', 60, done: true, doneAt: 620), task('B', 60)], now: 625).rest!;
      for (final now in [625, 640]) {
        expect(day(r.after.tasks, start: r.after.setup.start, now: now).rest, isNull);
      }
    });

    test('something done ahead of its turn does not block the rest', () {
      final r = day([task('A', 60), task('B', 60), task('C', 60, done: true, doneAt: 550)], now: 610).rest!;
      expect(times(r.after.plan), unorderedEquals(['A 610-670', 'B 670-730', 'C 610-610']));
    });

    test('a task that did not fit is not put into the time that is over', () {
      final d = day([task('A', 60), task('B', 600, at: 900), task('C', 700, at: 600)], fill: true, now: 1200);
      expect([for (final t in d.plan.unplaced) t.name], ['C']);
      final r = day([task('A', 60), task('C', 300, at: 600), task('B', 500, at: 700)], fill: true, now: 1200).rest!;
      expect([for (final s in r.after.plan.slots) s.from >= 1200], everyElement(isTrue));
    });

    test('works after midnight, when the day is still going', () {
      final r = day([task('A', 60, done: true, doneAt: 1500), task('B', 30)], start: 1400, now: 1500).rest!;
      expect(times(r.after.plan), ['A 1400-1460', 'B 1500-1530']);
    });
  });

  test('in 4000 random days nothing is lost, split, overlapping or moved without need', () {
    final random = Random(7);
    for (var i = 0; i < 4000; i++) {
      final why = 'day $i';
      final tasks = [
        for (var t = 0; t < random.nextInt(9); t++)
          task('$t', 1 + random.nextInt(200), at: random.nextInt(3) == 0 ? 300 + random.nextInt(1300) : null),
      ];
      final taken = [
        for (var b = 0; b < random.nextInt(7); b++)
          if (random.nextInt(1900) - 200 case final from)
            busy('b$b', from, from + random.nextInt(200), movable: from >= 300 && from < end && random.nextInt(4) > 0),
      ];
      final now = random.nextBool() ? 300 + random.nextInt(1100) : null;
      var d = day(
        tasks,
        start: 300 + random.nextInt(1100),
        pause: [0, 5, 10, 15][random.nextInt(4)],
        around: random.nextInt(4) > 0,
        fill: random.nextBool(),
        taken: taken,
        now: now,
      );

      void sound(DayPlan p) {
        final slots = p.plan.slots,
            open = [
              for (final s in slots)
                if (!s.task.done) s,
            ];
        expect(slots.length + p.plan.unplaced.length, p.tasks.length, reason: why);
        expect({for (final t in p.tasks) t.id}, hasLength(p.tasks.length), reason: why);
        for (final (n, s) in open.indexed) {
          expect(s.to - s.from, s.task.length, reason: why);
          expect(s.to, lessThanOrEqualTo(end), reason: why);
          expect(s.from, greaterThanOrEqualTo(s.task.at ?? p.setup.start), reason: why);
          if (n > 0) expect(s.from - open[n - 1].to, greaterThanOrEqualTo(p.setup.pause), reason: why);
          if (p.setup.around) expect(p.busy.any((b) => b.to > b.from && b.from < s.to && s.from < b.to), isFalse, reason: why);
          expect(
            slots.any((o) => o.task.done && o.task.heldFrom != null && o.to > o.from && o.from < s.to && s.from < o.to),
            isFalse,
            reason: why,
          );
        }
        if (!p.setup.fill) {
          final order = [for (final t in p.tasks) t.id];
          final placed = [for (final s in open) order.indexOf(s.task.id)];
          expect(placed, [...placed]..sort(), reason: '$why: the list is in time order');
        }
        var at = p.timeline.isEmpty ? 0 : p.timeline.first.from;
        for (final e in p.timeline) {
          expect(e.from, lessThanOrEqualTo(at), reason: why);
          at = max(at, e.to);
        }
      }

      sound(d);
      for (var step = 0; step < 4; step++) {
        final before = {for (final s in d.plan.slots) s.task.id: s};
        final open = [
          for (final t in d.tasks)
            if (!t.done) t,
        ];
        final move = {
              for (final b in taken)
                if (random.nextBool()) b.id,
            },
            keep = {
              for (final b in taken)
                if (!move.contains(b.id)) b.id,
            };
        String? mover;
        Change? c;
        final what = random.nextInt(7);
        if (what < 3 && open.isNotEmpty) {
          mover = open[random.nextInt(open.length)].id;
          c = d.slide(mover, random.nextInt(d.timeline.length + 1), move: move, keep: keep);
        } else if (what == 3) {
          mover = 'n$step';
          final n = task(mover, 1 + random.nextInt(200)), from = d.now ?? 300 + random.nextInt(1300);
          final free = d.freeFrom(n, from);
          if (random.nextBool() && free != null) {
            expect(d.there(n, free), isEmpty, reason: why);
            c = d.place(n, free);
            expect(c.asks, isNull, reason: why);
            expect(c.after.slotOf(n)!.from, free, reason: why);
            for (final s in before.values) {
              if (!s.task.done) expect(c.after.slotOf(s.task)!.from, s.from, reason: '$why: a free slot moves nobody');
            }
          } else {
            if (d.there(n, from).isEmpty) {
              final quiet = d.place(n, from);
              expect(quiet.asks, isNull, reason: why);
              for (final s in before.values) {
                if (!s.task.done) expect(quiet.after.slotOf(s.task)?.from, s.from, reason: '$why: nothing was in the way');
              }
            }
            c = d.place(n, from, move: move, keep: keep);
          }
        } else if (what == 4 && d.tasks.isNotEmpty) {
          mover = d.tasks[random.nextInt(d.tasks.length)].id;
          c = d.without({mover});
          for (final s in before.values) {
            if (s.task.id != mover) expect(c.after.slotOf(s.task)?.from, s.from, reason: '$why: removing moves nobody');
          }
        } else if (what == 5 && open.isNotEmpty) {
          final t = open[random.nextInt(open.length)], minute = d.now ?? 700;
          final ticked = [
            for (final o in d.tasks) o.id == t.id ? task(t.name, t.length, at: t.at, done: true, doneAt: minute - random.nextInt(60)) : o,
          ];
          d = DayPlan(day: d.day, tasks: ticked, setup: d.setup, busy: d.busy, limit: end, now: d.now);
          expect(
            {for (final s in d.plan.slots) s.task.id: s.from},
            {for (final s in before.values) s.task.id: s.from},
            reason: '$why: a tick',
          );
          continue;
        } else if (d.rest case final rest?) {
          sound(rest.after);
          for (final s in rest.after.plan.slots) {
            s.task.done ? expect(s.to, lessThanOrEqualTo(now!), reason: why) : expect(s.from, greaterThanOrEqualTo(now!), reason: why);
          }
          expect(rest.after.rest, isNull, reason: '$why: offered once');
          d = rest.after;
          continue;
        }
        if (c == null) continue;
        sound(c.after);
        expect(c.asks, isNull, reason: '$why: every question was answered');
        expect(c.activities.keys.every(move.contains), isTrue, reason: why);
        final down = mover != null && before[mover] != null;
        for (final s in c.after.plan.slots) {
          final old = before[s.task.id];
          if (old == null || s.task.id == mover) continue;
          if (s.task.done) {
            expect(s.from <= old.from && s.to <= old.to, isTrue, reason: '$why: finished tasks never move to later');
          } else if (s.from < old.from) {
            expect(down && before[mover]!.from <= s.from, isTrue, reason: '$why: only a slide down closes up behind it');
          }
        }
        d = c.after;
      }
    }
  });
}

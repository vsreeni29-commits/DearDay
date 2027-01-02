import 'dart:math';

import 'package:dear_day/activity/rules/agenda.dart';
import 'package:dear_day/activity/rules/model.dart';
import 'package:dear_day/activity/rules/schedule.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/time/agenda.dart';
import 'package:dear_day/time/planner.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:dear_day/time/store.dart';
import 'package:flutter_test/flutter_test.dart';

final tue = Day.ymd(2026, 12, 29), wed = tue.add(1);

Details act(String name, int start, [int length = 30]) => Details(name: name, emoji: '🍛', colour: 1, start: start, length: length);

Task task(String name, int minutes, {Day? day, int? at, bool done = false, int? realLength, int? heldFrom, int? heldLength}) => Task(
  id: name,
  day: day ?? tue,
  name: name,
  emoji: '📌',
  colour: 2,
  guess: Guess(minutes, minutes, minutes),
  at: at,
  done: done,
  realLength: realLength,
  heldFrom: heldFrom,
  heldLength: heldLength,
);

Agenda agenda(
  Map<Day, List<Task>> tasks, {
  List<(String, int, int)> activities = const [],
  PlanDay setup = const PlanDay(start: 540),
  DayParts parts = DayParts.standard,
  Mark mark = Mark.open,
}) {
  final schedule = Schedule(
    ActivityData(
      oneOffs: [for (final (name, start, length) in activities) OneOff(id: name, day: tue, details: act(name, start, length), mark: mark)],
    ),
    parts,
  );
  return Agenda(
    schedule,
    tasksAmong({for (final MapEntry(:key, :value) in tasks.entries) key: DayTasks(value, setup)}, schedule, tue.at(600)),
  );
}

List<String> times(Agenda a, Day day) => [
  for (final o in a.on(day)) '${o.details.name} ${o.from - day.number * minutesInDay}-${o.to - day.number * minutesInDay}',
];

void main() {
  test('a task stands among the activities at the time Time gives it', () {
    final a = agenda(
      {
        tue: [task('A', 60), task('B', 45)],
      },
      activities: [('Call', 570, 30), ('Lunch', 720, 45)],
    );
    expect(times(a, tue), ['Call 570-600', 'A 600-660', 'B 660-705', 'Lunch 720-765']);
    final [call, first, ..._] = a.on(tue);
    expect((call.isTask, call.key), (false, 'Call'));
    expect((first.isTask, first.key, first.details.emoji, first.details.colour, first.repeats), (true, 'A', '📌', 2, false));
    expect(a.on(wed), isEmpty);
  });

  test('a task that does not fit its day has no time, so it is not there', () {
    final a = agenda({
      tue: [task('A', 60), task('Endless', 1400)],
    });
    expect(times(a, tue), ['A 540-600']);
    expect(Summary.of(a.on(tue)).planned, 1);
  });

  test('a task after midnight stays on its own day, in Night', () {
    final a = agenda({
      tue: [task('Late', 60, at: 1470)],
      wed: [task('Early', 30, day: wed)],
    });
    expect(times(a, tue), ['Late 1470-1530']);
    expect(times(a, wed), ['Early 540-570']);
    expect(a.parts.partAt(a.on(tue).single.from), DayPart.night);
    expect(a.between(tue, wed), hasLength(2));
  });

  test('mornings that were moved later still leave every task on its day, once', () {
    final a = agenda({
      tue: [task('A', 30, at: 330)],
    }, parts: DayParts.standard.withStart(DayPart.morning, 420));
    expect(times(a, tue), ['A 330-360']);
    expect(a.between(tue.add(-2), tue.add(2)), hasLength(1));
  });

  test('it counts as planned with its estimate, and as done with the time it really took', () {
    final a = agenda(
      {
        tue: [task('A', 60, done: true, realLength: 75), task('B', 45, done: true), task('C', 30)],
      },
      activities: [('Lunch', 780, 40)],
    );
    final s = Summary.of(a.on(tue));
    expect((s.planned, s.done, s.skipped, s.plannedMinutes, s.doneMinutes, s.fill), (4, 2, 0, 175, 120, .5));
  });

  test('a finished task that was cut short still counts in full, and overlaps nothing', () {
    final a = agenda(
      {
        tue: [task('A', 60, done: true, heldFrom: 560, heldLength: 10), task('B', 30, done: true, heldFrom: 580, heldLength: 0)],
      },
      activities: [('Call', 565, 60)],
    );
    expect(times(a, tue), ['A 560-570', 'Call 565-625', 'B 580-580']);
    final s = Summary.of(a.on(tue));
    expect((s.plannedMinutes, s.doneMinutes), (150, 90));
    expect(findOverlaps(a.on(tue)), isEmpty);
  });

  test('tasks that run straight through an activity overlap it', () {
    final a = agenda(
      {
        tue: [task('A', 60)],
      },
      activities: [('Call', 570, 30)],
      setup: const PlanDay(start: 540, around: false),
    );
    final found = findOverlaps(a.on(tue));
    expect({for (final MapEntry(:key, :value) in found.entries) key: value.single.key}, {'A': 'Call', 'Call': 'A'});
  });

  test('on 300 random days both pages agree, and the tasks never get in their own way', () {
    final random = Random(7);
    for (var n = 0; n < 300; n++) {
      final tasks = [
        for (var i = 0; i < random.nextInt(8); i++)
          task(
            'T$i',
            5 + random.nextInt(150),
            at: random.nextInt(3) == 0 ? 400 + random.nextInt(1200) : null,
            done: random.nextInt(4) == 0,
          ),
      ];
      final setup = PlanDay(
        start: 360 + random.nextInt(600),
        pause: random.nextInt(3) * 5,
        around: random.nextBool(),
        fill: random.nextBool(),
      );
      final activities = [for (var i = 0; i < random.nextInt(5); i++) ('E$i', 300 + random.nextInt(1300), 10 + random.nextInt(120))];
      final a = agenda({tue: tasks}, activities: activities, setup: setup);
      final plan = planFor(tue, DayTasks(tasks, setup), a.schedule, tue.at(600)).plan;
      expect(
        {for (final o in a.on(tue).where((o) => o.isTask)) (o.key, o.details.start, o.details.length)},
        {for (final s in plan.slots) (s.task.id, s.from, s.to - s.from)},
      );
      expect(a.on(tue), hasLength(plan.slots.length + a.schedule.on(tue).length));
      final starts = [for (final o in a.on(tue)) o.from];
      expect(starts, [...starts]..sort());
    }
  });
}

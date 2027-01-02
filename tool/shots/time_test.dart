import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:dear_day/time/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/screens/harness.dart';
import 'shot.dart';

void main() {
  Future<void> time(App a) => a.tap('rail-Time');
  shot('time-tablet', squareTablet, tuesday(14, 40), steps: time);
  shot('time-tablet-upright', squareTablet.flipped, tuesday(14, 40), steps: time);
  shot('time-tablet-morning', squareTabletZoomed, tuesday(8, 10), steps: time);
  shot('time-tablet-upright-night', squareTabletZoomed.flipped, tuesday(21, 20), steps: time);
  shot(
    'time-tablet-add',
    squareTablet,
    tuesday(8, 10),
    steps: (a) async {
      await time(a);
      await a.tap('add-task');
      await a.type('name', 'Paint the balcony');
      await a.type('length-Optimistic', '20');
      await a.type('length-Most likely', '30');
      await a.type('length-Pessimistic', '70');
    },
  );
  shot(
    'time-tablet-task',
    squareTablet.flipped,
    tuesday(14, 40),
    steps: (a) async {
      await time(a);
      await a.tapText('Book the train tickets');
    },
  );
  Future<void> add(App a, String name, int minutes) async {
    await a.tap('add-task');
    await a.type('name', name);
    for (final guess in ['Optimistic', 'Most likely', 'Pessimistic']) {
      await a.type('length-$guess', '$minutes');
    }
  }

  final addTask = find.widgetWithText(FilledButton, 'Add task');
  Future<List<Task>> today(App a) async => (await a.tester.runAsync(() => TimeStore(a.db).read(Day.ymd(2026, 12, 29))))!.tasks;

  shot(
    'time-tablet-overlap',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await time(a);
      await add(a, 'Call the bank', 15);
      await a.tap(addTask.last);
    },
  );
  shot(
    'time-tablet-activity',
    squareTablet.flipped,
    tuesday(14, 40),
    steps: (a) async {
      await time(a);
      await add(a, 'Call the bank', 60);
      await a.tap(addTask.last);
      await a.tapText('Start now and push the others');
    },
  );
  Future<void> slide(App a) async {
    await time(a);
    final open = [
      for (final t in await today(a))
        if (!t.done) t,
    ];
    final t = a.tester,
        card = find.byKey(ValueKey('plan-${open.last.id}')),
        over = find.byKey(ValueKey('plan-${open[open.length - 2].id}'));
    await t.ensureVisible(over);
    await a.settle();
    final from = t.getCenter(card), to = t.getTopLeft(over) + Offset(t.getSize(over).width / 2, 14);
    final hand = await t.startGesture(from);
    await t.pump(const Duration(seconds: 1));
    for (var i = 1; i <= 10; i++) {
      await hand.moveTo(Offset.lerp(from, to, i / 10)!);
      await t.pump(const Duration(milliseconds: 16));
    }
    addTearDown(hand.cancel);
  }

  shot('time-tablet-slide', squareTablet, tuesday(14, 40), steps: slide);
  shot('time-tablet-upright-slide', squareTablet.flipped, tuesday(14, 40), steps: slide);
  shot(
    'time-tablet-does-not-fit',
    squareTablet,
    tuesday(20, 10),
    steps: (a) async {
      await time(a);
      await add(a, 'Sort the old photos', 480);
      await a.tap(addTask.last);
      if (find.text('Start now and push the others').evaluate().isNotEmpty) await a.tapText('Start now and push the others');
      for (final keep in List.filled(4, 'Keep it, and continue after it')) {
        if (find.text(keep).evaluate().isNotEmpty) await a.tapText(keep);
      }
    },
  );
  shot('time-phone', phone, tuesday(14, 40), steps: (a) => a.tap('tab-Time'));
  shot(
    'time-phone-plan',
    phone,
    tuesday(19, 10),
    steps: (a) async {
      await a.tap('tab-Time');
      await a.tap('view-plan');
    },
  );
}

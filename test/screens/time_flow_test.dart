import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/core/settings.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:dear_day/time/store.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'flow_test.dart' show FakeBackups;
import 'harness.dart';
import 'time_checks.dart';

void main() {
  Future<List<Task>> on(App app, Day day) async => (await app.tester.runAsync(() => TimeStore(app.db).read(day)))!.tasks;
  Finder key(String k) => find.byKey(ValueKey(k));
  Finder button(String text) => find.ancestor(of: find.text(text), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton));
  bool enabled(WidgetTester t, String text) => t.widget<ButtonStyleButton>(button(text).last).enabled;

  /// The line under a task's name in the list.
  String line(WidgetTester t, String id) => t
      .widgetList<Text>(find.descendant(of: key('open-$id'), matching: find.byType(Text)))
      .map((w) => w.data!.replaceAll('\u00a0', ' '))
      .last;

  Future<App> open(WidgetTester tester, {DateTime? now, required Future<void> Function(AppDatabase db) prepare}) async {
    final app = await startApp(tester, size: squareTablet, samples: false, now: now, prepare: prepare);
    await openTime(app);
    return app;
  }

  Future<Map<String, String>> lines(App app, [Day? day]) async => {
    for (final t in await on(app, day ?? tue)) t.name: line(app.tester, t.id),
  };

  testWidgets('an empty day explains itself, and the first task gets its time', (tester) async {
    final app = await startApp(tester, size: squareTablet, samples: false);
    await openTime(app);
    expect(find.textContaining('three guesses'), findsOneWidget);
    await app.tap('add-task');
    expect(enabled(tester, 'Add task'), isFalse);
    await app.type('name', 'Paint the fence');
    await app.type('length-Optimistic', '20');
    await app.type('length-Most likely', '30');
    expect(enabled(tester, 'Add task'), isFalse);
    expect(find.text('Fill in the three times to see the estimate.'), findsOneWidget);
    await app.type('length-Pessimistic', '70');
    expect(find.text('Estimate 35 min'), findsOneWidget);
    await app.tap(button('Add task').last);
    expect(await lines(app), {'Paint the fence': '8:15 to 8:50 am, 35 min'});
    expect(find.text('35 min of work, done by 8:50 am'), findsOneWidget);
  });

  testWidgets('guesses in the wrong order cannot be saved, and the form says why', (tester) async {
    final app = await startApp(tester, size: squareTablet, samples: false);
    await openTime(app);
    await app.tap('add-task');
    await app.type('name', 'Paint');
    await app.type('length-Optimistic', '40');
    await app.type('length-Most likely', '30');
    await app.type('length-Pessimistic', '70');
    expect(find.text('The optimistic time is longer than the most likely time.'), findsOneWidget);
    expect(enabled(tester, 'Add task'), isFalse);
    await app.type('length-Most likely', 'a while');
    expect(find.textContaining('Write minutes, such as 45'), findsOneWidget);
    expect(enabled(tester, 'Add task'), isFalse);
    await app.type('length-Most likely', '0');
    expect(enabled(tester, 'Add task'), isFalse);
    await app.type('length-Most likely', '1:00');
    expect(enabled(tester, 'Add task'), isTrue);
    expect(find.text('Estimate 59 min'), findsOneWidget);
  });

  testWidgets('the buttons beside a time go in steps of five', (tester) async {
    final app = await startApp(tester, size: squareTablet, samples: false);
    await openTime(app);
    await app.tap('add-task');
    String shown(String label) => tester.widget<TextField>(key('length-$label')).controller!.text;
    await app.tap(find.byTooltip('Optimistic: 5 minutes more'));
    expect(shown('Optimistic'), '5');
    await app.type('length-Optimistic', '12');
    await app.tap(find.byTooltip('Optimistic: 5 minutes more'));
    expect(shown('Optimistic'), '15');
    await app.tap(find.byTooltip('Optimistic: 5 minutes less'));
    await app.tap(find.byTooltip('Optimistic: 5 minutes less'));
    await app.tap(find.byTooltip('Optimistic: 5 minutes less'));
    expect(shown('Optimistic'), '1');
    await app.tap(find.byTooltip('Most likely: 5 minutes more'));
    expect(shown('Most likely'), '5');
  });

  testWidgets('a screen reader finds each box for minutes by name, empty and filled', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await startApp(tester, size: squareTablet, samples: false);
    await openTime(app);
    await app.tap('add-task');
    for (final text in ['', '20']) {
      await app.type('length-Optimistic', text);
      final box = find.semantics.byPredicate(
        (n) => n.label.startsWith('Optimistic, minutes') && n.getSemanticsData().flagsCollection.isTextField,
      );
      expect(box, findsOne);
      expect(box.evaluate().single.rect.size, tester.getSize(key('length-Optimistic')), reason: 'the box alone, not its whole row');
    }
    handle.dispose();
  });

  testWidgets('dragging a task up gives it the earlier time', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('One', 30), task('Two', 20), task('Three', 10)]));
    expect(await lines(app), {'One': '9:00 to 9:30 am, 30 min', 'Two': '9:30 to 9:50 am, 20 min', 'Three': '9:50 to 10:00 am, 10 min'});
    final ids = {for (final t in await on(app, tue)) t.name: t.id};
    final hand = await tester.startGesture(tester.getCenter(key('drag-${ids['Three']}')));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 20; i++) {
      await hand.moveBy(const Offset(0, -9));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await hand.up();
    await app.settle();
    expect([for (final t in await on(app, tue)) t.name], ['Three', 'One', 'Two']);
    expect(await lines(app), {'Three': '9:00 to 9:10 am, 10 min', 'One': '9:10 to 9:40 am, 30 min', 'Two': '9:40 to 10:00 am, 20 min'});
  });

  testWidgets('the order can be changed without dragging, for a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await open(tester, prepare: (db) => addTasks(db, [task('One', 30), task('Two', 20)]));
    final two = (await on(app, tue)).last;
    final node = tester.getSemantics(key('open-${two.id}'));
    final up = CustomSemanticsAction.getIdentifier(const CustomSemanticsAction(label: 'Move up'));
    final owner = node.owner!;
    var n = node;
    while (!(n.getSemanticsData().customSemanticsActionIds?.contains(up) ?? false) && n.parent != null) {
      n = n.parent!;
    }
    owner.performAction(n.id, SemanticsAction.customAction, up);
    await app.settle();
    expect([for (final t in await on(app, tue)) t.name], ['Two', 'One']);
    handle.dispose();
  });

  testWidgets('ticking moves nothing, and the real time stands beside the estimate', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('One', 30), task('Two', 20)]));
    final one = (await on(app, tue)).first;
    await app.tap('tick-${one.id}');
    expect(await lines(app), {'One': 'Done, estimate 30 min', 'Two': '9:30 to 9:50 am, 20 min'});
    await app.tap('open-${one.id}');
    await app.type('length-Really took', '1:10');
    await tester.tapAt(const Offset(5, 500));
    await app.settle();
    expect(await lines(app), {'One': 'Took 1 hr 10 min, estimate 30 min', 'Two': '9:30 to 9:50 am, 20 min'});
    await app.tap('plan-tick-${one.id}');
    expect((await lines(app))['One'], '9:00 to 9:30 am, 30 min');
  });

  testWidgets('tasks go around activities or straight through, with short gaps filled only when chosen', (tester) async {
    final app = await open(
      tester,
      prepare: (db) async {
        await addActivity(db, 'Call', 570, 30);
        await addTasks(db, [task('Long', 60), task('Short', 20)]);
      },
    );
    expect(await lines(app), {'Long': '10:00 to 11:00 am, 1 hr', 'Short': '11:00 to 11:20 am, 20 min'});
    await app.tap('plan-fill');
    expect(await lines(app), {'Long': '10:00 to 11:00 am, 1 hr', 'Short': '9:00 to 9:20 am, 20 min'});
    await app.tap('plan-around');
    expect(await lines(app), {'Long': '9:00 to 10:00 am, 1 hr', 'Short': '10:00 to 10:20 am, 20 min'});
    expect(find.text('Same time as Call'), findsOneWidget);
    expect(key('plan-fill'), findsNothing);
    await app.tap('plan-around');
    expect((await lines(app))['Short'], '9:00 to 9:20 am, 20 min', reason: 'the other choice is remembered');
  });

  testWidgets('the break and the start time move the plan', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('One', 30), task('Two', 20)]));
    await app.tap('pause-10');
    expect((await lines(app))['Two'], '9:40 to 10:00 am, 20 min');
    await app.tap('plan-start');
    await app.tap(find.byTooltip('Switch to text input mode'));
    final boxes = find.descendant(of: find.byType(TimePickerDialog), matching: find.byType(TextField));
    await tester.enterText(boxes.first, '11');
    await tester.enterText(boxes.last, '05');
    await app.tapText('OK');
    expect(await lines(app), {'One': '11:05 to 11:35 am, 30 min', 'Two': '11:45 am to 12:05 pm, 20 min'});
    await app.tap('pause-0');
    expect((await lines(app))['Two'], '11:35 to 11:55 am, 20 min');
  });

  testWidgets('a day running late is moved only when asked', (tester) async {
    final app = await open(tester, now: tuesday(9, 10), prepare: (db) => addTasks(db, [task('One', 30), task('Two', 20)]));
    expect(find.text('Running late'), findsNothing);
    expect((await lines(app))['One'], 'Now, until 9:30 am');
    app.now = tuesday(9, 41);
    await tester.pump(const Duration(minutes: 1, seconds: 1));
    await app.settle();
    expect(find.text('Running late'), findsOneWidget);
    expect((await lines(app))['One'], '9:00 to 9:30 am, 30 min');
    await app.tapText('Plan the rest from now');
    expect(find.text('Running late'), findsNothing);
    expect(await lines(app), {'One': 'Now, until 10:11 am', 'Two': '10:11 to 10:31 am, 20 min'});
  });

  testWidgets('finishing early offers the time that was won', (tester) async {
    final app = await open(tester, now: tuesday(9, 5), prepare: (db) => addTasks(db, [task('One', 60), task('Two', 20)]));
    app.now = tuesday(9, 20);
    await app.tap('tick-${(await on(app, tue)).first.id}');
    await tester.pump(const Duration(minutes: 1, seconds: 1));
    await app.settle();
    expect(find.text('Finished early'), findsOneWidget);
    expect((await lines(app))['Two'], '10:00 to 10:20 am, 20 min');
    await app.tapText('Plan the rest from now');
    expect((await lines(app))['Two'], 'Now, until 9:40 am');
  });

  testWidgets('unfinished tasks come to today when asked, and only the chosen ones', (tester) async {
    final app = await open(
      tester,
      prepare: (db) async {
        await addTasks(db, [task('Bill', 10), task('Books', 20), task('Plants', 5)], day: tue.add(-1));
        await addTasks(db, [task('Today', 30)]);
      },
    );
    expect(find.text('3 tasks left from before'), findsOneWidget);
    expect(await on(app, tue), hasLength(1));
    final before = await on(app, tue.add(-1));
    await app.tapText('Choose');
    await app.tap('left-${before[1].id}');
    await app.tapText('Bring 2 to today');
    expect([for (final t in await on(app, tue)) t.name], ['Today', 'Bill', 'Plants']);
    expect([for (final t in await on(app, tue.add(-1))) t.name], ['Books']);
    expect(find.textContaining('left from before'), findsNothing);
    await app.tap('strip-${tue.add(-1).number}');
    expect(find.text('Books'), findsWidgets, reason: 'it stays on its own day');
  });

  testWidgets('all unfinished tasks can be brought at once, and a finished one is not offered', (tester) async {
    final app = await open(
      tester,
      prepare: (db) async {
        await addTasks(db, [task('Bill', 10), task('Books', 20)], day: tue.add(-2));
        await TimeStore(db).tick((await TimeStore(db).read(tue.add(-2))).tasks.first, done: true, minute: 600);
      },
    );
    expect(find.text('1 task left from before'), findsOneWidget);
    await app.tapText('Bring to today');
    expect(await lines(app), {'Books': '8:15 to 8:35 am, 20 min'});
    expect(await on(app, tue.add(-2)), hasLength(1));
  });

  testWidgets('a plan that runs past midnight says so', (tester) async {
    final app = await open(tester, now: tuesday(21, 0), prepare: (db) => addTasks(db, [task('One', 90), task('Two', 60)], start: 1380));
    expect(find.text('2 hr 30 min of work, done by Wednesday 1:30 am. 2 tasks end after midnight'), findsOneWidget);
    expect(find.text('Runs past midnight'), findsOneWidget);
    expect((await lines(app))['Two'], 'Wednesday, 12:30 to 1:30 am, 1 hr');
  });

  testWidgets('a task that is too long for any free time is shown with the reason', (tester) async {
    final app = await open(
      tester,
      prepare: (db) async {
        for (var d = 0; d < 3; d++) {
          await addActivity(db, 'Work', 540, 720, day: tue.add(d));
        }
        await addTasks(db, [task('Paint the house', 1000), task('Small', 10)]);
      },
    );
    expect(await lines(app), {'Paint the house': '16 hr 40 min, no free time that long', 'Small': '9:00 to 9:10 pm, 10 min'});
    expect(find.text('Paint the house needs 16 hr 40 min in one go.'), findsOneWidget);
    await app.tap('plan-around');
    expect(find.textContaining('in one go'), findsNothing);
  });

  testWidgets('a task can be changed, moved to another day and removed', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('One', 30), task('Two', 20)]));
    final one = (await on(app, tue)).first;
    await app.tap('open-${one.id}');
    await app.tap('task-edit');
    await app.type('name', 'First');
    await app.type('length-Pessimistic', '60');
    expect(find.text('Estimate 35 min'), findsOneWidget);
    await app.tap('task-day');
    await tester.tap(find.descendant(of: find.byType(DatePickerDialog), matching: find.text('30')));
    await app.settle();
    await app.tapText('OK');
    await app.tap(button('Save'));
    expect([for (final t in await on(app, tue)) t.name], ['Two']);
    final moved = (await on(app, tue.add(1))).single;
    expect((moved.id, moved.name, moved.length), (one.id, 'First', 35));
    await app.tap('strip-${tue.add(1).number}');
    expect(await lines(app, tue.add(1)), {'First': '9:00 to 9:35 am, 35 min'});
    await app.tap('open-${one.id}');
    await app.tap('task-remove');
    await app.tapText('Remove it');
    expect(await on(app, tue.add(1)), isEmpty);
    expect(find.textContaining('three guesses'), findsOneWidget);
  });

  testWidgets('the plan opens at this moment on the tablet', (tester) async {
    final app = await startApp(tester, size: squareTablet, now: tuesday(18, 40));
    await openTime(app);
    final now = [for (final t in await on(app, tue)) t].firstWhere((t) => t.name == 'Fix the kitchen shelf');
    expect(key('plan-${now.id}').hitTestable(), findsOneWidget);
  });

  testWidgets('a phone shows tasks and plan in turn, with the settings behind one button', (tester) async {
    final app = await startApp(tester, samples: false, prepare: (db) => addTasks(db, [task('One', 30), task('Two', 20)]));
    await openTime(app);
    expect((await lines(app))['Two'], '9:30 to 9:50 am, 20 min');
    await app.tap('view-plan');
    expect(find.text('No breaks, around my activities'), findsOneWidget);
    await app.tap('plan-setup');
    await app.tap('pause-15');
    await app.tapText('Done');
    expect(find.text('15 min breaks, around my activities'), findsOneWidget);
    expect(find.text('9:45 to 10:05 am'), findsOneWidget);
    await app.tap('tab-Activity');
    expect(find.textContaining('Nothing planned yet'), findsOneWidget);
    await app.tap('tab-Time');
    expect(find.text('9:45 to 10:05 am'), findsOneWidget);
  });

  testWidgets('tasks alone are worth a backup reminder', (tester) async {
    await startApp(
      tester,
      samples: false,
      backups: FakeBackups(),
      prepare: (db) async {
        await SettingsStore(db).write({SettingsStore.firstOpened: tuesday(8, 0).subtract(const Duration(days: 7)).toIso8601String()});
        await addTasks(db, [task('One', 30)]);
      },
    );
    expect(find.text('Back up'), findsOneWidget);
  });
}

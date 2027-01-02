import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/core/settings.dart';
import 'package:dear_day/activity/rules/schedule.dart';
import 'package:dear_day/activity/store.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:dear_day/time/store.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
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

  /// Fills in the form for a task of exactly [minutes].
  Future<void> fillIn(App app, String name, int minutes) async {
    await app.tap('add-task');
    await app.type('name', name);
    for (final guess in ['Optimistic', 'Most likely', 'Pessimistic']) {
      await app.type('length-$guess', '$minutes');
    }
  }

  Future<void> pick(App app, String hour, String minute) async {
    await app.tap(find.byTooltip('Switch to text input mode'));
    final boxes = find.descendant(of: find.byType(TimePickerDialog), matching: find.byType(TextField));
    await app.tester.enterText(boxes.first, hour);
    await app.tester.enterText(boxes.last, minute);
    await app.tapText('OK');
  }

  String value(WidgetTester t, String field) =>
      t.widgetList<Text>(find.descendant(of: key(field), matching: find.byType(Text))).last.data!.replaceAll('\u00a0', ' ');

  /// Presses on a card of the plan for a second, and slides it there in small steps.
  Future<TestGesture> lift(App app, Finder card, Offset to, {PointerDeviceKind kind = PointerDeviceKind.touch, int hold = 1000}) async {
    final t = app.tester, from = t.getCenter(card), hand = await t.startGesture(from, kind: kind);
    await t.pump(Duration(milliseconds: hold));
    for (var i = 1; i <= 20; i++) {
      await hand.moveTo(Offset.lerp(from, to, i / 20)!);
      await t.pump(const Duration(milliseconds: 16));
    }
    return hand;
  }

  Finder card(String id) => key('plan-$id');
  Offset upper(WidgetTester t, String id) => t.getTopLeft(card(id)) + const Offset(60, 12);
  Offset lower(WidgetTester t, String id) => t.getBottomLeft(card(id)) + const Offset(60, -12);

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
    expect(await lines(app), {'Paint the fence': 'Now, until 8:45 am'});
    expect(find.text('35 min of work, done by 8:45 am'), findsOneWidget);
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
    expect([for (final t in await on(app, tue)) t.name], ['Bill', 'Plants', 'Today']);
    expect((await lines(app))['Today'], '9:00 to 9:30 am, 30 min', reason: 'what was planned keeps its time');
    expect([for (final t in await on(app, tue.add(-1))) t.name], ['Books']);
    expect(find.textContaining('left from before'), findsNothing);
    await app.tap('strip-${tue.add(-1).number}');
    expect(find.text('Books'), findsWidgets, reason: 'it stays on its own day');
  });

  testWidgets('pressing the button twice brings the unfinished tasks once and closes only that form', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('Bill', 10), task('Books', 20)], day: tue.add(-1)));
    await app.tapText('Choose');
    final button = tester.getCenter(find.text('Bring all to today'));
    await tester.tapAt(button);
    await tester.tapAt(button);
    await app.settle();
    expect(find.text('Unfinished tasks'), findsNothing);
    expect(find.byKey(const ValueKey('add-task')), findsWidgets);
    expect([for (final t in await on(app, tue)) t.name], ['Bill', 'Books']);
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
    expect(await lines(app), {'Books': 'Now, until 8:30 am'});
    expect(await on(app, tue.add(-2)), hasLength(1));
  });

  testWidgets('a plan that runs past midnight says so', (tester) async {
    final app = await open(tester, now: tuesday(21, 0), prepare: (db) => addTasks(db, [task('One', 90), task('Two', 60)], start: 1380));
    expect(find.text('2 hr 30 min of work, done by 1:30 am. 2 tasks end after midnight'), findsOneWidget);
    expect(find.text('Runs past midnight'), findsOneWidget);
    expect((await lines(app))['Two'], '12:30 to 1:30 am, 1 hr');
  });

  testWidgets('a task that is too long for any free time is shown with the reason', (tester) async {
    final app = await open(
      tester,
      prepare: (db) async {
        for (var d = 0; d < 2; d++) {
          await addActivity(db, 'Work', 540, 720, day: tue.add(d));
        }
        await addTasks(db, [task('Paint the house', 1000), task('Small', 10)]);
      },
    );
    expect(await lines(app), {'Paint the house': 'Does not fit today, 16 hr 40 min', 'Small': '9:00 to 9:10 pm, 10 min'});
    expect(find.text('Does not fit today'), findsOneWidget);
    await app.tap('plan-around');
    expect(find.text('Does not fit today'), findsNothing);
  });

  // A new task starts now

  testWidgets('the form says when the task starts, and a new task starts this minute', (tester) async {
    final app = await open(tester, now: tuesday(9, 12), prepare: (db) => addTasks(db, [task('Later', 30)], start: 840));
    await fillIn(app, 'Report', 40);
    expect(value(tester, 'task-start'), 'Now, 9:12 am');
    await app.tap(button('Add task').last);
    expect(await lines(app), {'Report': 'Now, until 9:52 am', 'Later': '2:00 to 2:30 pm, 30 min'});
  });

  for (final (name, answer, result) in [
    (
      'the next free slot',
      'Next free slot, 9:30 am',
      {'One': 'Now, until 9:30 am', 'New': '9:30 to 9:45 am, 15 min', 'Two': '10:00 to 10:20 am, 20 min'},
    ),
    (
      'push the others',
      'Start now and push the others',
      {'New': 'Now, until 9:25 am', 'One': '9:25 to 9:55 am, 30 min', 'Two': '10:00 to 10:20 am, 20 min'},
    ),
  ]) {
    testWidgets('when something is planned now, the app says what it is: $name', (tester) async {
      final app = await open(
        tester,
        now: tuesday(9, 10),
        prepare: (db) async {
          await addTasks(db, [task('One', 30)]);
          await addTaskAt(db, task('Two', 20), 600);
        },
      );
      await fillIn(app, 'New', 15);
      await app.tap(button('Add task').last);
      expect(find.text('9:10 am is taken'), findsOneWidget);
      expect(find.text('One, 9:00 to 9:30 am, is on now'), findsOneWidget);
      expect(await on(app, tue), hasLength(2), reason: 'nothing is saved before the answer');
      await app.tapText(answer);
      expect(find.byType(AlertDialog), findsNothing);
      expect(await lines(app), result);
    });
  }

  testWidgets('another time can be chosen, and is checked again', (tester) async {
    final app = await open(tester, now: tuesday(9, 10), prepare: (db) => addTasks(db, [task('One', 30), task('Two', 20)]));
    await fillIn(app, 'New', 15);
    await app.tap(button('Add task').last);
    await app.tapText('Choose another time');
    await pick(app, '9', '40');
    expect(find.text('9:40 am is taken'), findsOneWidget);
    expect(find.text('Two, 9:30 to 9:50 am'), findsOneWidget);
    await app.tapText('Choose another time');
    await pick(app, '11', '20');
    expect((await lines(app))['New'], '11:20 to 11:35 am, 15 min');
  });

  testWidgets('cancelling the question keeps the form as it was', (tester) async {
    final app = await open(tester, now: tuesday(9, 10), prepare: (db) => addTasks(db, [task('One', 30)]));
    await fillIn(app, 'New', 15);
    await app.tap(button('Add task').last);
    await app.tapText('Cancel');
    expect(await on(app, tue), hasLength(1));
    expect(find.text('Estimate 15 min'), findsOneWidget);
    await app.tap('task-start');
    await pick(app, '10', '00');
    expect(value(tester, 'task-start'), '10:00 am');
    await app.tap(button('Add task').last);
    expect((await lines(app))['New'], '10:00 to 10:15 am, 15 min');
  });

  testWidgets('free time that is too short is not called taken', (tester) async {
    final app = await open(tester, now: tuesday(8, 50), prepare: (db) => addTasks(db, [task('One', 30)]));
    await fillIn(app, 'New', 20);
    await app.tap(button('Add task').last);
    expect(find.text('Not enough free time at 8:50 am'), findsOneWidget);
    expect(find.text('One, 9:00 to 9:30 am\nNew takes 20 min.'), findsOneWidget);
    await app.tapText('Next free slot, 9:30 am');
    expect((await lines(app))['New'], '9:30 to 9:50 am, 20 min');
  });

  Future<List<String>> activities(App app, Day day) async => (await app.tester.runAsync(
    () async => [
      for (final o in Schedule(await ActivityStore(app.db).read(day, day), DayParts.standard).on(day))
        '${o.details.name} ${clock(o.details.start)}',
    ],
  ))!;

  for (final (answer, shown, result) in [
    ('Move it to 9:55 am, today only', 'Call 9:55 am', {'New': 'Now, until 9:25 am', 'One': '9:25 to 9:55 am, 30 min'}),
    ('Keep it, and continue after it', 'Call 9:30 am', {'New': 'Now, until 9:25 am', 'One': '10:00 to 10:30 am, 30 min'}),
  ]) {
    testWidgets('an activity in the way is asked about: $answer', (tester) async {
      final app = await open(
        tester,
        now: tuesday(9, 10),
        prepare: (db) async {
          await addActivity(db, 'Call', 570, 30);
          await addTasks(db, [task('One', 30)]);
        },
      );
      await fillIn(app, 'New', 15);
      await app.tap(button('Add task').last);
      await app.tapText('Start now and push the others');
      expect(find.text('Move Call too?'), findsOneWidget);
      await app.tapText(answer);
      expect(await lines(app), result);
      expect(await activities(app, tue), [shown]);
    });
  }

  for (final (answer, moved, line, notice) in [
    ('Move it to 5:40 pm, today only', ['Review 3:40 pm', 'Tea 5:40 pm'], 'Now, until 3:40 pm', null),
    (
      'Keep it, and continue after it',
      ['Review 2:00 pm', 'Tea 4:15 pm'],
      '4:45 to 5:45 pm, 1 hr',
      'Review stays at 2:00 pm. There is no room for it later.',
    ),
  ]) {
    testWidgets('one activity after the other is asked about: $answer', (tester) async {
      final app = await open(
        tester,
        now: tuesday(14, 40),
        prepare: (db) async {
          await addActivity(db, 'Review', 840, 120);
          await addActivity(db, 'Tea', 975, 30);
          await addActivity(db, 'Night work', 1110, 630);
        },
      );
      await fillIn(app, 'New', 60);
      await app.tap(button('Add task').last);
      expect(find.text('Review, 2:00 to 4:00 pm, is on now'), findsOneWidget);
      await app.tapText('Start now and push the others');
      expect(find.text('Move Review too?'), findsOneWidget);
      await app.tapText('Move it to 3:40 pm, today only');
      expect(find.text('Move Tea too?'), findsOneWidget);
      await app.tapText(answer);
      if (notice != null) {
        expect(find.text('Move Night work too?'), findsOneWidget, reason: 'after the tea, the review would run into it');
        await app.tapText(answer);
      }
      expect((await activities(app, tue)).take(2), moved);
      expect(await lines(app), {'New': line});
      expect(find.textContaining('no room for it'), notice == null ? findsNothing : findsOneWidget);
      if (notice != null) expect(find.text(notice), findsOneWidget);
    });
  }

  testWidgets('on another day the first free time is offered', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('Wed', 45)], day: tue.add(1)));
    await app.tap('strip-${tue.add(1).number}');
    await fillIn(app, 'New', 20);
    expect(value(tester, 'task-start'), 'First free time, 9:45 am');
    await app.tap(button('Add task').last);
    expect(await lines(app, tue.add(1)), {'Wed': '9:00 to 9:45 am, 45 min', 'New': '9:45 to 10:05 am, 20 min'});
  });

  testWidgets('the start of a task can be changed later', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('One', 30), task('Two', 20)]));
    await app.tap('open-${(await on(app, tue)).last.id}');
    await app.tap('task-edit');
    expect(value(tester, 'task-start'), '9:30 am');
    await app.tap('task-start');
    await pick(app, '11', '00');
    await app.tap(button('Save'));
    expect(await lines(app), {'One': '9:00 to 9:30 am, 30 min', 'Two': '11:00 to 11:20 am, 20 min'});
  });

  // Long press and slide

  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.stylus, PointerDeviceKind.mouse]) {
    testWidgets('after a long press a task slides above another and takes its time (${kind.name})', (tester) async {
      final app = await open(tester, prepare: (db) => addTasks(db, [task('A', 15), task('B', 30)], start: 720));
      expect(await lines(app), {'A': '12:00 to 12:15 pm, 15 min', 'B': '12:15 to 12:45 pm, 30 min'});
      final [a, b] = await on(app, tue);
      final hand = await lift(app, card(b.id), upper(tester, a.id), kind: kind);
      expect(key('slide-mark'), findsOneWidget);
      expect(find.text('12:00 to 12:30 pm'), findsOneWidget, reason: 'the card under the finger shows its new time');
      expect(await on(app, tue), hasLength(2));
      await hand.up();
      await app.settle();
      expect(await lines(app), {'B': '12:00 to 12:30 pm, 30 min', 'A': '12:30 to 12:45 pm, 15 min'});
      expect(key('slide-mark'), findsNothing);
    });
  }

  // On the Android 16 emulator the system's own drag did nothing, because the app waited longer than the system does.
  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.stylus]) {
    testWidgets('a press of 0.4 seconds is long enough to slide, ${kind.name}', (tester) async {
      final app = await open(tester, prepare: (db) => addTasks(db, [task('A', 15), task('B', 30)], start: 720));
      final [a, b] = await on(app, tue);
      final hand = await lift(app, card(b.id), upper(tester, a.id), kind: kind, hold: 410);
      await hand.up();
      await app.settle();
      expect([for (final t in await on(app, tue)) t.name], ['B', 'A'], reason: 'in the plan');
      final up = -tester.getSize(key('open-${a.id}')).height * 1.6;
      final row = find.descendant(of: key('open-${a.id}'), matching: find.text('A'));
      final again = await lift(app, row, tester.getCenter(row) + Offset(0, up), kind: kind, hold: 410);
      await again.up();
      await app.settle();
      expect([for (final t in await on(app, tue)) t.name], ['A', 'B'], reason: 'in the list');
    });
    testWidgets('a quick swipe over the plan scrolls and lifts nothing, ${kind.name}', (tester) async {
      final app = await open(tester, prepare: (db) => addTasks(db, [for (var i = 0; i < 12; i++) task('T$i', 60)], start: 600));
      final before = await on(app, tue), at = tester.getCenter(card(before[1].id));
      final hand = await lift(app, card(before[1].id), at - const Offset(0, 90), kind: kind, hold: 250);
      expect(key('slide-mark'), findsNothing);
      expect(tester.getCenter(card(before[1].id)).dy, lessThan(at.dy - 60));
      await hand.up();
      await app.settle();
      expect([for (final t in await on(app, tue)) t.name], [for (final t in before) t.name]);
    });
  }

  testWidgets('a touch that is broken off changes nothing', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('A', 15), task('B', 30)], start: 720));
    final [a, b] = await on(app, tue);
    final hand = await lift(app, card(b.id), upper(tester, a.id));
    expect(key('slide-mark'), findsOneWidget);
    await hand.cancel();
    await app.settle();
    expect([for (final t in await on(app, tue)) t.name], ['A', 'B']);
    expect(key('slide-mark'), findsNothing);
    // The next one counts again.
    final again = await lift(app, card(b.id), upper(tester, a.id));
    await again.up();
    await app.settle();
    expect([for (final t in await on(app, tue)) t.name], ['B', 'A']);
  });

  testWidgets('a task slides below another, and back onto its own place without a change', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('A', 15), task('B', 30)], start: 720));
    final [a, b] = await on(app, tue);
    var hand = await lift(app, card(a.id), lower(tester, b.id));
    await hand.up();
    await app.settle();
    expect(await lines(app), {'B': '12:00 to 12:30 pm, 30 min', 'A': '12:30 to 12:45 pm, 15 min'});
    hand = await lift(app, card(a.id), tester.getCenter(card(a.id)) + const Offset(20, 0));
    expect(key('slide-mark'), findsNothing);
    await hand.up();
    await app.settle();
    expect([for (final t in await on(app, tue)) t.name], ['B', 'A']);
  });

  testWidgets('dropped outside the plan, nothing changes', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('A', 15), task('B', 30)], start: 720));
    final [a, b] = await on(app, tue);
    final hand = await lift(app, card(b.id), tester.getCenter(key('open-${a.id}')));
    expect(key('slide-mark'), findsNothing);
    await hand.up();
    await app.settle();
    expect((await lines(app)).keys, ['A', 'B']);
  });

  for (final (from, result) in [
    (2, {'A': 'Now, until 9:15 am', 'B': '9:15 to 9:45 am, 30 min', 'C': '9:45 to 10:05 am, 20 min'}),
    (0, {'B': 'Now, until 9:30 am', 'A': '9:30 to 9:45 am, 15 min', 'C': '3:00 to 3:20 pm, 20 min'}),
  ]) {
    testWidgets('task ${from + 1} of 3 slides into free time and leaves the rest alone', (tester) async {
      final app = await open(
        tester,
        now: tuesday(9, 0),
        prepare: (db) async {
          await addTasks(db, [task('A', 15), task('B', 30)]);
          await addTaskAt(db, task('C', 20), 900);
        },
      );
      final free = find.textContaining(RegExp(r'free$'));
      expect(free, findsOneWidget);
      final hand = await lift(app, card((await on(app, tue))[from].id), tester.getCenter(free));
      await hand.up();
      await app.settle();
      expect(await lines(app), result);
      expect(free, from == 2 ? findsNothing : findsOneWidget);
    });
  }

  testWidgets('the page follows a task that is held at its edge, up and down', (tester) async {
    final names = [for (var i = 1; i <= 12; i++) 'T$i'];
    final app = await open(tester, now: tuesday(8, 0), prepare: (db) => addTasks(db, [for (final n in names) task(n, 30)]));
    Future<void> hold(String name, double y, {int frames = 300}) async {
      final t = (await on(app, tue)).firstWhere((t) => t.name == name);
      await tester.ensureVisible(card(t.id));
      await app.settle();
      final hand = await lift(app, card(t.id), Offset(tester.getCenter(card(t.id)).dx, y));
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await hand.up();
      await app.settle();
    }

    final pane = tester.getRect(find.ancestor(of: card((await on(app, tue)).first.id), matching: find.byType(CustomScrollView)));
    await hold('T12', pane.top + 8);
    expect([for (final t in await on(app, tue)) t.name], ['T12', ...names.take(11)]);
    await hold('T12', pane.bottom - 8);
    expect([for (final t in await on(app, tue)) t.name], names);
    await hold('T12', pane.top + 8, frames: 3);
    final half = [for (final t in await on(app, tue)) t.name].indexOf('T12');
    expect(half, allOf(greaterThan(0), lessThan(11)), reason: 'let go while the page was still moving');
  });

  testWidgets('a finished task does not slide', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('A', 15), task('B', 30)], start: 720));
    final [a, b] = await on(app, tue);
    await app.tap('tick-${b.id}');
    final hand = await lift(app, card(b.id), upper(tester, a.id));
    expect(key('slide-mark'), findsNothing);
    await hand.up();
    await app.settle();
    expect([for (final t in await on(app, tue)) t.name], ['A', 'B']);
  });

  testWidgets('sliding over an activity asks about it, and cancelling changes nothing', (tester) async {
    final app = await open(
      tester,
      prepare: (db) async {
        await addActivity(db, 'Lunch', 720, 30);
        await addTasks(db, [task('A', 15)], start: 705);
        await addTaskAt(db, task('B', 30), 900);
      },
    );
    final b = (await on(app, tue)).last;
    Future<void> slide() async {
      final hand = await lift(app, card(b.id), tester.getTopLeft(find.text('Lunch')) + const Offset(20, 2));
      await hand.up();
      await app.settle();
    }

    await slide();
    expect(find.text('Move Lunch too?'), findsOneWidget);
    await app.tapText('Cancel');
    expect(await activities(app, tue), ['Lunch 12:00 pm']);
    expect((await lines(app))['B'], '3:00 to 3:30 pm, 30 min');
    await slide();
    await app.tapText('Move it to 12:30 pm, today only');
    expect(await activities(app, tue), ['Lunch 12:30 pm']);
    expect(await lines(app), {'A': '11:45 am to 12:00 pm, 15 min', 'B': '12:00 to 12:30 pm, 30 min'});
  });

  testWidgets('a long press anywhere on a task in the list lifts it too', (tester) async {
    final app = await open(tester, prepare: (db) => addTasks(db, [task('A', 15), task('B', 30)], start: 720));
    final [_, b] = await on(app, tue);
    final from = tester.getCenter(find.descendant(of: key('open-${b.id}'), matching: find.text('B')));
    final hand = await tester.startGesture(from);
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 20; i++) {
      await hand.moveBy(const Offset(0, -6));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await hand.up();
    await app.settle();
    expect(await lines(app), {'B': '12:00 to 12:30 pm, 30 min', 'A': '12:30 to 12:45 pm, 15 min'});
  });

  testWidgets('in the plan a screen reader can move a task up and down', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await open(tester, prepare: (db) => addTasks(db, [task('A', 15), task('B', 30)], start: 720));
    final b = (await on(app, tue)).last;
    final up = CustomSemanticsAction.getIdentifier(const CustomSemanticsAction(label: 'Move up'));
    final down = CustomSemanticsAction.getIdentifier(const CustomSemanticsAction(label: 'Move down'));
    SemanticsNode node() {
      var n = tester.getSemantics(card(b.id));
      while (n.getSemanticsData().customSemanticsActionIds?.isEmpty ?? true) {
        n = n.parent!;
      }
      return n;
    }

    expect(node().getSemanticsData().customSemanticsActionIds, [up], reason: 'the last one cannot go further down');
    node().owner!.performAction(node().id, SemanticsAction.customAction, up);
    await app.settle();
    expect(await lines(app), {'B': '12:00 to 12:30 pm, 30 min', 'A': '12:30 to 12:45 pm, 15 min'});
    expect(node().getSemanticsData().customSemanticsActionIds, [down]);
    handle.dispose();
  });

  // One day at a time

  testWidgets('a day shows nothing of the next day, whatever the switches say', (tester) async {
    final app = await open(
      tester,
      now: tuesday(20, 0),
      prepare: (db) async {
        for (var d = 0; d < 3; d++) {
          await addActivity(db, 'Walk ${tue.add(d).weekdayName}', 405, 45, day: tue.add(d));
        }
        await addActivity(db, 'Call', 1260, 30);
        await addTasks(db, [task('Long', 240), task('Longer', 300), task('Longest', 360)], start: 1200);
        await addTasks(db, [task('Of Wednesday', 30)], day: tue.add(1));
      },
    );
    for (final (toggle, around) in [
      (null, true),
      ('plan-fill', true),
      ('plan-around', false),
      ('plan-around', true),
      ('plan-fill', true),
    ]) {
      if (toggle != null) await app.tap(toggle);
      expect(find.textContaining('Wednesday 6'), findsNothing);
      expect(find.text('Walk Wednesday'), findsNothing);
      expect(find.text('Of Wednesday'), findsNothing);
      expect(find.text(around ? 'Call' : 'Same time as Call'), findsOneWidget);
      expect(await lines(app), {
        'Long': around ? '9:30 pm to 1:30 am, 4 hr' : 'Now, until 12:00 am',
        'Longer': around ? 'Does not fit today, 5 hr' : '12:00 to 5:00 am, 5 hr',
        'Longest': 'Does not fit today, 6 hr',
      });
    }
  });

  testWidgets('the box for tasks that do not fit shows two, and the others when those have moved', (tester) async {
    final app = await open(
      tester,
      now: tuesday(20, 0),
      prepare: (db) => addTasks(db, [
        for (final n in ['One', 'Two', 'Three']) task(n, 600),
      ], start: 1200),
    );
    for (final (n, more) in [('One', 1), ('Two', 0), ('Three', 0)]) {
      expect(find.text('and 1 more'), more == 1 ? findsOneWidget : findsNothing);
      await app.tap('next-day-${(await on(app, tue)).firstWhere((t) => t.name == n).id}');
    }
    expect(find.text('Does not fit today'), findsNothing);
    expect(find.text('Three does not fit on Wednesday either.'), findsOneWidget);
    expect(await on(app, tue.add(1)), hasLength(3));
  });

  testWidgets('a task that does not fit moves to the next day with one tap', (tester) async {
    final app = await open(
      tester,
      now: tuesday(20, 0),
      prepare: (db) async {
        await addTasks(db, [task('Long', 540)], start: 1200);
        await addTasks(db, [task('Of Wednesday', 30)], day: tue.add(1));
      },
    );
    await fillIn(app, 'Late', 60);
    await app.tap(button('Add task').last);
    expect(find.textContaining('Next free slot'), findsNothing, reason: 'there is none');
    await app.tapText('Start now and push the others');
    expect(await lines(app), {'Late': 'Now, until 9:00 pm', 'Long': 'Does not fit today, 9 hr'});
    final long = (await on(app, tue)).firstWhere((t) => t.name == 'Long');
    expect(key('next-day-${long.id}').hitTestable(), findsOneWidget, reason: 'in sight without scrolling');
    await app.tap('next-day-${long.id}');
    expect(find.text('Long is now on Wednesday, 9:30 am to 6:30 pm.'), findsOneWidget);
    expect([for (final t in await on(app, tue)) t.name], ['Late']);
    expect([for (final t in await on(app, tue.add(1))) t.name], ['Of Wednesday', 'Long']);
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
    // Since Step 7 the tasks stand there too, at the same times.
    expect(find.text('0 of 2 done today'), findsOneWidget);
    expect(find.textContaining('9:45 to 10:05 am', findRichText: true), findsOneWidget);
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

import 'package:dear_day/app/controls.dart' show TickButton;
import 'package:dear_day/app/state.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:dear_day/time/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';
import 'time_checks.dart' show addActivity, tue;

/// How the parts of the app work together.
void main() {
  Finder key(String k) => find.byKey(ValueKey(k));
  Finder within(String k, Object what) => find.descendant(of: key(k), matching: what is IconData ? find.byIcon(what) : find.text('$what'));

  /// The line with the time under a name.
  String line(WidgetTester t, Task task) => t
      .widgetList<Text>(find.descendant(of: key('open-${task.id}'), matching: find.byType(Text)))
      .where((w) => w.data == null)
      .map((w) => w.textSpan!.toPlainText(includePlaceholders: false))
      .single;

  Future<List<Task>> on(App app, Day day) async => (await app.tester.runAsync(() => TimeStore(app.db).read(day)))!.tasks;
  Future<void> put(AppDatabase db, String name, int minutes, {Day? day, int start = 540}) =>
      TimeStore(db).add(day ?? tue, (name: name, emoji: '📝', colour: 4, guess: Guess(minutes, minutes, minutes)), start: start);
  Future<void> go(App app, Module to) async {
    app.container.read(moduleProvider.notifier).open(to);
    await app.settle();
  }

  group('tasks of Time in Activity', () {
    testWidgets('stand at their time on the tablet, and a tick counts on both pages', (tester) async {
      final app = await startApp(
        tester,
        size: squareTablet,
        samples: false,
        prepare: (db) async {
          await addActivity(db, 'Call', 570, 30);
          await put(db, 'Report', 60);
          await put(db, 'Letters', 200);
        },
      );
      final [report, letters] = await on(app, tue);
      expect(line(tester, report), '10:00 to 11:00 am');
      expect(line(tester, letters), '11:00 am to 2:20 pm');
      expect(within('open-${report.id}', Icons.hourglass_top_rounded), findsOneWidget);
      // Above each other in the order of their times.
      final tops = [
        for (final name in ['Call', 'Report', 'Letters']) tester.getTopLeft(find.text(name)).dy,
      ];
      expect(tops, [...tops]..sort());

      await app.tap('tick-${report.id}');
      expect((await on(app, tue)).first.done, isTrue);
      await go(app, Module.time);
      expect(tester.widget<TickButton>(key('tick-${report.id}')).done, isTrue);
      await app.tap('tick-${report.id}');
      await go(app, Module.activity);
      expect(tester.widget<TickButton>(key('tick-${report.id}')).done, isFalse);
    });

    testWidgets('open their own sheet, where they are changed', (tester) async {
      final app = await startApp(tester, size: squareTablet, samples: false, prepare: (db) => put(db, 'Report', 60));
      final report = (await on(app, tue)).single;
      await app.tap('open-${report.id}');
      expect(key('skip'), findsNothing);
      await app.tap('task-done');
      expect((await on(app, tue)).single.done, isTrue);
      await app.tap('task-done');
      await app.tap('task-edit');
      await app.type('name', 'Final report');
      await app.tapText('Save');
      expect(find.text('Final report'), findsOneWidget);
      await app.tap('open-${report.id}');
      await app.tap('task-remove');
      await app.tapText('Remove it');
      expect(find.text('Final report'), findsNothing);
      expect(await on(app, tue), isEmpty);
    });

    testWidgets('move there as soon as something takes their place', (tester) async {
      final app = await startApp(tester, size: squareTablet, samples: false, prepare: (db) => put(db, 'Report', 60));
      final report = (await on(app, tue)).single;
      expect(line(tester, report), '9:00 to 10:00 am');
      await tester.runAsync(() => addActivity(app.db, 'Dentist', 540, 45));
      await app.settle();
      expect(line(tester, report), '9:45 to 10:45 am');
    });

    testWidgets('say how long they really took', (tester) async {
      final app = await startApp(tester, size: squareTablet, samples: false, prepare: (db) => put(db, 'Report', 60));
      final store = TimeStore(app.db), report = (await on(app, tue)).single;
      // One at a time: the page reads in between.
      await tester.runAsync(() => store.tick(report, done: true, minute: 610));
      await app.settle();
      await tester.runAsync(() => store.setReal(report, 50));
      await app.settle();
      expect(line(tester, report), '9:00 to 10:00 am, took 50\u00a0min');
      // The hourglass stands in front, so it never ends up alone on a line of its own.
      final sign = tester.getRect(within('open-${report.id}', Icons.hourglass_top_rounded)), name = tester.getRect(find.text('Report'));
      expect(sign.left - name.left, closeTo(0, 1));
      expect(sign.top - name.bottom, closeTo(3, 4));
    });

    for (final (name, size) in [('tablet', squareTablet), ('phone', phone)]) {
      testWidgets('count in the week and in the suns of the month on a $name', (tester) async {
        final app = await startApp(
          tester,
          size: size,
          samples: false,
          prepare: (db) async {
            await addActivity(db, 'Call', 570, 30);
            await put(db, 'Report', 60);
            await put(db, 'Trip', 90, day: tue.add(1));
          },
        );
        final report = (await on(app, tue)).single;
        await tester.runAsync(() => TimeStore(app.db).tick(report, done: true, minute: 660));
        await app.tap('view-week');
        expect(find.textContaining('1 of 3 done, 1 hr of 3 hr', findRichText: true), findsOneWidget);
        expect(find.descendant(of: key('week-${tue.number}'), matching: find.text('1 of 2 done')), findsOneWidget);
        expect(find.descendant(of: key('week-${tue.add(1).number}'), matching: find.text('1 planned')), findsOneWidget);
        if (size == squareTablet) {
          await app.tap('open-${report.id}');
          expect(key('task-done'), findsOneWidget);
          await tester.tapAt(const Offset(5, 5));
          await app.settle();
        } else {
          expect(find.text('📝'), findsNWidgets(2));
        }
        await app.tap('view-month');
        expect(find.bySemanticsLabel('Tuesday 29 December, 1 of 2 done'), findsOneWidget);
        expect(find.bySemanticsLabel('Wednesday 30 December, 0 of 1 done'), findsOneWidget);
      });
    }

    testWidgets('on a phone they count in the bars, and another day opens where its first one is', (tester) async {
      final app = await startApp(
        tester,
        samples: false,
        prepare: (db) async {
          await put(db, 'Report', 30);
          await put(db, 'Shelf', 30, day: tue.add(1), start: 900);
        },
      );
      final report = (await on(app, tue)).single;
      expect(find.text('0 of 1 done today'), findsOneWidget);
      await app.tap('tick-${report.id}');
      expect(find.text('1 of 1 done today'), findsOneWidget);
      await app.tap('strip-${tue.add(1).number}');
      expect(find.text('Afternoon'), findsOneWidget);
      expect(find.text('Shelf'), findsOneWidget);
      expect(within('bar-morning', 'Nothing planned'), findsOneWidget);
    });

    testWidgets('a task that does not fit its day is not there', (tester) async {
      final app = await startApp(
        tester,
        size: squareTablet,
        samples: false,
        prepare: (db) async {
          await put(db, 'Report', 60);
          await put(db, 'Endless', 1400);
        },
      );
      expect(find.text('Report'), findsOneWidget);
      expect(find.text('Endless'), findsNothing);
      await app.tap('view-month');
      expect(find.bySemanticsLabel('Tuesday 29 December, 0 of 1 done'), findsOneWidget);
    });

    testWidgets('a new activity is offered a time that no task has', (tester) async {
      final app = await startApp(tester, size: squareTablet, samples: false, prepare: (db) => put(db, 'Report', 60, start: 495));
      await app.tap('add');
      expect(find.textContaining('9:15'), findsWidgets);
    });
  });
}

import 'package:dear_day/activity/rules/model.dart';
import 'package:dear_day/activity/rules/schedule.dart';
import 'package:dear_day/activity/store.dart';
import 'package:dear_day/app/controls.dart' show TickButton;
import 'package:dear_day/app/state.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/food/store.dart';
import 'package:dear_day/reflect/rules/span.dart';
import 'package:dear_day/reflect/ui/writing_page.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:dear_day/time/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'food_checks.dart' show eatenOn, poha;
import 'harness.dart';
import 'reflect_checks.dart' show saved;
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
  Future<List<Occurrence>> activitiesOn(App app) async =>
      Schedule((await app.tester.runAsync(() => ActivityStore(app.db).read(tue, tue)))!, DayParts.standard).on(tue);
  Future<void> go(App app, Module to) async {
    app.container.read(moduleProvider.notifier).open(to);
    await app.settle();
  }

  Future<void> back(App app) async {
    await app.tester.binding.handlePopRoute();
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

  group('writing about an activity or a task', () {
    final android = TargetPlatformVariant.only(TargetPlatform.android);
    Future<void> done(App app) => app.tap('done');

    for (final (name, size) in [('tablet', squareTablet), ('phone', phone)]) {
      testWidgets('a page with its time, which is opened again the next time, on a $name', (tester) async {
        final app = await startApp(
          tester,
          size: size,
          samples: false,
          now: tuesday(11, 0),
          prepare: (db) => addActivity(db, 'Call', 570, 45),
        );
        await app.tapText('Call');
        await app.tapText('Write about it');
        await app.type('words', 'We agreed on March.');
        await done(app);
        expect(find.text('Call'), findsOneWidget, reason: 'back where it began, without the sheet');
        expect(key('done'), findsNothing);
        final r = (await saved(app)).single;
        expect((r.text, r.span, r.day), ('We agreed on March.', const Span(570, 615), tue));

        await app.tapText('Call');
        expect(find.text('Write about it'), findsNothing);
        await app.tapText('Read what you wrote');
        expect(find.textContaining('agreed on March'), findsOneWidget);
        await app.type('words', 'We agreed on April.');
        await done(app);
        expect((await saved(app)).single.text, 'We agreed on April.');
      }, variant: android);
    }

    testWidgets('the real time counts when it was entered, and what was written before is still found', (tester) async {
      final app = await startApp(
        tester,
        size: squareTablet,
        samples: false,
        now: tuesday(11, 0),
        prepare: (db) async {
          await addActivity(db, 'Call', 570, 45);
          await addActivity(db, 'Walk', 480, 30);
        },
      );
      final store = ActivityStore(app.db);
      Future<void> really(String name, int start, int length) async {
        final o = (await activitiesOn(app)).singleWhere((o) => o.details.name == name);
        await tester.runAsync(() => store.mark(o, Mark.done, actualStart: start, actualLength: length));
        await app.settle();
      }

      await really('Call', 580, 50);
      await app.tapText('Call');
      await app.tapText('Write about it');
      await app.type('words', 'Late');
      await done(app);
      expect((await saved(app)).single.span, const Span(580, 630));

      await app.tapText('Walk');
      await app.tapText('Write about it');
      await app.type('words', 'Cold');
      await done(app);
      await really('Walk', 485, 40);
      await app.tapText('Walk');
      await app.tapText('Read what you wrote');
      expect(find.textContaining('Cold'), findsOneWidget);
    }, variant: android);

    testWidgets('only once it has begun or is done, and never for a day to come', (tester) async {
      final app = await startApp(
        tester,
        size: squareTablet,
        samples: false,
        now: tuesday(11, 0),
        prepare: (db) async {
          await addActivity(db, 'Tea', 960, 30);
          await addActivity(db, 'Trip', 540, 30, day: tue.add(1));
          await addActivity(db, 'Film', 1200, 90, day: tue.add(-1));
        },
      );
      await app.tapText('Tea');
      expect(key('write-about'), findsNothing);
      await app.tap('done');
      expect(key('write-about'), findsOneWidget);
      await back(app);
      await app.tap('strip-${tue.add(1).number}');
      await app.tapText('Trip');
      expect(key('write-about'), findsNothing);
      await back(app);
      await app.tap('strip-${tue.add(-1).number}');
      await app.tapText('Film');
      await app.tap('write-about');
      await app.type('words', 'Long');
      await done(app);
      expect((await saved(app, tue.add(-1))).single.span, const Span(1200, 1290));
    }, variant: android);

    testWidgets('a task too, from Activity and from Time, with the time it really took', (tester) async {
      final app = await startApp(tester, size: squareTablet, samples: false, now: tuesday(11, 0), prepare: (db) => put(db, 'Report', 60));
      final report = (await on(app, tue)).single, store = TimeStore(app.db);
      await app.tap('open-${report.id}');
      await app.tap('write-about');
      await app.type('words', 'Went well');
      await done(app);
      expect((await saved(app)).single.span, const Span(540, 600));
      await tester.runAsync(() => store.tick(report, done: true, minute: 600));
      await app.settle();
      await tester.runAsync(() => store.setReal(report, 50));
      await app.settle();
      await go(app, Module.time);
      await app.tap('open-${report.id}');
      await app.tapText('Read what you wrote');
      await app.type('words', '');
      await done(app);
      expect(await saved(app), isEmpty);
      await app.tap('open-${report.id}');
      await app.tap('write-about');
      await app.type('words', 'Quick');
      await done(app);
      expect((await saved(app)).single.span, const Span(540, 590));
    }, variant: android);

    testWidgets('a task without a time cannot be written about', (tester) async {
      final app = await startApp(
        tester,
        size: squareTablet,
        samples: false,
        now: tuesday(11, 0),
        prepare: (db) async {
          await put(db, 'Report', 60);
          await put(db, 'Endless', 1400);
        },
      );
      await go(app, Module.time);
      await app.tap('open-${(await on(app, tue)).last.id}');
      expect(key('task-done'), findsOneWidget);
      expect(key('write-about'), findsNothing);
    });

    testWidgets('pressed twice it opens one page, and an empty one leaves nothing behind', (tester) async {
      final app = await startApp(
        tester,
        size: squareTablet,
        samples: false,
        now: tuesday(11, 0),
        prepare: (db) => addActivity(db, 'Call', 570, 45),
      );
      await app.tapText('Call');
      final at = tester.getCenter(key('write-about'));
      await tester.tapAt(at);
      await tester.tapAt(at);
      await app.settle();
      expect(find.byType(WritingPage), findsOneWidget);
      await done(app);
      expect(find.byType(WritingPage), findsNothing);
      expect(find.text('Add activity'), findsOneWidget);
      expect(await saved(app), isEmpty);
    }, variant: android);

    testWidgets('a night after midnight still belongs to its day', (tester) async {
      final app = await startApp(
        tester,
        size: squareTablet,
        samples: false,
        now: tuesday(25, 30),
        prepare: (db) => addActivity(db, 'Film', 1410, 100),
      );
      await app.tapText('Film');
      await app.tap('write-about');
      await app.type('words', 'Long');
      await done(app);
      expect((await saved(app)).single.span, const Span(1410, 1510));
    }, variant: android);
  });

  group('food from a meal', () {
    Future<App> withLunch(WidgetTester tester, {DateTime? now, Size size = squareTablet, Mark mark = Mark.open}) async {
      final app = await startApp(
        tester,
        size: size,
        samples: false,
        now: now ?? tuesday(14, 0),
        prepare: (db) async {
          await FoodStore(db).saveFood(poha);
          await addActivity(db, 'Lunch', 780, 45);
          await addActivity(db, 'Badminton', 1050, 60);
        },
      );
      if (mark != Mark.open) {
        final o = (await activitiesOn(app)).first;
        await tester.runAsync(() => ActivityStore(app.db).mark(o, mark));
        await app.settle();
      }
      return app;
    }

    Future<Mark> lunch(App app) async => (await activitiesOn(app)).first.mark;
    Future<void> addPoha(App app) async {
      await app.type('find-food', 'poha');
      await app.tapText('My poha');
      await app.tapText('Add');
    }

    for (final (name, size) in [('tablet', squareTablet), ('phone', phone)]) {
      testWidgets('it gets the time of the meal and ticks it, which can be undone, on a $name', (tester) async {
        final app = await withLunch(tester, size: size);
        await app.tapText('Lunch');
        await app.tapText('Log food');
        expect(await lunch(app), Mark.open, reason: 'nothing is eaten yet');
        await addPoha(app);
        await app.tapText('Done');
        expect((await eatenOn(app)).single.minute, 780);
        expect(await lunch(app), Mark.done);
        expect(find.text('Lunch is ticked as done.'), findsOneWidget);
        await app.tapText('Undo');
        expect(await lunch(app), Mark.open);
        expect(await eatenOn(app), hasLength(1), reason: 'the food stays');
      });
    }

    testWidgets('eaten before its time, it gets the time it is now', (tester) async {
      final app = await withLunch(tester, now: tuesday(12, 20));
      await app.tapText('Lunch');
      await app.tap('log-food');
      await addPoha(app);
      expect((await eatenOn(app)).single.minute, 740);
    });

    testWidgets('closed without a food nothing is ticked and nothing is said', (tester) async {
      final app = await withLunch(tester);
      await app.tapText('Lunch');
      await app.tap('log-food');
      await back(app);
      expect(await lunch(app), Mark.open);
      expect(find.textContaining('ticked'), findsNothing);
    });

    testWidgets('all food taken back takes the tick away again', (tester) async {
      final app = await withLunch(tester, mark: Mark.skipped);
      await app.tapText('Lunch');
      await app.tap('log-food');
      await addPoha(app);
      expect(await lunch(app), Mark.done);
      await app.tap(find.byTooltip('Remove My poha'));
      expect(await lunch(app), Mark.skipped);
      await back(app);
      expect(find.textContaining('ticked'), findsNothing);
    });

    testWidgets('a meal that was done before keeps its tick, and nothing is said', (tester) async {
      final app = await withLunch(tester);
      final o = (await activitiesOn(app)).first;
      await tester.runAsync(() => ActivityStore(app.db).mark(o, Mark.done, actualStart: 795, actualLength: 30));
      await app.settle();
      await app.tapText('Lunch');
      await app.tap('log-food');
      await addPoha(app);
      await app.tapText('Done');
      expect((await eatenOn(app)).single.minute, 795, reason: 'the real time counts');
      expect(find.textContaining('ticked'), findsNothing);
      final after = (await activitiesOn(app)).first;
      expect((after.mark, after.actualStart, after.actualLength), (Mark.done, 795, 30));
    });

    testWidgets('only from meals, and not for a day to come', (tester) async {
      final app = await withLunch(tester);
      await tester.runAsync(() => addActivity(app.db, 'Dinner', 1200, 45, day: tue.add(1)));
      await app.tapText('Badminton');
      expect(key('log-food'), findsNothing);
      await back(app);
      await app.tap('strip-${tue.add(1).number}');
      await app.tapText('Dinner');
      expect(key('log-food'), findsNothing);
    });

    testWidgets('pressed twice it opens one list, and the tablet may be turned meanwhile', (tester) async {
      final app = await withLunch(tester);
      await app.tapText('Lunch');
      final at = tester.getCenter(key('log-food'));
      await tester.tapAt(at);
      await tester.tapAt(at);
      await app.settle();
      tester.view.physicalSize = tester.view.physicalSize.flipped;
      await app.settle();
      await addPoha(app);
      await app.tapText('Done');
      expect(key('find-food'), findsNothing);
      expect(await lunch(app), Mark.done);
      expect(find.text('Lunch is ticked as done.'), findsOneWidget);
      await app.tapText('Undo');
      expect(await lunch(app), Mark.open);
    });
  });
}

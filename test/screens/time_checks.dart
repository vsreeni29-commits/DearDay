import 'package:dear_day/activity/rules/model.dart';
import 'package:dear_day/activity/store.dart';
import 'package:dear_day/app/controls.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/time/rules/day_plan.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:dear_day/time/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'checks.dart';
import 'harness.dart';

final tue = Day.ymd(2026, 12, 29);

/// A task whose three guesses are all [minutes], or [guess].
TaskDetails task(String name, int minutes, {Guess? guess}) =>
    (name: name, emoji: '📌', colour: name.length % 6, guess: guess ?? Guess(minutes, minutes, minutes));

Future<void> addTasks(AppDatabase db, List<TaskDetails> tasks, {Day? day, int start = 540}) async {
  for (final t in tasks) {
    await TimeStore(db).add(day ?? tue, t, start: start);
  }
}

Future<void> addActivity(AppDatabase db, String name, int start, int length, {Day? day}) =>
    ActivityStore(db).addOneOff(day ?? tue, Details(name: name, emoji: '📞', colour: 1, start: start, length: length));

Future<void> openTime(App app) => app.tap(find.byKey(const ValueKey('rail-Time')).evaluate().isEmpty ? 'tab-Time' : 'rail-Time');

/// Shows the tasks or the plan. Both are there already on a wide tablet.
Future<void> show(App app, String view) async {
  final page = find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable));
  app.tester.state<ScrollableState>(page.first).position.jumpTo(0);
  await app.settle();
  if (find.byKey(ValueKey('view-$view')).evaluate().isNotEmpty) await app.tap('view-$view');
}

/// Scrolls until [what] is built and in sight. Looks in the open form when there is one, or in the first list.
Future<void> bring(App app, Finder what) async {
  final t = app.tester, form = find.byType(Panel);
  final lists = find.descendant(of: form.evaluate().isEmpty ? find.byType(CustomScrollView) : form.last, matching: find.byType(Scrollable));
  if (what.evaluate().isEmpty) {
    final at = t.state<ScrollableState>(lists.first).position..jumpTo(0);
    await app.settle();
    while (what.evaluate().isEmpty && at.pixels < at.maxScrollExtent) {
      at.jumpTo((at.pixels + 150).clamp(0, at.maxScrollExtent));
      await app.settle();
    }
  }
  await t.ensureVisible(what.first);
  await app.settle();
}

/// Types in a field of the open form, wherever it is.
Future<void> fill(App app, String key, String text) async {
  await bring(app, find.byKey(ValueKey(key)));
  await app.type(key, text);
}

/// Every Time screen and form at every size, at normal and double text size.
void timeLayoutTests(Map<String, Size> sizes) {
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      Future<App> start(WidgetTester tester, {bool samples = true, DateTime? now, Future<void> Function(AppDatabase)? prepare}) async {
        final app = await startApp(tester, size: size, textScale: scale, samples: samples, now: now ?? tuesday(14, 40), prepare: prepare);
        await openTime(app);
        return app;
      }

      /// Checks a page from its top to its end.
      Future<void> through(App app, Finder scrollable) async {
        final tester = app.tester;
        for (var i = 0; i < 12; i++) {
          final at = tester.state<ScrollableState>(scrollable).position;
          await check(tester);
          if (at.pixels >= at.maxScrollExtent - 1) return;
          at.jumpTo((at.pixels + at.viewportDimension * .8).clamp(0, at.maxScrollExtent));
          await app.settle();
        }
      }

      Finder pages(WidgetTester t) => find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable));

      testWidgets('$name, text x$scale: tasks and plan', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester);
        for (final view in ['tasks', 'plan']) {
          await show(app, view);
          final both = pages(tester).evaluate().length;
          for (var i = 0; i < both; i++) {
            tester.state<ScrollableState>(pages(tester).at(i)).position.jumpTo(0);
            await app.settle();
            await through(app, pages(tester).at(i));
          }
          if (both > 1) break;
        }
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: task form, task sheet, unfinished tasks and settings', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester);
        await bring(app, find.byKey(const ValueKey('add-task')));
        await app.tap('add-task');
        await check(tester);
        await fill(app, 'length-Optimistic', '45');
        await fill(app, 'length-Most likely', '30');
        await fill(app, 'length-Pessimistic', 'soon');
        final form = find.descendant(of: find.byType(Panel), matching: find.byType(Scrollable)).first;
        await through(app, form);
        await fill(app, 'length-Most likely', '1:30');
        await fill(app, 'length-Pessimistic', '200');
        tester.state<ScrollableState>(form).position.jumpTo(0);
        await app.settle();
        await through(app, form);
        await app.tap(find.byTooltip('Close').last);

        await show(app, 'tasks');
        await bring(app, find.text('Choose'));
        await app.tapText('Choose');
        await check(tester);
        await app.tap(find.byTooltip('Close').last);

        if (find.byKey(const ValueKey('view-plan')).evaluate().isNotEmpty) {
          await show(app, 'plan');
          await bring(app, find.byKey(const ValueKey('plan-setup')));
          await app.tap('plan-setup');
          await check(tester);
          await app.tap(find.byTooltip('Close').last);
          await show(app, 'tasks');
        }

        await bring(app, find.text('Book the train tickets'));
        await app.tap(find.text('Book the train tickets').first);
        expect(find.text('Really took'), findsOneWidget);
        await check(tester);
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: what is there already, an activity in the way, and a task that does not fit', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(
          tester,
          samples: false,
          now: tuesday(21, 5),
          prepare: (db) async {
            await addTasks(db, [task('Research reflections', 45), task('Congratulations letters', 25), task('Kitchen', 20)], start: 1260);
            await addActivity(db, 'Conference call', 1350, 60);
          },
        );
        await bring(app, find.byKey(const ValueKey('add-task')));
        await app.tap('add-task');
        await fill(app, 'name', 'Repaint the whole kitchen');
        for (final guess in ['Optimistic', 'Most likely', 'Pessimistic']) {
          await fill(app, 'length-$guess', '390');
        }
        await app.tap(find.ancestor(of: find.text('Add task'), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)).last);
        expect(find.textContaining('is taken'), findsOneWidget);
        await check(tester);
        await app.tapText('Start now and push the others');
        expect(find.textContaining('Move Conference call'), findsOneWidget);
        await check(tester);
        await app.tapText('Keep it, and continue after it');
        await show(app, 'plan');
        await bring(app, find.text('Does not fit today'));
        await check(tester);
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: an empty day, a task that fits nowhere and one past midnight', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(
          tester,
          samples: false,
          now: tuesday(21, 5),
          prepare: (db) async {
            for (var d = 0; d < 3; d++) {
              await addActivity(db, 'Sleep', 1350 + (d == 0 ? 60 : 0), 480, day: tue.add(d));
              await addActivity(db, 'Conference', 540, 720, day: tue.add(d + 1));
            }
            await addTasks(db, [task('Research reflections', 150), task('Repaint the whole kitchen', 900)], start: 1290);
            await TimeStore(db).setUp(tue.add(1), const PlanDay(start: 1380, around: false));
            await addTasks(db, [task('Congratulations letters', 90)], day: tue.add(1));
          },
        );
        for (final day in [tue, tue.add(1), tue.add(2)]) {
          await app.tap('strip-${day.number}');
          for (final view in ['tasks', 'plan']) {
            await show(app, view);
            await check(tester);
          }
        }
        handle.dispose();
      }, variant: platformOf(name));
    }
  }
}

/// Adds [t] with its own start, after the other tasks of that day.
Future<void> addTaskAt(AppDatabase db, TaskDetails t, int from, {Day? day}) async {
  final d = day ?? tue, store = TimeStore(db), saved = await store.read(d);
  await store.add(d, t, start: from);
  final now = await store.read(d);
  await store.arrange(DayPlan(day: d, tasks: [...saved.tasks, now.tasks.last.startingAt(from)], setup: now.setup!, limit: 1740));
}

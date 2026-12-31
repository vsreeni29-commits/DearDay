import 'package:dear_day/app/controls.dart';
import 'package:dear_day/app/home.dart';
import 'package:dear_day/goals/rules/forecast.dart';
import 'package:dear_day/goals/store.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'checks.dart';
import 'harness.dart';
import 'money_checks.dart' show dec29, openMoney, through;

Future<void> openGoals(App app) => app.tap(find.byKey(const ValueKey('rail-Goals')).evaluate().isEmpty ? 'tab-Goals' : 'rail-Goals');

Future<GoalBook> goalBook(App app) async => (await app.tester.runAsync(() => GoalStore(app.db).read()))!;
Future<GoalPlan> goalPlan(App app) async => (await app.tester.runAsync(() => GoalStore(app.db).plan(dec29)))!;

/// ₹15,000 on the 5th of each month, for a loan.
Repeat emi({String id = 'emi', int amount = 1500000, int day = 5}) => Repeat(
  id: id,
  title: 'Laptop EMI',
  category: loanCategory,
  kind: Kind.spent,
  amount: amount,
  dayOfMonth: day,
  month: monthOf(dec29),
  since: dec29,
);

/// Scrolls the page to [what], as its owner would, and taps it. A long list only holds what is near.
Future<void> reach(App app, Finder what) async {
  final lists = find.descendant(
    of: find.byType(Home),
    matching: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down && w.restorationId != 'editable'),
  );
  for (var n = 0; n < lists.evaluate().length && what.evaluate().isEmpty; n++) {
    final at = app.tester.state<ScrollableState>(lists.at(n)).position..jumpTo(0);
    await app.settle();
    while (what.evaluate().isEmpty && at.pixels < at.maxScrollExtent - 1) {
      at.jumpTo((at.pixels + at.viewportDimension * .6).clamp(0, at.maxScrollExtent));
      await app.settle();
    }
  }
  await app.tap(what.last);
}

Future<void> openGoal(App app, String id) => reach(app, find.byKey(ValueKey('open-$id')));

/// Nothing can be written into [table] until the returned function was called.
Future<Future<void> Function()> failToSave(App app, String table) async {
  Future<void> run(String sql) => app.tester.runAsync(() => app.db.customStatement(sql));
  await run("CREATE TRIGGER broken BEFORE INSERT ON $table BEGIN SELECT RAISE(ABORT, 'broken'); END");
  return () => run('DROP TRIGGER broken');
}

void goalsLayoutTests(Map<String, Size> sizes) {
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      Future<App> start(WidgetTester tester, {bool samples = true}) async {
        final app = await startApp(tester, size: size, textScale: scale, samples: samples, now: tuesday(19, 30));
        await openGoals(app);
        return app;
      }

      testWidgets('$name, text x$scale: the page, and before there is a goal', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester);
        await through(app, find.byType(Home), pages: 9);
        await openMoney(app);
        await through(app, find.byType(Home), pages: 2);
        await tester.pumpWidget(const SizedBox());
        await through(await start(tester, samples: false), find.byType(Home));
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: one goal, a loan and the question', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester);
        Future<void> back() async {
          await tester.binding.handlePopRoute();
          await app.settle();
        }

        for (final id in ['car', 'laptop', 'fund']) {
          await openGoal(app, id);
          await app.tap('more-2000');
          await through(app, find.byType(Panel), pages: 6);
          await back();
        }
        await reach(app, find.text('Another amount'));
        await through(app, find.byType(Panel));
        await back();
        await openGoal(app, 'fund');
        await app.tap('goal-out');
        await app.type('goal-amount', '2 crore');
        await through(app, find.byType(Panel).last);
        await back();
        await back();
        await reach(app, find.byKey(const ValueKey('goals-ask')));
        await through(app, find.byType(Panel));
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: the forms', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester, samples: false);
        await app.tap('add-goal');
        await app.tapText('Save');
        await through(app, find.byType(Panel));
        await app.type('goal-target', '12345678.90');
        await app.tapText('Somewhere else');
        await app.tapText('The date');
        await app.tap('goal-by');
        await check(tester);
        await app.tap('year-after');
        await app.tap(find.byKey(ValueKey('pick-month-${monthOf(dec29) + 19}')));
        await through(app, find.byType(Panel));
        await tester.binding.handlePopRoute();
        await app.settle();
        await app.tap('add-loan');
        await app.tapText('Save');
        await through(app, find.byType(Panel));
        await app.type('loan-owed', '12345678');
        await app.type('rate', '12.75');
        await app.type('loan-emi', '1000');
        await through(app, find.byType(Panel));
        handle.dispose();
      }, variant: platformOf(name));
    }
  }
}

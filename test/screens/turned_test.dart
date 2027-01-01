import 'package:dear_day/money/rules/repeats.dart' show monthOf;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'food_checks.dart';
import 'goals_checks.dart';
import 'harness.dart';
import 'money_checks.dart';
import 'time_checks.dart';

/// The page behind a question is built anew when the tablet is turned or the keyboard opens. The answer still counts.
void main() {
  Future<void> turn(App app) async {
    final view = app.tester.view;
    view.physicalSize = view.physicalSize.flipped;
    await app.settle();
  }

  for (final size in [squareTablet, squareTablet.flipped]) {
    final held = size == squareTablet ? 'sideways' : 'upright';

    for (final page in ['Activity', 'Time', 'Reflect', 'Food']) {
      testWidgets('a date chosen while the tablet is turned, $page first held $held', (tester) async {
        final app = await startApp(tester, size: size, samples: false);
        await app.tapText(page);
        await app.tap('pick-date');
        await turn(app);
        await app.tap(find.text('24').hitTestable());
        await app.tapText('OK');
        expect(find.textContaining('24 December'), findsWidgets);
      });
    }

    testWidgets('a month chosen while the tablet is turned, first held $held', (tester) async {
      final app = await startApp(tester, size: size, samples: false);
      await openMoney(app);
      await app.tap('pick-date');
      await turn(app);
      await app.tap(find.byTooltip('Previous month'));
      await app.tap(find.text('24').hitTestable());
      await app.tapText('OK');
      expect(find.text('November'), findsWidgets);
    });

    testWidgets('a sentence written while the tablet is turned, first held $held', (tester) async {
      final app = await startApp(tester, size: size, samples: false);
      await openMoney(app);
      await app.tap('speak');
      await app.type('sentence', '250 for lunch by debit card');
      await turn(app);
      await app.tapText('Check it');
      expect(find.text('Is this right?'), findsOneWidget);
    });

    testWidgets('a food, its label, its time and a target while the tablet is turned, first held $held', (tester) async {
      final app = await foodPage(tester, size: size);
      await app.tap('camera');
      await turn(app);
      app.pictures.live!.holdCode('8901234567890');
      await app.settle();
      await turn(app);
      await app.tapText('Type in the label');
      await app.type('label-name', 'Made-up biscuits');
      await turn(app);
      await app.type('label-energy', '480');
      await app.tapText('Save');
      await app.type('count', '30');
      await turn(app);
      expect(inside('bite-values', '144 kcal'), findsOneWidget);
      await app.tap('eaten-on');
      await turn(app);
      await app.tap(find.text('28').hitTestable());
      await app.tapText('OK');
      await app.tapText('Add');
      await app.tap('photo-done');
      final there = (await eatenOn(app, tuesdayDay.add(-1))).single;
      expect((there.name, there.grams), ('Made-up biscuits', 30));

      await app.tap('targets');
      await app.type('target-energy', '2000');
      await turn(app);
      await app.tapText('Save');
      expect(find.textContaining('limit 2,000 kcal'), findsWidgets);

      await app.tap('add-food');
      await app.type('find-food', 'biscuits made');
      await app.tap(find.text('Made-up biscuits'));
      await turn(app);
      await app.tap('delete-food');
      await turn(app);
      await app.tapText('Undo');
      expect(find.text('Made-up biscuits'), findsOneWidget);
    });

    testWidgets('a goal, its month and an answer while the tablet is turned, first held $held', (tester) async {
      final app = await startApp(tester, size: size);
      await openGoals(app);
      await app.tapText('Another amount');
      await turn(app);
      await app.type('goal-amount', '9000');
      await app.tapText('Save');
      expect(find.textContaining('Saved. Car '), findsOneWidget);
      await app.tap('add-goal');
      await app.type('name', 'Camera');
      await app.type('goal-target', '50000');
      await app.tap('goal-by');
      await turn(app);
      await app.tap('year-after');
      await app.tap(find.byKey(ValueKey('pick-month-${monthOf(dec29) + 18}')));
      expect(textOf('outcome'), isNotEmpty);
      await turn(app);
      await app.tapText('Save');
      expect((await goalBook(app)).goals.last.name, 'Camera');
      await openGoal(app, 'car');
      await app.tap('more-5000');
      await turn(app);
      await app.tap('more-take');
      expect((await goalBook(app)).goals.firstWhere((g) => g.id == 'car').monthly, 1750000);
      // The message lies over the end of the page for a while.
      await tester.pump(const Duration(seconds: 5));
      await app.settle();
      await app.tap('goal-delete');
      await turn(app);
      await app.tapText('Delete it');
      expect((await goalBook(app)).goals.where((g) => g.id == 'car'), isEmpty);
    });

    testWidgets('a time chosen for a reflection while the tablet is turned, first held $held', (tester) async {
      final app = await startApp(tester, size: size, samples: false);
      await app.tapText('Reflect');
      await app.tap('write');
      await turn(app);
      await app.tapText('15 minutes');
      expect(find.byKey(const ValueKey('words')), findsOneWidget);
    });

    testWidgets('two activities in the way are both asked about while the tablet is turned, first held $held', (tester) async {
      final app = await startApp(
        tester,
        size: size,
        samples: false,
        prepare: (db) async {
          await addActivity(db, 'Lunch', 720, 30);
          await addActivity(db, 'Tea', 750, 30);
          await addTasks(db, [task('A', 15)], start: 705);
          await addTaskAt(db, task('B', 30), 900);
        },
      );
      await openTime(app);
      final card = find.byWidgetPredicate(
        (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('plan-') && w.key != const ValueKey('plan-start'),
      );
      final from = tester.getCenter(card.last), to = tester.getTopLeft(find.text('Lunch')) + const Offset(20, 2);
      final hand = await tester.startGesture(from);
      await tester.pump(const Duration(seconds: 1));
      for (var i = 1; i <= 20; i++) {
        await hand.moveTo(Offset.lerp(from, to, i / 20)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await hand.up();
      await app.settle();
      expect(find.text('Move Lunch too?'), findsOneWidget);
      await turn(app);
      await app.tap(find.textContaining('Move it to'));
      expect(find.text('Move Tea too?'), findsOneWidget);
    });
  }
}

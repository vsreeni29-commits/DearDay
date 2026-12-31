import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

    for (final page in ['Activity', 'Time', 'Reflect']) {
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

import 'package:dear_day/app/state.dart' show wideFrom;
import 'package:dear_day/food/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'checks.dart';
import 'food_checks.dart' show poha;
import 'harness.dart';
import 'money_checks.dart' show through;

Future<void> goBack(App app) async {
  await app.tester.binding.handlePopRoute();
  await app.settle();
}

/// Opens the sheet of an activity or a task by its [name] on a day's page, wherever it is.
Future<void> openOnDay(App app, String name) async {
  final there = find.text(name, skipOffstage: false);
  if (there.evaluate().isEmpty) {
    await app.tester.scrollUntilVisible(there, 200, scrollable: find.byType(Scrollable).first);
  }
  await app.tester.ensureVisible(there.first);
  await app.settle();
  await app.tap(there.first);
}

/// Logs a food from the lunch of the made-up day.
Future<void> logPoha(App app) async {
  await openOnDay(app, 'Lunch');
  await app.tap('log-food');
  await app.type('find-food', 'my poha');
  await app.tap(find.byKey(const ValueKey('food-opoha')));
  await app.tapText('Add');
}

/// A message must not lie over what is pressed at the bottom: the tabs of a phone, and on a tablet the views, the days and Settings.
void expectBottomFree(WidgetTester tester) {
  final message = tester.getRect(find.descendant(of: find.byType(SnackBar), matching: find.byType(Material)).first);
  final bottom = find.byWidgetPredicate(
    (w) => w.key is ValueKey<String> && RegExp('^(tab|rail|view|strip)-').hasMatch((w.key! as ValueKey<String>).value),
  );
  final covered = [
    for (final e in bottom.evaluate())
      if (tester.getRect(find.byWidget(e.widget)).overlaps(message)) (e.widget.key! as ValueKey<String>).value,
  ];
  expect(bottom, findsWidgets);
  expect(covered, isEmpty, reason: 'the message lies over these');
}

/// Opens everything that leads from Activity into another part.
void linksLayoutTests(Map<String, Size> sizes) {
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$name, text x$scale: the sheets that lead to other parts, and what is said afterwards', (tester) async {
        final handle = tester.ensureSemantics();
        // Lunch is over and ticked. On a phone its part of the day is open then.
        final app = await startApp(
          tester,
          size: size,
          textScale: scale,
          now: tuesday(13, 50),
          prepare: (db) => FoodStore(db).saveFood(poha),
        );
        final sheet = find.byType(SingleChildScrollView);
        await openOnDay(app, 'Lunch');
        expect(find.byKey(const ValueKey('write-about')), findsOneWidget);
        expect(find.byKey(const ValueKey('log-food')), findsOneWidget);
        await through(app, sheet.last, pages: 4);
        await app.tap('done');
        await through(app, sheet.last, pages: 4);
        await goBack(app);
        await openOnDay(app, 'Write the project summary');
        expect(find.byKey(const ValueKey('write-about')), findsOneWidget);
        await app.tap('task-done');
        await through(app, sheet.last, pages: 4);
        await goBack(app);
        await logPoha(app);
        await goBack(app);
        expect(find.text('Lunch is ticked as done.'), findsOneWidget);
        expectBottomFree(tester);
        await check(tester);
        // On a tablet it may be turned while the message shows.
        if (size.width >= wideFrom) {
          tester.view.physicalSize = tester.view.physicalSize.flipped;
          await app.settle();
          expectBottomFree(tester);
          expect(tester.getSize(find.ancestor(of: find.text('Undo'), matching: find.byType(Material)).at(1)).width, greaterThan(480));
        }
        handle.dispose();
      }, variant: platformOf(name));
    }
  }
}

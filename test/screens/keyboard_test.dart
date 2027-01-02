import 'dart:math';

import 'package:dear_day/app/controls.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'food_checks.dart';
import 'goals_checks.dart';
import 'harness.dart';
import 'time_checks.dart';

/// Raises the keyboard over several frames, as Android does.
Future<void> raiseKeyboard(WidgetTester tester, double height) async {
  for (var i = 1; i <= 16; i++) {
    tester.view.viewInsets = FakeViewPadding(bottom: height * i / 16);
    await tester.pump(const Duration(milliseconds: 16));
  }
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  // Keyboards take up about this much of the screen.
  final sizes = {
    'phone': (phone, 336.0),
    'small phone': (smallPhone, 300.0),
    'tablet': (tablet, 420.0),
    'upright tablet': (uprightTablet, 400.0),
    '7:5 tablet': (squareTablet, 500.0),
    'zoomed 7:5 tablet': (squareTabletZoomed, 420.0),
    'upright zoomed 7:5 tablet': (squareTabletZoomed.flipped, 420.0),
  };
  for (final MapEntry(key: name, value: (size, keyboard)) in sizes.entries) {
    testWidgets('$name: a note stays above the keyboard, also while it grows', (tester) async {
      final app = await startApp(tester, size: size, samples: false);
      await app.tap('add');
      await app.type('name', 'Badminton');
      final note = find.byKey(const ValueKey('note'));
      await app.tap(note);
      await raiseKeyboard(tester, keyboard);

      void seen(String when) {
        final list = tester.getRect(find.descendant(of: find.byType(Panel), matching: find.byType(SingleChildScrollView)));
        final box = tester.getRect(note);
        final free = size.height - keyboard;
        expect(list.bottom, lessThanOrEqualTo(free), reason: '$when: the page ends above the keyboard');
        expect(box.bottom, lessThanOrEqualTo(list.bottom + .5), reason: '$when: the whole note is above the keyboard ($box in $list)');
        expect(box.top, greaterThanOrEqualTo(list.top - .5), reason: '$when: the whole note is below the title ($box in $list)');
      }

      seen('empty');
      for (final text in ['Bring', 'Bring shuttles and\nwater', 'Bring shuttles\nwater\na towel', 'One\ntwo\nthree\nfour\nfive']) {
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
        );
        await app.settle();
        seen('"${text.replaceAll('\n', ' / ')}"');
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('$name: with double-size text, the line being typed stays above the keyboard', (tester) async {
      final app = await startApp(tester, size: size, samples: false, textScale: 2);
      await app.tap('add');
      final note = find.byKey(const ValueKey('note'));
      await app.tap(note);
      await raiseKeyboard(tester, keyboard);
      for (final text in ['Bring', 'One\ntwo\nthree\nfour\nfive']) {
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
        );
        await app.settle();
        final list = tester.getRect(find.descendant(of: find.byType(Panel), matching: find.byType(SingleChildScrollView)));
        final editor = tester.state<EditableTextState>(find.descendant(of: note, matching: find.byType(EditableText))).renderEditable;
        final caret = MatrixUtils.transformRect(
          editor.getTransformTo(null),
          editor.getLocalRectForCaret(TextPosition(offset: text.length)),
        );
        expect(list.bottom, lessThanOrEqualTo(size.height - keyboard));
        expect(caret.bottom, lessThanOrEqualTo(list.bottom + .5), reason: '$caret in $list');
        expect(caret.top, greaterThanOrEqualTo(list.top - .5), reason: '$caret in $list');
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    for (final scale in [1.0, 2.0]) {
      testWidgets('$name: foods are found above the keyboard, text x$scale', (tester) async {
        final app = await foodPage(tester, size: size, textScale: scale);
        final free = size.height - keyboard;
        bool whole(Finder f) => f.evaluate().isNotEmpty && tester.getRect(f).bottom <= free + .5 && f.hitTestable().evaluate().isNotEmpty;
        await app.tap('add-food');
        await tester.showKeyboard(find.byKey(const ValueKey('find-food')));
        await raiseKeyboard(tester, keyboard);
        await app.type('find-food', 'banana raw');
        expect(whole(find.byKey(const ValueKey('find-food'))), isTrue, reason: 'the field');
        final first = tester.getRect(find.byKey(const ValueKey('food-u2709224')));
        final list = tester.getRect(find.descendant(of: find.byType(Panel), matching: find.byType(SingleChildScrollView)).last);
        // On the smallest phone with the largest text there is no room for all of it, but enough to read and press it.
        expect(
          min(first.bottom, list.bottom) - first.top,
          greaterThanOrEqualTo(scale == 1 ? first.height : 48),
          reason: 'the first result',
        );
        expect(list.bottom, lessThanOrEqualTo(free));
        await app.tap('food-u2709224');
        expect(tester.testTextInput.isVisible, isFalse, reason: 'the keyboard goes when a food is chosen');

        await tester.showKeyboard(find.byKey(const ValueKey('count')));
        await raiseKeyboard(tester, keyboard);
        expect(whole(find.byKey(const ValueKey('count'))), isTrue, reason: 'how much');
        await app.tapText('Add');
        expect(tester.testTextInput.isVisible, isFalse, reason: 'and does not come back over what was added');
      });
    }

    testWidgets('$name: the other fields stay above the keyboard too', (tester) async {
      final app = await startApp(tester, size: size, samples: false);
      Future<void> check(Finder field, String what) async {
        await app.tap(field);
        await raiseKeyboard(tester, keyboard);
        expect(tester.takeException(), isNull, reason: what);
        final box = tester.getRect(field);
        expect(box.bottom, lessThanOrEqualTo(size.height - keyboard), reason: '$what: $box');
        expect(box.top, greaterThanOrEqualTo(0), reason: '$what: $box');
        tester.view.resetViewInsets();
        await app.settle();
      }

      Finder inside(Type dialog) => find.descendant(of: find.byType(dialog), matching: find.byType(TextField));
      await app.tap('add');
      await check(find.byKey(const ValueKey('name')), 'activity name');
      await app.tapText('Starts');
      await app.tap(find.byTooltip('Switch to text input mode'));
      await check(inside(TimePickerDialog).last, 'minutes');
      await app.tapText('Cancel');
      await app.tapText('Day');
      await app.tap(find.byTooltip('Switch to input'));
      await check(inside(DatePickerDialog), 'date');
      await app.tapText('Cancel');
      await app.tap(find.byTooltip('Close').last);
      await app.tap(find.byTooltip('Routines').evaluate().isEmpty ? find.text('Routines').last : find.byTooltip('Routines').last);
      await app.tapText('New routine');
      await check(find.byKey(const ValueKey('routine-name')), 'routine name');
      await check(find.byKey(const ValueKey('days')), 'number of days');
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    for (final scale in [1.0, 2.0]) {
      testWidgets('$name: the times of a task stay above the keyboard, text x$scale', (tester) async {
        final app = await startApp(tester, size: size, samples: false, textScale: scale, prepare: (db) => addTasks(db, [task('One', 30)]));
        await openTime(app);
        Future<void> check(String key, {String? wrong}) async {
          final field = find.byKey(ValueKey(key));
          await bring(app, field);
          await app.tap(field);
          await raiseKeyboard(tester, keyboard);
          if (wrong != null) await app.type(key, wrong);
          expect(tester.takeException(), isNull, reason: key);
          final box = tester.getRect(field);
          expect(box.bottom, lessThanOrEqualTo(size.height - keyboard), reason: '$key: $box');
          expect(box.top, greaterThanOrEqualTo(0), reason: '$key: $box');
          tester.view.resetViewInsets();
          await app.settle();
        }

        await app.tap('add-task');
        for (final label in ['Optimistic', 'Most likely', 'Pessimistic']) {
          await check('length-$label');
          await check('length-$label', wrong: 'soon');
        }
        await app.tap(find.byTooltip('Close').last);
        await app.tap(find.text('One').first);
        await app.tap('task-done');
        await check('length-Really took');
      }, variant: TargetPlatformVariant.only(TargetPlatform.android));
    }
  }

  // It would lie over the result and the fields below, and nobody types right after choosing a day.
  group('The keyboard stays away after', () {
    Future<void> check(WidgetTester tester, App app, String field, String words, String button, Future<void> Function() choose) async {
      await app.type(field, words);
      expect(tester.testTextInput.isVisible, isTrue);
      await app.tap(button);
      await choose();
      await app.settle();
      expect(tester.testTextInput.isVisible, isFalse);
      expect(find.text(words), findsWidgets);
    }

    final android = TargetPlatformVariant.only(TargetPlatform.android);
    testWidgets('a day', (tester) async {
      final app = await startApp(tester, size: squareTablet, samples: false);
      await openGoals(app);
      await app.tapText('Loan');
      await check(tester, app, 'name', 'Laptop loan', 'loan-next', () => app.tapText('OK'));
      await check(tester, app, 'name', 'Home loan', 'loan-next', () => app.tapText('Cancel'));
    }, variant: android);
    testWidgets('a time', (tester) async {
      final app = await startApp(tester, size: squareTablet, samples: false);
      await app.tap('add');
      await check(tester, app, 'name', 'Badminton', 'start', () => app.tapText('OK'));
    }, variant: android);
    testWidgets('a month', (tester) async {
      final app = await startApp(tester, size: squareTablet, samples: false);
      await openGoals(app);
      await app.tapText('Saving goal');
      await check(tester, app, 'name', 'Car', 'goal-by', () => app.tapText('Cancel'));
    }, variant: android);
  });

  testWidgets('choosing a day with the keys of a computer keeps their place', (tester) async {
    final app = await startApp(tester, size: squareTablet, samples: false);
    await openGoals(app);
    await app.tapText('Loan');
    final button = find.byKey(const ValueKey('loan-next'));
    await tester.ensureVisible(button);
    final focus = Focus.of(tester.element(find.descendant(of: button, matching: find.text('Next EMI on'))))..requestFocus();
    await app.settle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await app.settle();
    await app.tapText('OK');
    expect(focus.hasPrimaryFocus, isTrue);
  });
}

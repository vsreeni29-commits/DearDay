import 'package:dear_day/app/state.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/reflect/rules/span.dart';
import 'package:dear_day/reflect/ui/reflection_card.dart';
import 'package:dear_day/reflect/ui/writing_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';
import 'reflect_checks.dart';

void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);
  Future<App> empty(WidgetTester t, {Size size = squareTablet, int hour = 14}) =>
      startApp(t, size: size, samples: false, now: tuesday(hour, 40));
  Future<void> done(App app) => app.tap('done');

  for (final (device, size) in [('tablet', squareTablet), ('upright tablet', squareTablet.flipped), ('phone', phone)]) {
    testWidgets('$device: writing about the last hour is kept and can be opened again', (tester) async {
      final app = await empty(tester, size: size);
      await writeNew(app);
      expect(find.text('Write here'), findsOneWidget);
      await app.type('words', 'The bus was late. I read three chapters.');
      expect(find.text('Write here'), findsNothing);
      await done(app);
      expect(find.byType(WritingPage), findsNothing);
      expect(find.text('1:40 to 2:40 pm'), findsOneWidget);
      final r = (await saved(app)).single;
      expect((r.text, r.span), ('The bus was late. I read three chapters.', const Span(820, 880)));
      await app.tap(find.textContaining('three chapters'));
      await app.type('words', 'The bus was late. I read four chapters.');
      await done(app);
      expect((await saved(app)).single.text, contains('four'));
    }, variant: android);
  }

  testWidgets('a page left without writing is not kept', (tester) async {
    final app = await empty(tester);
    await writeNew(app);
    await done(app);
    expect(await saved(app), isEmpty);
    expect(find.byType(ReflectionCard), findsNothing);
    await writeNew(app);
    await app.type('words', 'Something');
    await app.type('words', '  \n ');
    await done(app);
    expect(await saved(app), isEmpty, reason: 'nor is one that was emptied again');
  }, variant: android);

  testWidgets('what was written is saved within a second, without leaving the page', (tester) async {
    final app = await empty(tester);
    await writeNew(app);
    await tester.enterText(words, 'Half a sent');
    await tester.pump(const Duration(milliseconds: 700));
    expect((await saved(app)).single.text, 'Half a sent');
  }, variant: android);

  testWidgets('it is saved at once when the app goes to the background', (tester) async {
    final app = await empty(tester);
    await writeNew(app);
    await tester.enterText(words, 'The phone rang');
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump(const Duration(milliseconds: 1));
    expect((await saved(app)).single.text, 'The phone rang');
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await app.settle();
  }, variant: android);

  testWidgets('mood, reactions and emoji in the text can be set, changed and undone', (tester) async {
    final app = await empty(tester);
    await writeNew(app);
    await app.type('words', 'Good talk');
    await tester.pump(const Duration(seconds: 2));
    await app.tap('mood');
    await app.tap('mood-Proud');
    await app.tap('react');
    await app.pickEmoji('🎉', 'party');
    await app.tap('tools');
    await app.tap('tool-emoji');
    await app.pickEmoji('🎸', 'guitar');
    await tester.pump(const Duration(seconds: 1));
    var r = (await saved(app)).single;
    expect(r.mood, '😎');
    expect(r.reactions, ['🎉']);
    expect(r.text, 'Good talk🎸');
    await app.tap('tool-undo');
    await app.tap('tool-undo');
    await tester.pump(const Duration(seconds: 1));
    r = (await saved(app)).single;
    expect(r.text, 'Good talk');
    expect(r.reactions, isEmpty);
    await app.tap('tool-redo');
    await tester.pump(const Duration(seconds: 1));
    expect((await saved(app)).single.reactions, ['🎉']);
    await app.tap('mood');
    await app.tap(find.text('No mood'));
    await app.tap('reaction-0');
    await done(app);
    r = (await saved(app)).single;
    expect(r.mood, isNull);
    expect(r.reactions, isEmpty);
  }, variant: android);

  testWidgets('another time moves it to another part of the day', (tester) async {
    final app = await empty(tester);
    await writeNew(app);
    await app.type('words', 'Breakfast outside');
    await app.tap('time');
    await app.tap('span-Morning');
    expect(find.textContaining('5:00 am to 12:00 pm'), findsOneWidget);
    await done(app);
    expect((await saved(app)).single.span, const Span(300, 720));
    final card = tester.getRect(find.byType(ReflectionCard)), heading = tester.getRect(find.text('Morning'));
    expect(card.left, lessThan(heading.right));
    expect(card.top, greaterThan(heading.bottom));
  }, variant: android);

  testWidgets('deleting asks first, and Back keeps it', (tester) async {
    final app = await empty(tester);
    await writeNew(app);
    await app.type('words', 'Not for keeps');
    await app.tap('tools');
    await app.tap('tool-delete');
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.byType(WritingPage), findsOneWidget);
    await app.tap('tool-delete');
    await app.tapText('Delete it');
    expect(find.byType(WritingPage), findsNothing);
    expect(await saved(app), isEmpty);
    expect(find.byType(ReflectionCard), findsNothing);
  }, variant: android);

  testWidgets('a day to come offers no writing, a day that is over offers its parts', (tester) async {
    final app = await empty(tester);
    await openReflect(app);
    app.container.read(placeProvider.notifier).goTo(Day.ymd(2026, 12, 30));
    await app.settle();
    expect(find.byKey(const ValueKey('write')), findsNothing);
    app.container.read(placeProvider.notifier).goTo(Day.ymd(2026, 12, 27));
    await app.settle();
    await app.tap('write');
    expect(find.text('The last'), findsNothing);
    await app.tap('span-Night');
    await app.type('words', 'Slept early');
    await done(app);
    expect((await saved(app, Day.ymd(2026, 12, 27))).single.span, const Span(1260, 1740));
    expect(await saved(app), isEmpty);
  }, variant: android);

  testWidgets('turning the tablet while writing keeps every word and where the lines break', (tester) async {
    final app = await empty(tester);
    await writeNew(app);
    const text =
        'The meeting ran long, but the plan for the new year is clear now and everyone knows what to do first. I will start tomorrow.';
    await app.type('words', text);
    double height() => tester.getSize(words).height / tester.getSize(find.byKey(const ValueKey('ink'))).width;
    List<double> lines() => [
      for (final b
          in tester
              .state<EditableTextState>(find.byType(EditableText))
              .renderEditable
              .getEndpointsForSelection(const TextSelection(baseOffset: 0, extentOffset: 100)))
        b.point.dx,
    ];
    final before = lines(), paper = tester.getSize(find.byKey(const ValueKey('ink'))).width;
    tester.view.physicalSize = squareTablet.flipped;
    await app.settle();
    expect(tester.getSize(find.byKey(const ValueKey('ink'))).width, paper, reason: 'the paper is as wide as before in its own units');
    expect(lines(), before);
    expect(height(), greaterThan(0));
    await done(app);
    expect((await saved(app)).single.text, text);
  }, variant: android);

  testWidgets('the keyboard never covers the line that is written', (tester) async {
    for (final size in [squareTablet, squareTablet.flipped, phone]) {
      final app = await empty(tester, size: size);
      await writeNew(app);
      await app.settle();
      // A finger touches a line near the bottom of the screen.
      await tester.tapAt(Offset(size.width / 2, size.height * .8));
      tester.view.viewInsets = FakeViewPadding(bottom: size.height * .4);
      await app.settle();
      tester.testTextInput.updateEditingValue(
        tester.state<EditableTextState>(find.byType(EditableText)).textEditingValue.copyWith(composing: TextRange.empty),
      );
      await app.settle();
      final field = tester.state<EditableTextState>(find.byType(EditableText));
      final at = field.renderEditable.getLocalRectForCaret(field.textEditingValue.selection.extent);
      final caret = MatrixUtils.transformRect(field.renderEditable.getTransformTo(null), at);
      expect(field.widget.focusNode.hasFocus, isTrue);
      expect(caret.bottom, lessThan(size.height * .6 + 1), reason: '$size');
      expect(caret.top, greaterThan(24));
      tester.view.resetViewInsets();
      await done(app);
    }
  }, variant: android);

  testWidgets('a tap on a lower line writes there, and only the words are saved', (tester) async {
    final app = await empty(tester);
    await writeNew(app);
    final box = tester.getRect(words);
    await tester.tapAt(Offset(box.left + 40, box.top + box.height * .5));
    await app.settle();
    final field = tester.state<EditableTextState>(find.byType(EditableText)), line = field.textEditingValue.selection.extentOffset;
    expect(line, greaterThan(4));
    tester.testTextInput.updateEditingValue(field.textEditingValue.replaced(TextRange.collapsed(line), 'Middle'));
    await app.settle();
    await tester.pump(const Duration(seconds: 1));
    final text = (await saved(app)).single.text;
    expect(text, '${'\n' * line}Middle');
    await done(app);
    expect(find.text('Middle'), findsOneWidget, reason: 'the card starts with the first words');
  }, variant: android);

  testWidgets('Windows: typing starts at once, and Ctrl+Z and Ctrl+Y work', (tester) async {
    final app = await empty(tester, size: desktop);
    await writeNew(app);
    expect(tester.state<EditableTextState>(find.byType(EditableText)).widget.focusNode.hasFocus, isTrue);
    await tester.enterText(words, 'One');
    await tester.pump(const Duration(seconds: 2));
    await tester.enterText(words, 'One two');
    await tester.pump(const Duration(seconds: 2));
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump(const Duration(seconds: 1));
    }

    await press(LogicalKeyboardKey.keyZ);
    expect((await saved(app)).single.text, 'One');
    await press(LogicalKeyboardKey.keyY);
    expect((await saved(app)).single.text, 'One two');
    await app.settle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('words appear on the page even when saving fails, and it says so', (tester) async {
    final app = await empty(tester);
    await writeNew(app);
    await tester.runAsync(() => app.db.customStatement('ALTER TABLE reflections RENAME TO gone'));
    await tester.enterText(words, 'Do not lose this');
    await tester.pump(const Duration(milliseconds: 700));
    await app.settle();
    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect(find.textContaining('Do not lose this'), findsOneWidget);
    // Neither Done nor Back loses it without asking.
    await app.tap('done');
    expect(find.text('This page is not saved'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await app.settle();
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.text('This page is not saved'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.byType(WritingPage), findsOneWidget);
    await tester.runAsync(() => app.db.customStatement('ALTER TABLE gone RENAME TO reflections'));
    await tester.enterText(words, 'Do not lose this!');
    await tester.pump(const Duration(milliseconds: 700));
    expect((await saved(app)).single.text, 'Do not lose this!');
    await done(app);
    expect(find.byType(WritingPage), findsNothing);
  }, variant: android);

  testWidgets('pressing Done twice, or Done and Back, closes only the page', (tester) async {
    final app = await empty(tester);
    await writeNew(app);
    await tester.enterText(words, 'Once');
    await tester.pump();
    final button = tester.getCenter(find.byKey(const ValueKey('done')));
    await tester.tapAt(button);
    await tester.tapAt(button);
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.byType(WritingPage), findsNothing);
    expect(find.byKey(const ValueKey('write')), findsOneWidget);
    expect((await saved(app)).single.text, 'Once');
  }, variant: android);

  testWidgets('going back right after writing says so when saving fails', (tester) async {
    final app = await empty(tester);
    await writeNew(app);
    await tester.runAsync(() => app.db.customStatement('ALTER TABLE reflections RENAME TO gone'));
    await tester.enterText(words, 'Still here');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.text('This page is not saved'), findsOneWidget);
    expect(find.byType(WritingPage), findsOneWidget);
    await app.tap(find.text('Leave and lose the last changes'));
    expect(find.byType(WritingPage), findsNothing);
    await tester.runAsync(() => app.db.customStatement('ALTER TABLE gone RENAME TO reflections'));
  }, variant: android);
}

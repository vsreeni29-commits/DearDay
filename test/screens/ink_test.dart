import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:dear_day/app/home.dart';
import 'package:dear_day/app/pen.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/reflect/rules/ink.dart';
import 'package:dear_day/reflect/rules/paper.dart' show written;
import 'package:dear_day/reflect/rules/reflection.dart';
import 'package:dear_day/reflect/rules/span.dart';
import 'package:dear_day/reflect/ui/tools.dart';
import 'package:dear_day/reflect/ui/writing_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';
import 'pen_test.dart' show FakeAndroid;
import 'reflect_checks.dart';

/// The tests' own binding, with what the real app adds to its own.
class _Binding extends AutomatedTestWidgetsFlutterBinding with PenFirst {}

void main() {
  _Binding();
  final android = TargetPlatformVariant.only(TargetPlatform.android);
  final ink = find.byKey(const ValueKey('ink'));

  Future<App> open(WidgetTester tester, {Size size = squareTablet, String? tool}) async {
    final app = await startApp(tester, size: size, samples: false, now: tuesday(14, 40));
    await writeNew(app);
    if (tool != null) {
      await app.tap('tools');
      await app.tap('tool-$tool');
    }
    return app;
  }

  Future<Reflection?> onPaper(App app) async {
    await app.tester.pump(const Duration(milliseconds: 700));
    return (await saved(app)).firstOrNull;
  }

  double scrolled(WidgetTester t) =>
      t.state<ScrollableState>(find.ancestor(of: words, matching: find.byType(Scrollable)).last).position.pixels;

  /// Waits until a wrist would no longer be ignored.
  Future<void> penAway(WidgetTester t) => t.pump(const Duration(milliseconds: 600));

  for (final (device, size) in [('tablet', squareTablet), ('upright tablet', squareTablet.flipped), ('phone', phone)]) {
    testWidgets('$device: the ink stays under the pen, thicker with more pressure', (tester) async {
      final app = await open(tester, size: size, tool: 'ink');
      final paper = tester.getRect(ink), from = paper.topLeft + Offset(paper.width * .3, 60), by = Offset(paper.width * .3, 90);
      await drag(tester, from, by, pressure: .2);
      await drag(tester, from + const Offset(0, 60), by, pressure: .9);
      expect(find.byType(ToolTray), findsNothing, reason: 'the tools go out of the way');
      final r = (await onPaper(app))!, k = r.paper / paper.width;
      expect(r.strokes, hasLength(2));
      final first = r.strokes.first.spots.first, last = r.strokes.first.spots.last;
      expect(first.x, closeTo((from.dx - paper.left) * k, .3));
      expect(first.y, closeTo((from.dy - paper.top) * k, .3));
      expect(last.x - first.x, closeTo(by.dx * k, .5));
      expect(r.strokes[0].spots.first.p, closeTo(.2, .01));
      expect(r.strokes[1].spots.first.p, closeTo(.9, .01));
      expect(scrolled(tester), 0, reason: 'the pen never moves the page');
      await penAway(tester);
    }, variant: android);
  }

  testWidgets('the paper never moves under the pen while the page grows', (tester) async {
    for (final size in [squareTablet, squareTablet.flipped, squareTabletZoomed, phone]) {
      final app = await open(tester, size: size);
      final top = tester.getTopLeft(ink);
      await app.type('words', 'One line');
      expect(tester.getTopLeft(ink), top, reason: '$size, after typing');
      await app.tap('tools');
      await app.tap('tool-ink');
      expect(tester.getTopLeft(ink), top, reason: '$size, with the tools open');
      await drag(tester, Offset(size.width / 2, size.height * .7), const Offset(60, 0));
      expect(tester.getTopLeft(ink), top, reason: '$size, after drawing');
      await penAway(tester);
      await app.tap('done');
    }
  }, variant: android);

  testWidgets('after a stylus a finger moves the page and draws nothing, until it is asked to', (tester) async {
    final app = await open(tester, tool: 'ink');
    final middle = tester.getCenter(find.byKey(const ValueKey('page')));
    await drag(tester, middle, const Offset(100, 0));
    await drag(tester, middle + const Offset(0, 260), const Offset(0, 60));
    expect(scrolled(tester), 0);
    await penAway(tester);
    await drag(tester, middle, const Offset(0, -120), kind: PointerDeviceKind.touch);
    await app.settle();
    expect(scrolled(tester), greaterThan(60));
    expect((await onPaper(app))!.strokes, hasLength(2));
    await app.tap('tools');
    await app.tap('tool-finger');
    await drag(tester, middle, const Offset(80, 0), kind: PointerDeviceKind.touch);
    expect((await onPaper(app))!.strokes, hasLength(3));
    expect((await onPaper(app))!.strokes.last.spots.first.p, closeTo(.5, .01), reason: 'a finger has no pressure');
  }, variant: android);

  testWidgets('the stylus is remembered for the next page', (tester) async {
    final app = await open(tester, tool: 'ink');
    final middle = tester.getCenter(find.byKey(const ValueKey('page')));
    await drag(tester, middle, const Offset(100, 0));
    await penAway(tester);
    await app.tap('done');
    await writeNew(app);
    await app.tap('tools');
    await app.tap('tool-ink');
    await drag(tester, middle, const Offset(80, 0), kind: PointerDeviceKind.touch);
    await app.tap('done');
    expect(await saved(app), hasLength(1), reason: 'the finger drew nothing on the second page');
  }, variant: android);

  testWidgets('without a stylus one finger draws and two fingers move the page', (tester) async {
    final app = await open(tester, size: phone, tool: 'ink');
    await drag(tester, const Offset(150, 300), const Offset(100, 40), kind: PointerDeviceKind.touch);
    await drag(tester, const Offset(150, 700), const Offset(100, 0), kind: PointerDeviceKind.touch);
    expect((await onPaper(app))!.strokes, hasLength(2));
    final one = await tester.startGesture(const Offset(150, 500)), two = await tester.startGesture(const Offset(250, 500), pointer: 99);
    for (var i = 0; i < 6; i++) {
      await one.moveBy(const Offset(0, -20));
      await two.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await one.up();
    await two.up();
    expect(scrolled(tester), closeTo(120, 25));
    expect((await onPaper(app))!.strokes, hasLength(2));
  }, variant: android);

  testWidgets('a wrist beside the pen does nothing: before, while and just after it writes', (tester) async {
    final app = await open(tester, tool: 'ink');
    final middle = tester.getCenter(find.byKey(const ValueKey('page')));
    // The wrist lands first and slides, on a tablet that has not seen a stylus yet, so it draws.
    final wrist = await tester.startGesture(middle + const Offset(200, 200), pointer: 50);
    await wrist.moveBy(const Offset(30, 10));
    await tester.pump(const Duration(milliseconds: 100));
    await drag(tester, middle, const Offset(120, 0));
    await wrist.moveBy(const Offset(-60, 90));
    await drag(tester, middle + const Offset(0, 40), const Offset(120, 0));
    await wrist.up();
    // It touches again before the pen comes back, also on buttons.
    await tester.tapAt(tester.getCenter(find.byKey(const ValueKey('done'))));
    await drag(tester, middle + const Offset(0, 120), const Offset(0, -120), kind: PointerDeviceKind.touch);
    await tester.pump(const Duration(milliseconds: 100));
    expect(scrolled(tester), 0);
    final r = (await onPaper(app))!;
    expect(r.strokes, hasLength(2));
    expect([for (final s in r.strokes) s.spots.length > 5], [true, true]);
    await app.settle();
    expect(find.byKey(const ValueKey('page')), findsOneWidget, reason: 'the page is still open');
  }, variant: android);

  testWidgets('a wrist mark that was finished just before the pen came goes away', (tester) async {
    final app = await open(tester, tool: 'ink');
    final middle = tester.getCenter(find.byKey(const ValueKey('page')));
    await drag(tester, middle + const Offset(200, 200), const Offset(20, 10), kind: PointerDeviceKind.touch);
    await tester.pump(const Duration(milliseconds: 300));
    await drag(tester, middle, const Offset(120, 0));
    expect((await onPaper(app))!.strokes, hasLength(1));
    await penAway(tester);
  }, variant: android);

  testWidgets('a wrist does not move the page or the cursor while the text pen writes', (tester) async {
    FakeAndroid(tester);
    final app = await open(tester);
    final middle = tester.getCenter(find.byKey(const ValueKey('page')));
    await drag(tester, middle, const Offset(120, 0));
    final field = tester.state<EditableTextState>(find.byType(EditableText)), at = field.textEditingValue.selection;
    await drag(tester, middle + const Offset(200, 200), const Offset(0, -150), kind: PointerDeviceKind.touch);
    await tester.tapAt(middle + const Offset(200, 260), pointer: 77);
    await tester.pump(const Duration(milliseconds: 50));
    expect(scrolled(tester), 0);
    expect(field.textEditingValue.selection, at);
    await penAway(tester);
    await app.settle();
  }, variant: android);

  group('while the text pen writes', () {
    late EditableTextState field;
    late FakeAndroid pen;
    late double line;

    /// Where line [n] is on the screen, a little to the right of its start.
    Offset onLine(WidgetTester tester, double n, [double x = 60]) => tester.getTopLeft(words) + Offset(x, line * (n + .5));

    /// What the keyboard app does once it has read some handwriting.
    Future<void> reads(WidgetTester tester, String text) async {
      final now = field.textEditingValue, at = now.selection.extentOffset;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: now.text.replaceRange(at, at, text),
          selection: TextSelection.collapsed(offset: at + text.length),
        ),
      );
      await tester.pump();
    }

    /// Writes on line 3. From then on Android shows the pen to the keyboard app only, until the writing ends.
    Future<App> writing(WidgetTester tester, {Size size = squareTablet}) async {
      pen = FakeAndroid(tester);
      final app = await open(tester, size: size);
      field = tester.state<EditableTextState>(find.byType(EditableText));
      line = tester.getRect(words).height / field.widget.minLines!;
      await drag(tester, onLine(tester, 3), const Offset(50, 6));
      await tester.pump(const Duration(milliseconds: 20));
      expect(pen.starts, hasLength(1));
      await reads(tester, 'We ');
      tester.testTextInput.log.clear();
      return app;
    }

    Future<void> tapAt(WidgetTester tester, Offset at, {int ms = 60, PointerDeviceKind kind = PointerDeviceKind.touch}) async {
      Duration now() => Duration(microseconds: tester.binding.clock.now().microsecondsSinceEpoch);
      final hand = await tester.createGesture(kind: kind);
      await hand.down(at, timeStamp: now());
      await tester.pump(Duration(milliseconds: ms));
      await hand.up(timeStamp: now());
      await tester.pump(const Duration(milliseconds: 10));
    }

    for (final size in [squareTablet, squareTablet.flipped, squareTabletZoomed]) {
      testWidgets('$size: a hand that touches between the words changes nothing, and one line stays one line', (tester) async {
        final app = await writing(tester, size: size);
        for (final (wait, word) in [(100, 'walked '), (700, 'to '), (1500, 'the '), (4000, 'old '), (12000, 'mill')]) {
          await tester.pump(Duration(milliseconds: wait));
          final before = field.textEditingValue.selection;
          await tapAt(tester, onLine(tester, 5, 200));
          await tapAt(tester, onLine(tester, 7, 120), ms: 200);
          await tester.pump(const Duration(milliseconds: 500));
          await tapAt(tester, onLine(tester, 4, 300), ms: 900);
          expect(field.textEditingValue.selection, before, reason: '$wait ms after the pen');
          await reads(tester, word);
        }
        expect(pen.told, isNot(contains('TextInput.show')), reason: 'the keyboard would end the writing');
        expect((await onPaper(app))!.text, '\n\n\nWe walked to the old mill');
      }, variant: android);
    }

    testWidgets('a hand below the cursor does not drag it along', (tester) async {
      final app = await writing(tester);
      // A tap of the pen shows a handle under the cursor.
      await tester.pump(const Duration(seconds: 2));
      await tapAt(tester, onLine(tester, 3), kind: PointerDeviceKind.stylus);
      await tester.pump(const Duration(seconds: 1));
      final before = field.textEditingValue.selection;
      final caret = field.renderEditable.localToGlobal(field.renderEditable.getLocalRectForCaret(before.extent).bottomCenter);
      for (final by in [const Offset(40, 90), const Offset(-30, 60), const Offset(150, 0)]) {
        await drag(tester, caret + const Offset(0, 12), by, kind: PointerDeviceKind.touch);
        await tester.pump(const Duration(milliseconds: 600));
        expect(field.textEditingValue.selection, before, reason: '$by');
      }
      await app.settle();
    }, variant: android);

    testWidgets('the pen writes right below the cursor too, instead of dragging it', (tester) async {
      final app = await writing(tester);
      await tester.pump(const Duration(seconds: 2));
      await tapAt(tester, onLine(tester, 3), kind: PointerDeviceKind.stylus);
      await tester.pump(const Duration(seconds: 1));
      pen.starts.clear();
      final caret = field.renderEditable.getLocalRectForCaret(field.textEditingValue.selection.extent);
      await drag(tester, field.renderEditable.localToGlobal(caret.bottomCenter + const Offset(0, 14)), const Offset(50, 4));
      await tester.pump(const Duration(milliseconds: 20));
      expect(pen.starts, hasLength(1));
      await reads(tester, 'below');
      expect((await onPaper(app))!.text, '\n\n\nWe \nbelow');
      await penAway(tester);
    }, variant: android);

    testWidgets('two quick taps of a finger on one spot are meant, and move the cursor', (tester) async {
      await writing(tester);
      await tester.pump(const Duration(seconds: 2));
      await tapAt(tester, onLine(tester, 6));
      await tester.pump(const Duration(milliseconds: 120));
      await tapAt(tester, onLine(tester, 6) + const Offset(6, -4));
      expect(field.textEditingValue.selection, const TextSelection.collapsed(offset: 9));
      expect(pen.told, contains('TextInput.show'), reason: 'so it can be typed there');
      await tester.pump(const Duration(seconds: 1));
    }, variant: android);

    for (final (what, second, gap, ms) in [
      ('far from each other', const Offset(70, 0), 120, 60),
      ('on two lines', const Offset(0, 50), 120, 60),
      ('too slow', Offset.zero, 700, 60),
      ('resting', Offset.zero, 120, 600),
    ]) {
      testWidgets('two touches are not meant when they are $what', (tester) async {
        await writing(tester);
        await tester.pump(const Duration(seconds: 2));
        final before = field.textEditingValue.selection;
        await tapAt(tester, onLine(tester, 6), ms: ms);
        await tester.pump(Duration(milliseconds: gap));
        await tapAt(tester, onLine(tester, 6) + second, ms: ms);
        await tester.pump(const Duration(seconds: 1));
        expect(field.textEditingValue.selection, before);
      }, variant: android);
    }

    testWidgets('two taps beside a resting hand are not meant', (tester) async {
      await writing(tester);
      await tester.pump(const Duration(seconds: 2));
      final before = field.textEditingValue.selection;
      final hand = await tester.startGesture(onLine(tester, 8, 300), pointer: 500);
      await tapAt(tester, onLine(tester, 6));
      await tester.pump(const Duration(milliseconds: 120));
      await tapAt(tester, onLine(tester, 6));
      await hand.up();
      await tester.pump(const Duration(seconds: 1));
      expect(field.textEditingValue.selection, before);
    }, variant: android);

    testWidgets('one tap of the pen moves the cursor', (tester) async {
      await writing(tester);
      await tester.pump(const Duration(seconds: 2));
      await tapAt(tester, onLine(tester, 6), kind: PointerDeviceKind.stylus);
      expect(field.textEditingValue.selection.extentOffset, 9);
      await penAway(tester);
    }, variant: android);

    testWidgets('a finger moves the page only when nothing is being written, and presses buttons', (tester) async {
      final app = await writing(tester), now = field.textEditingValue;
      // More below, so there is something to move.
      tester.testTextInput.updateEditingValue(now.copyWith(text: '${written(now.text)} ${'\n' * 40}The end'));
      await app.settle();
      final low = onLine(tester, 9, 300);
      for (final wait in [100, 600, 1200]) {
        await reads(tester, 'more ');
        await tester.pump(Duration(milliseconds: wait));
        await drag(tester, low, const Offset(0, -120), kind: PointerDeviceKind.touch);
        await tester.pump(const Duration(milliseconds: 50));
        expect(scrolled(tester), 0, reason: '$wait ms after a word appeared');
      }
      await tester.pump(const Duration(seconds: 2));
      await drag(tester, low, const Offset(0, -120), kind: PointerDeviceKind.touch);
      await app.settle();
      expect(scrolled(tester), greaterThan(60));
      expect(field.textEditingValue.selection.extentOffset, 21, reason: 'the cursor stays at the last word');
      await app.tap('tools');
      expect(find.byType(ToolTray), findsOneWidget);
      await tapAt(tester, onLine(tester, 6));
      await app.settle();
      expect(find.byType(ToolTray), findsNothing, reason: 'a touch on the paper closes the tools');
    }, variant: android);
  });

  testWidgets('without a pen one tap of a finger moves the cursor, as in every field', (tester) async {
    FakeAndroid(tester);
    final app = await open(tester);
    final box = tester.getRect(words), line = box.height / tester.state<EditableTextState>(find.byType(EditableText)).widget.minLines!;
    await app.type('words', 'One line');
    await app.settle();
    await tester.tapAt(box.topLeft + Offset(60, line * 4.5));
    await app.settle();
    final field = tester.state<EditableTextState>(find.byType(EditableText));
    expect(field.textEditingValue.selection.extentOffset, 'One line'.length + 4);
  }, variant: android);

  testWidgets('fingers work as always on every other page of the app', (tester) async {
    final app = await open(tester);
    await drag(tester, tester.getCenter(words), const Offset(20, 0));
    await penAway(tester);
    await app.tap('done');
    expect(PenFirst.wanted, isFalse);
    await drag(tester, const Offset(700, 500), const Offset(20, 0));
    await tester.tapAt(tester.getCenter(find.byKey(const ValueKey('rail-Time'))));
    await app.settle();
    expect(find.byKey(const ValueKey('add-task')), findsWidgets, reason: 'right after the pen');
  }, variant: android);

  testWidgets('the pen comes first on a page that is opened while another one is closing', (tester) async {
    final app = await open(tester);
    await app.type('words', 'First');
    final closing = ModalRoute.of(tester.element(words))!;
    await tester.tap(find.byKey(const ValueKey('done')));
    for (var i = 0; i < 50 && closing.isCurrent; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 5));
    }
    expect(closing.isCurrent, isFalse);
    expect(find.byType(WritingPage), findsOneWidget, reason: 'it is still closing');
    final next = Reflection(id: 'next', day: Day.ymd(2026, 12, 29), span: const Span(600, 660));
    unawaited(openReflection(tester.element(find.byType(Home, skipOffstage: false)), next));
    await app.settle();
    expect(find.byType(WritingPage), findsOneWidget);
    expect(PenFirst.wanted, isTrue);
  }, variant: android);

  testWidgets('the text pen writes on the line it touches, and its handwriting is not kept as ink', (tester) async {
    final pen = FakeAndroid(tester);
    final app = await open(tester);
    final box = tester.getRect(words), line = box.height / tester.state<EditableTextState>(find.byType(EditableText)).widget.minLines!;
    await drag(tester, box.topLeft + Offset(60, line * 6.5), const Offset(90, 4));
    await tester.pump(const Duration(milliseconds: 20));
    expect(pen.starts, hasLength(1));
    final field = tester.state<EditableTextState>(find.byType(EditableText)), value = field.textEditingValue;
    expect(value.selection.extentOffset, 6);
    tester.testTextInput.updateEditingValue(value.replaced(const TextRange.collapsed(6), 'hello'));
    await app.settle();
    final r = (await onPaper(app))!;
    expect(r.text, '${'\n' * 6}hello');
    expect(r.strokes, isEmpty);
  }, variant: android);

  testWidgets('the eraser takes only what it touches, and undo brings all of it back', (tester) async {
    final app = await open(tester, tool: 'ink');
    final middle = tester.getCenter(find.byKey(const ValueKey('page')));
    await drag(tester, middle, const Offset(200, 0));
    await drag(tester, middle + const Offset(0, 150), const Offset(200, 0));
    final before = (await onPaper(app))!.strokes;
    await app.tap('tools');
    await app.tap('tool-eraser');
    await drag(tester, middle + const Offset(100, -40), const Offset(0, 80));
    final after = (await onPaper(app))!.strokes;
    expect(after, hasLength(3), reason: 'the first line has a gap now');
    expect([for (final s in after) s.id], contains(before[1].id));
    await penAway(tester);
    await app.tap('undo');
    final back = (await onPaper(app))!.strokes;
    expect([for (final s in back) s.id], [for (final s in before) s.id]);
    expect([for (final s in back) s.spots.length], [for (final s in before) s.spots.length]);
  }, variant: android);

  testWidgets('the other end of the pen erases without choosing the eraser', (tester) async {
    final app = await open(tester, tool: 'ink');
    final middle = tester.getCenter(find.byKey(const ValueKey('page')));
    await drag(tester, middle, const Offset(200, 0));
    await drag(tester, middle + const Offset(-20, 0), const Offset(240, 0), kind: PointerDeviceKind.invertedStylus, steps: 30);
    expect(await onPaper(app), isNull, reason: 'nothing is left, so nothing is kept');
    await penAway(tester);
  }, variant: android);

  testWidgets('a stroke that Android breaks off is kept for a pen and dropped for a finger', (tester) async {
    final app = await open(tester, size: phone, tool: 'ink');
    final finger = await tester.startGesture(const Offset(150, 300));
    await finger.moveBy(const Offset(60, 0));
    await finger.cancel();
    expect(await onPaper(app), isNull);
    final pen = await tester.startGesture(const Offset(150, 400), kind: PointerDeviceKind.stylus);
    await pen.moveBy(const Offset(60, 0));
    await pen.cancel();
    expect((await onPaper(app))!.strokes, hasLength(1));
    await penAway(tester);
  }, variant: android);

  testWidgets('colour and thickness are used and remembered', (tester) async {
    final app = await open(tester, tool: 'ink');
    await app.tap('ink-3');
    await app.tap('width-Thick');
    final middle = tester.getCenter(find.byKey(const ValueKey('page')));
    await drag(tester, middle, const Offset(120, 0));
    var s = (await onPaper(app))!.strokes.single;
    expect((s.colour, s.width), (3, 6.0));
    await penAway(tester);
    await app.tap('done');
    await app.tap(find.text('1:40 to 2:40 pm'));
    await app.tap('tools');
    await app.tap('tool-ink');
    await drag(tester, middle, const Offset(120, 0));
    s = (await onPaper(app))!.strokes.last;
    expect((s.colour, s.width), (3, 6.0));
    await penAway(tester);
  }, variant: android);

  testWidgets('turning the tablet keeps the drawing beside its words, and it can be continued', (tester) async {
    final app = await open(tester);
    await app.type('words', 'This is the hill behind our house');
    await app.tap('tools');
    await app.tap('tool-ink');
    double fromWords(Offset screen) => (screen.dy - tester.getRect(words).top) / tester.getRect(ink).width;
    final paper = tester.getRect(ink), at = paper.topLeft + Offset(paper.width * .5, paper.height * .3);
    await drag(tester, at, const Offset(120, 40));
    await penAway(tester);
    final share = (at - paper.topLeft).dx / paper.width, down = fromWords(at);
    tester.view.physicalSize = squareTablet.flipped;
    await app.settle();
    final r = (await onPaper(app))!, turned = tester.getRect(ink), first = r.strokes.single.spots.first;
    final now = turned.topLeft + Offset(first.x, first.y) * (turned.width / r.paper);
    expect((now - turned.topLeft).dx / turned.width, closeTo(share, .001));
    expect(fromWords(now), closeTo(down, .001));
    expect(edgesOf(r.strokes)!.right, lessThan(r.paper));
    await drag(tester, now, const Offset(-60, 0));
    expect((await onPaper(app))!.strokes, hasLength(2));
    await penAway(tester);
  }, variant: android);

  testWidgets('a page drawn on the tablet can be read on the phone', (tester) async {
    final app = await open(tester, tool: 'ink');
    await drag(tester, tester.getCenter(find.byKey(const ValueKey('page'))), const Offset(300, 40));
    await penAway(tester);
    await app.tap('done');
    final before = (await saved(app)).single;
    tester.view.physicalSize = phone;
    await app.settle();
    await app.tap(find.text('1:40 to 2:40 pm'));
    expect(tester.getRect(ink).width / before.paper, greaterThanOrEqualTo(.75), reason: 'the words stay large enough');
    await app.tap('done');
    expect((await saved(app)).single.strokes.single.spots, before.strokes.single.spots);
  }, variant: android);
}

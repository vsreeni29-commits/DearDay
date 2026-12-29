import 'dart:ui' show PointerDeviceKind;

import 'package:dear_day/app/controls.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

/// Stands in for Android's side of writing with a pen.
class FakeAndroid {
  FakeAndroid(this.tester, {this.available = true}) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.scribe, (call) async {
      if (call.method != 'Scribe.startStylusHandwriting') return available;
      // The keyboard app can only write into a field that Android already knows.
      starts.add([for (final c in tester.testTextInput.log) c.method]);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.scribe, null));
  }
  final WidgetTester tester;
  final bool available;

  /// What Android had been told each time writing started.
  final starts = <List<String>>[];
}

/// Moves a pen from the middle of [what] in small, quick steps.
Future<void> stroke(
  WidgetTester tester,
  Finder what,
  Offset by, {
  Duration rest = Duration.zero,
  PointerDeviceKind kind = PointerDeviceKind.stylus,
}) async {
  final pen = await tester.startGesture(tester.getCenter(what), kind: kind);
  await tester.pump(rest);
  for (var i = 0; i < 8; i++) {
    await pen.moveBy(by / 8);
    await tester.pump(const Duration(milliseconds: 8));
  }
  await pen.up();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);
  final note = find.byKey(const ValueKey('note')), name = find.byKey(const ValueKey('name'));
  double scrolled(WidgetTester t) =>
      t.state<ScrollableState>(find.descendant(of: find.byType(Panel), matching: find.byType(Scrollable)).first).position.pixels;

  Future<App> form(WidgetTester tester, Size size, Finder field) async {
    final app = await startApp(tester, size: size, samples: false);
    await app.tap('add');
    await tester.ensureVisible(field);
    await app.settle();
    return app;
  }

  for (final (device, size) in [('phone', phone), ('tablet', tablet)]) {
    for (final (direction, by) in [('down', const Offset(0, 48)), ('up', const Offset(0, -48)), ('across', const Offset(48, 0))]) {
      testWidgets('$device: a quick pen stroke $direction writes in a field that was not chosen yet', (tester) async {
        final pen = FakeAndroid(tester);
        await form(tester, size, note);
        final before = scrolled(tester);
        tester.testTextInput.log.clear();
        await stroke(tester, note, by);
        expect(pen.starts, hasLength(1));
        expect(pen.starts.single, containsAllInOrder(['TextInput.setClient', 'TextInput.setEditingState']));
        expect(scrolled(tester), closeTo(before, 25), reason: 'the page stays under the pen');
      }, variant: android);
    }
  }

  testWidgets('a pen that rests before it writes starts once, after the field is ready', (tester) async {
    final pen = FakeAndroid(tester);
    await form(tester, tablet, note);
    tester.testTextInput.log.clear();
    await stroke(tester, note, const Offset(40, 20), rest: const Duration(milliseconds: 250));
    expect(pen.starts, hasLength(1));
    expect(pen.starts.single, contains('TextInput.setClient'));
  }, variant: android);

  testWidgets('a pen can write again in the field it is already in', (tester) async {
    final pen = FakeAndroid(tester);
    await form(tester, tablet, name);
    await stroke(tester, name, const Offset(0, 40));
    await stroke(tester, name, const Offset(40, 0));
    expect(pen.starts, hasLength(2));
  }, variant: android);

  testWidgets('a pen tap chooses the field and does not write', (tester) async {
    final pen = FakeAndroid(tester);
    await form(tester, tablet, note);
    tester.testTextInput.log.clear();
    await tester.tap(note, kind: PointerDeviceKind.stylus);
    await tester.pump(const Duration(milliseconds: 400));
    expect(pen.starts, isEmpty);
    expect([for (final c in tester.testTextInput.log) c.method], containsAll(['TextInput.setClient', 'TextInput.show']));
  }, variant: android);

  testWidgets('a finger on a field, and a pen beside one, still move the page', (tester) async {
    final pen = FakeAndroid(tester);
    await form(tester, phone, note);
    var before = scrolled(tester);
    await stroke(tester, note, const Offset(0, 80), kind: PointerDeviceKind.touch);
    expect(scrolled(tester), lessThan(before - 40));
    before = scrolled(tester);
    await stroke(tester, find.text('Reminder'), const Offset(0, 80));
    expect(scrolled(tester), lessThan(before - 40));
    expect(pen.starts, isEmpty);
  }, variant: android);

  testWidgets('without handwriting on the device, a pen moves the page as before', (tester) async {
    final pen = FakeAndroid(tester, available: false);
    await form(tester, phone, note);
    final before = scrolled(tester);
    await stroke(tester, note, const Offset(0, 80));
    expect(scrolled(tester), lessThan(before - 40));
    expect(pen.starts, isEmpty);
  }, variant: android);

  testWidgets('every place to type takes the pen', (tester) async {
    final pen = FakeAndroid(tester);
    final app = await startApp(tester, size: tablet, samples: false);
    Future<void> writesIn(Finder field, String what, {Duration rest = Duration.zero}) async {
      await tester.ensureVisible(field);
      await app.settle();
      final before = pen.starts.length;
      await stroke(tester, field, const Offset(6, 30), rest: rest);
      expect(pen.starts.length, greaterThan(before), reason: what);
      expect(pen.starts[before], contains('TextInput.setClient'), reason: what);
    }

    await app.tap('add');
    await writesIn(name, 'activity name');
    await writesIn(note, 'note');
    await app.tap(find.bySemanticsLabel(RegExp('Emoji')).first);
    await writesIn(find.widgetWithText(TextField, 'Search emoji'), 'emoji search');
    await app.tap(find.byTooltip('Close').last);
    await app.tapText('Starts');
    await app.tap(find.byTooltip('Switch to text input mode'));
    tester.testTextInput.log.clear();
    await writesIn(
      find.descendant(of: find.byType(TimePickerDialog), matching: find.byType(TextField)).last,
      'minutes, resting first',
      rest: const Duration(milliseconds: 250),
    );
    await writesIn(find.descendant(of: find.byType(TimePickerDialog), matching: find.byType(TextField)).first, 'hours');
    await app.tapText('Cancel');
    await app.tapText('Day');
    await app.tap(find.byTooltip('Switch to input'));
    await writesIn(find.descendant(of: find.byType(DatePickerDialog), matching: find.byType(TextField)), 'date');
    await app.tapText('Cancel');
    await app.tap(find.byTooltip('Close').last);
    await app.tapText('Routines');
    await app.tapText('New routine');
    await writesIn(find.byKey(const ValueKey('routine-name')), 'routine name');
    await writesIn(find.byKey(const ValueKey('days')), 'number of days');
  }, variant: android);

  testWidgets('the app\'s own fields leave the pen to PenWriting', (tester) async {
    final app = await startApp(tester, size: tablet, samples: false);
    void check() {
      for (final f in tester.widgetList<TextField>(find.byType(TextField, skipOffstage: false))) {
        expect(f.stylusHandwritingEnabled, isFalse, reason: '${f.key}');
      }
    }

    await app.tap('add');
    check();
    await app.tap(find.byTooltip('Close').last);
    await app.tapText('Routines');
    await app.tapText('New routine');
    check();
  }, variant: android);
}

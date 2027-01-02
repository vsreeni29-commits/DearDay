import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui' show CheckedState, SemanticsAction, Tristate;

import 'package:flutter/rendering.dart' show OffsetLayer, RenderBox, RenderObject, RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

/// Every button is at least 48 by 48, counted after anything that scales it down, and its words do not touch its edges.
void expectBigTargets(WidgetTester tester) {
  final small = <String>[], cramped = <String>[];
  final buttons = find.byWidgetPredicate((w) => (w is InkResponse && w.onTap != null) || (w is ButtonStyleButton && w.enabled));
  for (final e in buttons.evaluate()) {
    if (e.widget is InkResponse && e.findAncestorWidgetOfExactType<IconButton>() != null) continue;
    var inButton = false;
    e.visitAncestorElements((a) => !(inButton = a.widget is ButtonStyleButton));
    if (e.widget is InkResponse && inButton) continue;
    final box = e.renderObject! as RenderBox;
    final size = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size).size;
    if (size.width < 47.99 || size.height < 47.99) small.add('${e.widget.runtimeType} ${e.widget.key ?? ''} is $size');
    if (e.widget is! ButtonStyleButton) continue;
    for (final words in find.descendant(of: find.byElementPredicate((o) => o == e), matching: find.byType(RichText)).evaluate()) {
      final said = (words.widget as RichText).text.toPlainText(), text = words.renderObject! as RenderBox;
      if (!said.contains(RegExp('[A-Za-z0-9]'))) continue;
      final at = MatrixUtils.transformRect(text.getTransformTo(box), Offset.zero & text.size);
      final room = math.min(at.top, box.size.height - at.bottom);
      if (room < 5) cramped.add('"$said" has ${room.toStringAsFixed(1)} above or below it');
    }
  }
  expect(small, isEmpty, reason: 'Buttons smaller than 48 by 48');
  expect(cramped, isEmpty, reason: 'Buttons whose words touch the edge');
}

/// No word is cut in two because its place is too narrow. A line may end after a hyphen.
void expectWholeWords(WidgetTester tester) {
  final cut = <String>{};
  for (final p in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
    final text = p.text.toPlainText();
    for (final word in RegExp(r'[^\s\uFFFC-]+-*').allMatches(text)) {
      final lines = {
        for (final box in p.getBoxesForSelection(TextSelection(baseOffset: word.start, extentOffset: word.end)))
          box.toRect().center.dy.round(),
      };
      if (lines.length > 1) cut.add('"${word[0]}" in "$text"');
    }
  }
  expect(cut, isEmpty, reason: 'Words cut in two');
}

double _light(Color c) {
  double f(double v) => v <= .04045 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
  return .2126 * f(c.r) + .7152 * f(c.g) + .0722 * f(c.b);
}

double contrast(Color a, Color b) {
  final x = _light(a), y = _light(b);
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

/// The part of [box] that can be seen, or null when it is scrolled away.
Rect? _seen(RenderBox box) {
  var rect = Offset.zero & box.size;
  RenderObject child = box;
  while (child.parent != null) {
    final parent = child.parent!;
    final clip = parent.describeApproximatePaintClip(child);
    rect = MatrixUtils.transformRect(child.getTransformTo(parent), rect);
    if (clip != null) rect = rect.intersect(clip);
    if (rect.width <= 2 || rect.height <= 2) return null;
    child = parent;
  }
  return rect;
}

/// Compares the colour of every visible text with every colour that is really behind it,
/// also where a title lies across the rings of the sun. Small text needs 4.5 to 1, large
/// or bold text and icons need 3 to 1.
Future<void> expectReadable(WidgetTester tester) async {
  const ratio = 2.0;
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final size = tester.view.physicalSize;
  late ui.Image image;
  final bytes = (await tester.runAsync(() async {
    image = await layer.toImage(Offset.zero & size, pixelRatio: ratio);
    return image.toByteData();
  }))!;
  final bad = <String>[];
  // A message lies over the page for a few seconds, and its shadow a little further.
  final note = find.descendant(of: find.byType(SnackBar), matching: find.byType(Material));
  final covered = note.evaluate().isEmpty ? null : tester.getRect(note.first).inflate(14);
  for (final e in find.byType(RichText).hitTestable().evaluate()) {
    final text = (e.widget as RichText).text, style = text.style, words = text.toPlainText();
    final icon = style?.fontFamily == 'MaterialIcons';
    if (style?.color == null || (!icon && !words.contains(RegExp('[A-Za-z0-9]')))) continue;
    // A text can have parts in other colours. Each has to be readable, and none of them is its background.
    final inks = <Color>{};
    void collect(InlineSpan span, TextStyle? outer) {
      if (span is! TextSpan) return;
      final own = outer?.merge(span.style) ?? span.style;
      if (own?.color != null && (span.text ?? '').trim().isNotEmpty) inks.add(own!.color!);
      for (final child in span.children ?? const <InlineSpan>[]) {
        collect(child, own);
      }
    }

    collect(text, null);
    // A greyed out button is allowed to be faint.
    final button = e.findAncestorWidgetOfExactType<FilledButton>();
    if (button != null && !button.enabled) continue;
    var off = false;
    e.visitAncestorElements((a) => !(off = a.widget is Semantics && (a.widget as Semantics).properties.enabled == false));
    if (off) continue;
    final rect = _seen(e.renderObject! as RenderBox);
    if (rect == null) continue;
    if (covered != null && covered.overlaps(rect) && e.findAncestorWidgetOfExactType<SnackBar>() == null) continue;
    // Something that lies over a part of it, such as open tools, is not its background.
    final inner = rect.deflate(1);
    bool onTop(Offset at) => tester.hitTestOnBinding(at).path.any((h) => h.target == e.renderObject);
    if (![inner.topLeft, inner.topRight, inner.bottomLeft, inner.bottomRight].every(onTop)) continue;
    final counts = <int, int>{};
    var all = 0;
    final right = math.min(image.width, (rect.right * ratio).floor()), bottom = math.min(image.height, (rect.bottom * ratio).floor());
    for (var y = math.max(0, (rect.top * ratio).ceil()); y < bottom; y++) {
      for (var x = math.max(0, (rect.left * ratio).ceil()); x < right; x++) {
        final at = (y * image.width + x) * 4, p = bytes.getUint32(at);
        // Only plain areas count. The soft edges of letters are never the same on all four sides.
        if (y > 0 && y < image.height - 1 && x > 0 && x < image.width - 1) {
          final below = image.width * 4;
          if ([at - 4, at + 4, at - below, at + below].any((o) => bytes.getUint32(o) != p)) continue;
        }
        counts[p] = (counts[p] ?? 0) + 1;
        all++;
      }
    }
    final weight = style!.fontVariations?.where((v) => v.axis == 'wght').firstOrNull?.value ?? (style.fontWeight?.value ?? 400).toDouble();
    final points = MediaQuery.textScalerOf(e).scale(style.fontSize ?? 14);
    final needed = icon || points >= 24 || (points >= 18.6 && weight >= 700) ? 3.0 : 4.5;
    for (final MapEntry(key: p, value: n) in counts.entries) {
      if (n < all * .02) continue;
      final behind = Color.fromARGB(255, p >> 24 & 255, p >> 16 & 255, p >> 8 & 255);
      final seen = [for (final ink in inks) Color.alphaBlend(ink, behind)];
      if (seen.any((ink) => (behind.r - ink.r).abs() + (behind.g - ink.g).abs() + (behind.b - ink.b).abs() < .06)) continue;
      final c = seen.map((ink) => contrast(ink, behind)).fold(21.0, math.min);
      if (c < needed) {
        bad.add(
          '"${icon ? 'icon ${words.runes.first.toRadixString(16)}' : words}" ${c.toStringAsFixed(2)} to 1, needs $needed, on $behind over ${(100 * n / all).round()}%',
        );
      }
    }
  }
  image.dispose();
  expect(bad, isEmpty, reason: 'Text that is hard to read');
}

/// What a screen reader would not say right about what is on screen now: everything that can be pressed says so, and every
/// field has a name.
List<String> silent(WidgetTester tester) {
  final found = <String>[];
  const backdrop = ['Dismiss', 'Scrim']; // Flutter's own words for the dimmed page behind a window or a sheet
  void look(SemanticsNode node) {
    final d = node.getSemanticsData(), f = d.flagsCollection;
    final can = d.hasAction(SemanticsAction.tap), off = f.isEnabled == Tristate.isFalse;
    final said = f.isButton || f.isTextField || f.isLink || f.isSlider || f.isChecked != CheckedState.none || f.isToggled != Tristate.none;
    if (can && !said && !backdrop.contains(d.label)) found.add('${d.label}: does not say that it can be pressed');
    if (f.isButton && !can && !off) found.add('${d.label}: says that it can be pressed and cannot');
    if (f.isTextField && d.label.isEmpty) found.add('a field without a name, ${d.value}');
    node.visitChildren((child) {
      look(child);
      return true;
    });
  }

  look(tester.getSemantics(find.byType(MaterialApp)));
  return found;
}

/// All of the above for what is on screen now. An overflow fails a test by itself.
Future<void> check(WidgetTester tester) async {
  expectBigTargets(tester);
  expectWholeWords(tester);
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectReadable(tester);
  expect(silent(tester), isEmpty, reason: 'a screen reader would not say this right');
}

/// Opens every main screen and form.
void layoutTests(Map<String, Size> sizes) {
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$name, text x$scale: day, week and month', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await startApp(tester, size: size, textScale: scale, now: tuesday(14, 40));
        for (final view in ['day', 'week', 'month']) {
          await app.tap('view-$view');
          await check(tester);
        }
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: forms and settings', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await startApp(tester, size: size, textScale: scale, now: tuesday(19, 10));
        final wide = size.width >= 600;
        await app.tap('add');
        await check(tester);
        await app.tap(find.byTooltip('Close'));
        await app.tapText('Call home');
        await check(tester);
        await tester.tapAt(const Offset(4, 30));
        await app.settle();
        await app.tap(wide ? 'routines' : find.byTooltip('Routines'));
        await check(tester);
        await tester.scrollUntilVisible(find.text('Office days'), 100, scrollable: find.byType(Scrollable).last);
        await app.tapText('Office days');
        await check(tester);
        await app.tap(find.byTooltip('Close').last);
        await app.tap(find.byTooltip('Close').last);
        await app.tap(wide ? 'rail-Settings' : find.byTooltip('Settings'));
        await check(tester);
        handle.dispose();
      }, variant: platformOf(name));
    }
  }
}

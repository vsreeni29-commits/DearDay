import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dear_day/reflect/ui/parchment.dart';
import 'package:dear_day/reflect/ui/reflection_card.dart';
import 'package:dear_day/reflect/ui/writing_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'checks.dart';
import 'harness.dart';
import 'reflect_checks.dart';

/// The parchment behind [inside], without anything on it, and where it is on the screen.
Future<(ByteData, int, Offset)> bare(WidgetTester tester, Finder inside) async {
  final paint = find
      .descendant(
        of: find.ancestor(of: inside, matching: find.byType(Parchment)).first,
        matching: find.byType(CustomPaint),
      )
      .first;
  final size = tester.getSize(paint), recorder = ui.PictureRecorder();
  tester.widget<CustomPaint>(paint).painter!.paint(Canvas(recorder), size);
  final bytes = await tester.runAsync(() async {
    final image = await recorder.endRecording().toImage(size.width.ceil(), size.height.ceil());
    return image.toByteData();
  });
  return (bytes!, size.width.ceil(), tester.getTopLeft(paint));
}

/// The darkest place of a letter's size in [where].
Color darkest((ByteData, int, Offset) paper, Rect where) {
  final (bytes, width, at) = paper;
  final r = where.shift(-at), height = bytes.lengthInBytes ~/ 4 ~/ width;
  const letter = 10;
  var dark = const Color(0xFFFFFFFF);
  for (var y = r.top.floor().clamp(0, height); y + letter <= r.bottom.ceil().clamp(0, height); y += letter ~/ 2) {
    for (var x = r.left.floor().clamp(0, width); x + letter <= r.right.ceil().clamp(0, width); x += letter ~/ 2) {
      var red = 0, green = 0, blue = 0;
      for (var j = 0; j < letter; j++) {
        for (var i = 0; i < letter; i++) {
          final p = bytes.getUint32(((y + j) * width + x + i) * 4);
          red += p >> 24 & 255;
          green += p >> 16 & 255;
          blue += p >> 8 & 255;
        }
      }
      const n = letter * letter;
      final c = Color.fromARGB(255, red ~/ n, green ~/ n, blue ~/ n);
      if (c.computeLuminance() < dark.computeLuminance()) dark = c;
    }
  }
  return dark;
}

void main() {
  test('every ink and all text can be read on the plain colour of the parchment', () {
    for (final c in [...inkColours, paperInk, paperSoft]) {
      expect(contrast(c, paperColour), greaterThanOrEqualTo(4.5), reason: '$c');
      expect(contrast(c, paperLight), greaterThanOrEqualTo(4.5), reason: '$c');
    }
    expect(inkNames, hasLength(inkColours.length));
  });

  for (final (name, size) in [
    ('tablet', squareTablet),
    ('upright tablet', squareTablet.flipped),
    ('phone', phone),
    ('small phone', smallPhone),
  ]) {
    testWidgets('$name: the words on the small parchments stand on readable places', (tester) async {
      final app = await startApp(tester, size: size, now: tuesday(19, 30));
      await openReflect(app, pictures: true);
      expect(find.byType(ReflectionCard), findsWidgets);
      for (final card in find.byType(ReflectionCard).evaluate().toList()) {
        final texts = find.descendant(of: find.byWidget(card.widget), matching: find.byType(RichText));
        final paper = await bare(tester, texts.first);
        for (final t in texts.evaluate()) {
          final said = (t.widget as RichText).text.toPlainText();
          if (!said.contains(RegExp('[a-z]'))) continue;
          final box = t.renderObject! as RenderBox, where = box.localToGlobal(Offset.zero) & box.size;
          expect(contrast(paperInk, darkest(paper, where)), greaterThanOrEqualTo(4.5), reason: said);
        }
      }
    }, variant: platformOf(name));

    for (final (about, open) in <(String, Future<void> Function(App))>[
      ('a new page', (a) async => writeNew(a)),
      (
        'a page drawn on the tablet',
        (a) async {
          await openReflect(a);
          await openCard(a, 'went better');
        },
      ),
    ]) {
      testWidgets('$name: $about can be read everywhere', (tester) async {
        final app = await startApp(tester, size: size, now: tuesday(19, 30));
        await openReflect(app, pictures: true);
        await open(app);
        final paper = await bare(tester, words), field = tester.getRect(words);
        final page = find.byType(WritingPage);
        expect(contrast(paperInk, darkest(paper, field)), greaterThanOrEqualTo(4.5), reason: 'the text');
        for (final (i, c) in inkColours.indexed) {
          expect(contrast(c, darkest(paper, field)), greaterThanOrEqualTo(3), reason: '${inkNames[i]} ink');
        }
        for (final t in find.descendant(of: page, matching: find.byType(Text)).evaluate()) {
          final said = (t.widget as Text).data ?? '';
          if (!said.contains(RegExp('[a-z]')) || said == 'Done' || said == 'Write here') continue;
          final box = t.renderObject! as RenderBox, at = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);
          expect(contrast(paperInk, darkest(paper, at)), greaterThanOrEqualTo(4.5), reason: said);
        }
      }, variant: platformOf(name));
    }
  }

  testWidgets('parchment of any size has no hole and no hard cut', (tester) async {
    await tester.pumpWidget(const SizedBox());
    final pictures = (await tester.runAsync(ParchmentPictures.load))!;
    for (final size in const [
      Size(120, 90),
      Size(240, 170),
      Size(270, 300),
      Size(360, 100),
      Size(390, 1900),
      Size(990, 1400),
      Size(1440, 900),
      Size(3000, 500),
    ]) {
      final recorder = ui.PictureRecorder();
      ParchmentPainter(pictures, size.shortestSide < 400 ? .42 : 1).paint(Canvas(recorder), size);
      final bytes = (await tester.runAsync(() async {
        final image = await recorder.endRecording().toImage(size.width.toInt(), size.height.toInt());
        return image.toByteData();
      }))!;
      final w = size.width.toInt(), h = size.height.toInt(), k = (size.shortestSide / 400).clamp(0, size.shortestSide < 400 ? .42 : 1);
      final far = (62 * k).ceil();
      for (var y = far; y < h - far; y++) {
        for (var x = far; x < w - far; x++) {
          final alpha = bytes.getUint32((y * w + x) * 4) & 255;
          if (alpha < 250) fail('$size has a hole at $x, $y: $alpha');
        }
      }
    }
  });
}

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:dear_day/food/eyes_device.dart';
import 'package:dear_day/food/rules/dishes.dart';
import 'package:dear_day/food/rules/picture.dart';
import 'package:dear_day/food/rules/scan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'pattern.dart';

Pixels file(String path) {
  final p = img.decodeImage(File(path).readAsBytesSync())!.convert(numChannels: 4);
  return Pixels(p.width, p.height, p.getBytes(order: img.ChannelOrder.rgba));
}

/// A picture of the lines of a barcode, 3 pixels for the thinnest, somewhere on a grey packet, turned by [degrees].
Pixels packet(String code, {double degrees = 0, int dark = 40, int light = 215, double noise = 0, int blur = 0}) {
  const left = ['0001101', '0011001', '0010011', '0111101', '0100011', '0110001', '0101111', '0111011', '0110111', '0001011'];
  const sides = ['LLLLLL', 'LLGLGG', 'LLGGLG', 'LLGGGL', 'LGLLGG', 'LGGLLG', 'LGGGLL', 'LGLGLG', 'LGLGGL', 'LGGLGL'];
  String turned(String s) => s.split('').map((c) => c == '0' ? '1' : '0').join();
  final digits = [for (final c in code.split('')) int.parse(c)], half = code.length == 13 ? 6 : 4, first = code.length == 13 ? 1 : 0;
  final bits = StringBuffer('101');
  for (var i = 0; i < half; i++) {
    final l = left[digits[first + i]];
    bits.write(code.length == 13 && sides[digits[0]][i] == 'G' ? turned(l).split('').reversed.join() : l);
  }
  bits.write('01010');
  for (var i = 0; i < half; i++) {
    bits.write(turned(left[digits[first + half + i]]));
  }
  bits.write('101');
  final lines = bits.toString(), chance = Random(1);
  final page = img.Image(width: 640, height: 480, numChannels: 4)..clear(img.ColorRgba8(light, light, light, 255));
  final x0 = (640 - lines.length * 3) ~/ 2;
  for (var i = 0; i < lines.length; i++) {
    if (lines[i] != '1') continue;
    img.fillRect(page, x1: x0 + i * 3, y1: 170, x2: x0 + i * 3 + 2, y2: 310, color: img.ColorRgba8(dark, dark, dark, 255));
  }
  var out = degrees == 0 ? page : img.copyRotate(page, angle: degrees, interpolation: img.Interpolation.linear);
  if (blur > 0) out = img.gaussianBlur(out, radius: blur);
  final bytes = out.getBytes(order: img.ChannelOrder.rgba);
  for (var i = 0; i < bytes.length; i++) {
    bytes[i] = (bytes[i] + (chance.nextDouble() - .5) * noise).round().clamp(0, 255);
  }
  return Pixels(out.width, out.height, bytes);
}

void main() {
  group('what the model gets to see', () {
    test('is the same as with the original tools', () {
      final x = modelInput(pattern());
      expect(x, hasLength(3 * modelSize * modelSize));
      double at(int c, int y, int xx) => x[(c * modelSize + y) * modelSize + xx];
      const wanted = {
        (0, 0, 0): -1.0, (1, 100, 200): -.4824, (2, 191, 24): -.6314, (0, 383, 383): 1.0, (2, 300, 49): 1.0, //
        (2, 16, 10): -1.0, (2, 31, 12): -.843, (2, 32, 24): -.631, (1, 7, 7): -.969, (0, 7, 201): .043, //
      };
      for (final MapEntry(key: (c, y, xx), :value) in wanted.entries) {
        expect(at(c, y, xx), closeTo(value, .012), reason: '$c $y $xx');
      }
    });

    test('a box is cut out first, also one that hangs over the edge', () {
      final all = pattern(), part = modelInput(all, box: const Box(.25, .25, .5, .5));
      expect(part[0], closeTo(160 / 639 * 2 - 1, .02));
      expect(modelInput(all, box: const Box(.9, .9, .5, .5)), hasLength(3 * modelSize * modelSize));
      expect(modelInput(all, box: const Box(.5, .5, 0, 0)), hasLength(3 * modelSize * modelSize));
    });
  });

  group('the model itself', () {
    late final DeviceEyes eyes;
    setUpAll(
      () => eyes = DeviceEyes(
        model: () async => File('assets/food/eyes.onnx').readAsBytesSync(),
        dishes: () async => File('assets/food/dishes.gz').readAsBytesSync(),
      ),
    );
    tearDownAll(() => eyes.rest());

    test('gives the same answer as with the original tools', () async {
      final v = await eyes.direction(pattern());
      expect(v, hasLength(512));
      expect(alike([for (var i = 0; i < 512; i += 16) v[i]], patternAnswer), greaterThan(.99));
    });

    test('knows a banana, and can be asked again after a rest', () async {
      final banana = file('test/fixtures/banana.png');
      expect((await eyes.look(banana)).first.name, 'Banana');
      await eyes.rest();
      final guesses = await eyes.look(banana, box: const Box(.1, .05, .8, .9));
      expect(guesses, hasLength(5));
      expect(guesses.first.name, 'Banana');
      expect(guesses.first.words, 'banana raw');
    });
  });

  group('the names', () {
    test('are all there, once each, with the words to search for', () {
      final d = Dishes.read(File('assets/food/dishes.gz').readAsBytesSync());
      expect(d.names, hasLength(325));
      expect({for (final n in d.names) n.name}, hasLength(325));
      expect(d.names.every((n) => n.words.isNotEmpty), isTrue);
    });
  });

  group('a barcode in a picture', () {
    test('is read, held level, upright or upside down', () {
      for (final turn in [0.0, 90.0, 180.0, 270.0, 4.0, 94.0]) {
        expect(readBarcode(packet('8901058000290', degrees: turn)), '8901058000290', reason: '$turn');
      }
      expect(readBarcode(packet('96385074')), '96385074');
      expect(readBarcode(packet('0036000291452')), '0036000291452');
    });

    test('also when it is pale, grainy or a little blurred', () {
      expect(readBarcode(packet('8901058000290', dark: 110, light: 180)), '8901058000290');
      expect(readBarcode(packet('8901058000290', noise: 60)), '8901058000290');
      expect(readBarcode(packet('8901058000290', blur: 1)), '8901058000290');
    });

    test('a picture without one gives nothing', () {
      expect(readBarcode(pattern()), isNull);
      expect(readBarcode(file('test/fixtures/banana.png')), isNull);
    });

    test('a frame of the camera is enough, with room at the end of its lines', () {
      final p = packet('8901058000290'), wide = Uint8List((p.width + 24) * p.height);
      for (var y = 0; y < p.height; y++) {
        for (var x = 0; x < p.width; x++) {
          wide[y * (p.width + 24) + x] = p.rgba[(y * p.width + x) * 4];
        }
      }
      expect(readBarcodeFrom(wide, width: p.width, height: p.height, stride: p.width + 24), '8901058000290');
    });
  });
}

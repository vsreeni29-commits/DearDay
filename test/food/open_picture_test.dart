import 'dart:math';
import 'dart:typed_data';

import 'package:dear_day/food/open_picture.dart';
import 'package:dear_day/food/rules/picture.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Left half red, right half blue.
img.Image halves(int width, int height) => img.Image(width: width, height: height)
  ..clear(img.ColorRgb8(20, 20, 220))
  ..data!.forEach((p) => p.x < width / 2 ? p.setRgb(220, 20, 20) : null);

void main() {
  testWidgets('a picture is opened as it was held, and never too large', (tester) async {
    await tester.runAsync(() async {
      final wide = (await openPicture(img.encodeJpg(halves(3000, 1000))))!;
      expect((wide.width, wide.height), (1600, 533));
      expect(wide.rgba[0], greaterThan(180));

      // The camera held upright: the file lies on its side and says so.
      final turned = halves(600, 400)..exif.imageIfd.orientation = 6;
      final upright = (await openPicture(img.encodeJpg(turned)))!;
      expect((upright.width, upright.height), (400, 600));
      final top = upright.rgba.sublist(0, 4), bottom = upright.rgba.sublist(upright.rgba.length - 4);
      expect(top[0], greaterThan(180), reason: 'the left of the file is the top of the picture');
      expect(bottom[2], greaterThan(180));

      expect(await openPicture(Uint8List.fromList([1, 2, 3])), isNull);
    });
  });

  testWidgets('the small copy is at most 800 points long, about 100 KB, and holds nothing but the picture', (tester) async {
    await tester.runAsync(() async {
      final chance = Random(3), busy = Uint8List(1600 * 1200 * 4);
      for (var i = 0; i < busy.length; i++) {
        busy[i] = (chance.nextInt(256) + i ~/ 7000) % 256;
      }
      final copy = await smallCopy(Pixels(1600, 1200, busy));
      expect(copy.length, lessThan(160000));
      final seen = img.decodeJpg(copy)!;
      expect((seen.width, seen.height), (800, 600));
      expect(seen.exif.isEmpty, isTrue);

      final small = await smallCopy((await openPicture(img.encodeJpg(halves(300, 200))))!);
      final again = img.decodeJpg(small)!;
      expect((again.width, again.height), (300, 200));
      expect(again.getPixel(10, 10).r, greaterThan(180));
    });
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'checks.dart';
import 'food_checks.dart';
import 'harness.dart';

void main() {
  foodLayoutTests({'small phone': smallPhone, 'phone': phone});

  for (final (hour, part) in [(8, 'morning'), (14, 'afternoon'), (19, 'evening'), (22, 'night')]) {
    testWidgets('Food is readable on the $part sky', (tester) async {
      for (final size in [smallPhone, phone, squareTablet, squareTablet.flipped]) {
        final app = await foodPage(tester, size: size, now: tuesday(hour, 50), samples: true);
        await expectReadable(tester);
        for (final key in ['nutrient-choline', 'targets', 'camera', 'add-food']) {
          await app.tap(key);
          await expectReadable(tester);
          await tester.binding.handlePopRoute();
          await app.settle();
        }
      }
    });
  }
}

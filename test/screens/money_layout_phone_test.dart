import 'package:flutter_test/flutter_test.dart';

import 'checks.dart';
import 'harness.dart';
import 'money_checks.dart';

void main() {
  moneyLayoutTests({'small phone': smallPhone, 'phone': phone});

  for (final (hour, part) in [(8, 'morning'), (14, 'afternoon'), (19, 'evening'), (22, 'night')]) {
    testWidgets('Money is readable on the $part sky', (tester) async {
      for (final size in [smallPhone, phone, squareTablet, squareTablet.flipped]) {
        final app = await startApp(tester, size: size, now: tuesday(hour, 30));
        await openMoney(app);
        await expectReadable(tester);
        await app.tap('speak');
        await app.type('sentence', '250 for lunch');
        await app.tapText('Check it');
        await expectReadable(tester);
        await tester.binding.handlePopRoute();
        await app.settle();
      }
    });
  }
}

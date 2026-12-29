import 'package:flutter_test/flutter_test.dart';

import 'checks.dart';
import 'harness.dart';

void main() {
  layoutTests({'small phone': smallPhone, 'phone': phone});

  for (final (hour, part) in [(8, 'morning'), (14, 'afternoon'), (19, 'evening'), (22, 'night')]) {
    testWidgets('text is readable on the $part sky', (tester) async {
      for (final size in [phone, tablet]) {
        final app = await startApp(tester, size: size, now: tuesday(hour, 5));
        for (final view in ['day', 'week', 'month']) {
          await app.tap('view-$view');
          await expectReadable(tester);
        }
      }
    });
  }
}

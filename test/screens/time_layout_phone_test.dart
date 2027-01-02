import 'package:flutter_test/flutter_test.dart';

import 'checks.dart';
import 'harness.dart';
import 'time_checks.dart';

void main() {
  timeLayoutTests({'small phone': smallPhone, 'phone': phone});

  for (final (hour, part) in [(8, 'morning'), (14, 'afternoon'), (19, 'evening'), (22, 'night')]) {
    testWidgets('Time is readable on the $part sky', (tester) async {
      for (final size in [phone, squareTablet]) {
        final app = await startApp(tester, size: size, now: tuesday(hour, 5));
        await openTime(app);
        for (final view in ['tasks', 'plan']) {
          await show(app, view);
          await expectReadable(tester);
        }
      }
    });
  }
}

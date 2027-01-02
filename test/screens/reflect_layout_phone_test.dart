import 'package:flutter_test/flutter_test.dart';

import 'checks.dart';
import 'harness.dart';
import 'reflect_checks.dart';

void main() {
  reflectLayoutTests({'small phone': smallPhone, 'phone': phone});

  for (final (hour, part) in [(8, 'morning'), (14, 'afternoon'), (19, 'evening'), (22, 'night')]) {
    testWidgets('Reflect is readable on the $part sky', (tester) async {
      for (final size in [smallPhone, phone, squareTablet]) {
        final app = await startApp(tester, size: size, now: tuesday(hour, 30));
        await openReflect(app);
        await expectReadable(tester);
        await app.tap('write');
        await expectReadable(tester);
        await app.tap('span-1 hour');
        await expectReadable(tester);
        await app.tap('done');
      }
    });
  }
}

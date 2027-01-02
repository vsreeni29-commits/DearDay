import 'package:flutter_test/flutter_test.dart';

import 'checks.dart';
import 'goals_checks.dart';
import 'harness.dart';

void main() {
  goalsLayoutTests({'small phone': smallPhone, 'phone': phone});

  for (final (hour, part) in [(8, 'morning'), (14, 'afternoon'), (19, 'evening'), (22, 'night')]) {
    testWidgets('Goals is readable on the $part sky', (tester) async {
      for (final size in [smallPhone, phone, squareTablet, squareTablet.flipped]) {
        final app = await startApp(tester, size: size, now: tuesday(hour, 30));
        await openGoals(app);
        await expectReadable(tester);
        await openGoal(app, 'car');
        await app.tap('more-2000');
        await expectReadable(tester);
        await tester.binding.handlePopRoute();
        await app.settle();
      }
    });
  }
}

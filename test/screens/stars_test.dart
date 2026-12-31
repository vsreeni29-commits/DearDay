import 'package:dear_day/theme/scene.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'goals_checks.dart';
import 'harness.dart';
import 'time_checks.dart';

/// At night the stars shine beside the weekday and the date, never through them.
void main() {
  const sizes = {
    'phone': phone,
    'small phone': smallPhone,
    'square tablet': squareTablet,
    'upright square tablet': Size(990, 1400),
    'zoomed square tablet': squareTabletZoomed,
    'upright zoomed square tablet': Size(792, 1120),
    'tablet': tablet,
    'upright tablet': uprightTablet,
    'desktop': desktop,
  };
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$name, text ×$scale', (tester) async {
        // Wednesday is the longest name.
        final app = await startApp(tester, size: size, textScale: scale, now: tuesday(21, 20).add(const Duration(days: 1)));
        for (final page in ['Activity', 'Time', 'Goals']) {
          if (page == 'Time') await openTime(app);
          if (page == 'Goals') await openGoals(app);
          final words = [
            for (final text in [
              if (page != 'Goals') ...[find.text('Wednesday'), find.textContaining('30 December, 9:20')],
              if (page == 'Goals') ...[find.textContaining('Everything is reached by'), if (size.width < 600) find.text('Goals').first],
            ])
              for (final e in text.evaluate()) tester.getRect(find.byElementPredicate((x) => x == e)),
          ];
          expect(words, isNotEmpty);
          for (final e in find.byType(SkyScene).evaluate()) {
            final sky = tester.getRect(find.byElementPredicate((x) => x == e));
            for (final (at, r) in (e.widget as SkyScene).stars(sky.size)) {
              final star = Rect.fromCircle(center: at + sky.topLeft, radius: r + 6);
              for (final w in words) {
                expect(star.overlaps(w), isFalse, reason: '$page: a star at $star on words at $w');
              }
            }
          }
        }
      });
    }
  }
}

import '../../test/screens/harness.dart';
import '../../test/screens/reflect_checks.dart';
import 'shot.dart';

void main() {
  Future<void> tab(App a) => openReflect(a, pictures: true);
  Future<void> page(App a) async {
    await tab(a);
    await openCard(a, 'went better');
  }

  shot('reflect-tablet', squareTablet, tuesday(19, 30), steps: tab);
  shot('reflect-tablet-upright', squareTablet.flipped, tuesday(19, 30), steps: tab);
  shot('reflect-page', squareTablet, tuesday(19, 30), steps: page);
  shot('reflect-page-upright', squareTablet.flipped, tuesday(19, 30), steps: page);
  shot(
    'reflect-tools',
    squareTablet,
    tuesday(19, 30),
    steps: (a) async {
      await page(a);
      await a.tap('tools');
      await a.tap('tool-ink');
    },
  );
  shot(
    'reflect-time',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await tab(a);
      await a.tap('write');
    },
  );
  shot(
    'reflect-mood',
    squareTablet,
    tuesday(19, 30),
    steps: (a) async {
      await page(a);
      await a.tap('mood');
    },
  );
  shot(
    'reflect-new',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await tab(a);
      await a.tap('write');
      await a.tap('span-1 hour');
    },
  );
  shot('reflect-phone', phone, tuesday(19, 30), steps: tab);
  shot('reflect-phone-page', phone, tuesday(19, 30), steps: page);
  shot(
    'reflect-phone-new',
    phone,
    tuesday(8, 10),
    steps: (a) async {
      await tab(a);
      await a.tap('write');
      await a.tap('span-1 hour');
      await a.type('words', 'Woke up before the alarm. The kitchen smelled of cardamom, and nobody else was up yet.');
      await a.tap('tools');
    },
  );
  shot('reflect-windows', desktop, tuesday(19, 30), steps: tab);
}

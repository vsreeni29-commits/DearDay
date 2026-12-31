import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/speech.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/screens/harness.dart';
import '../../test/screens/money_checks.dart';
import 'shot.dart';

void main() {
  Future<void> say(App a, String words) async {
    await openMoney(a);
    await a.tap('speak');
    await a.type('sentence', words);
    await a.tapText('Check it');
  }

  shot('money-tablet', squareTablet, tuesday(19, 30), steps: openMoney);
  shot('money-tablet-upright', squareTablet.flipped, tuesday(19, 30), steps: openMoney);
  shot('money-tablet-morning', squareTablet, tuesday(9, 30), steps: openMoney);
  shot('money-tablet-night', squareTablet, tuesday(22, 10), steps: openMoney);
  // More goes out than came in, most of it by credit card.
  for (final (name, size) in [('money-overspent', squareTablet), ('money-overspent-upright', squareTablet.flipped)]) {
    shot(
      name,
      size,
      tuesday(19, 30),
      steps: (a) async {
        await say(a, '62,000 for shoes by credit card');
        await a.tapText('Save');
      },
    );
  }
  shot(
    'money-check',
    squareTablet,
    tuesday(14, 40),
    steps: (a) => say(a, 'Spent 1,250 for shoes yesterday at half past six in the evening by credit card'),
  );
  shot('money-check-upright', squareTablet.flipped, tuesday(14, 40), steps: (a) => say(a, '250 for lunch'));
  shot(
    'money-speak',
    squareTablet,
    tuesday(14, 40),
    speech: true,
    steps: (a) async {
      await openMoney(a);
      await a.tap('speak');
      a.speech.hear(const Loudness(.7));
      a.speech.hear(const Words('two hundred and fifty for lunch'));
      await a.settle();
    },
  );
  shot(
    'money-repeat',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await openMoney(a);
      await a.tapText('Salary');
    },
  );
  shot(
    'money-filter',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await openMoney(a);
      await a.tap('money-filter');
    },
  );
  shot(
    'money-search',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await openMoney(a);
      await a.type('money-search', 'shopping');
    },
  );
  shot(
    'money-lower',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await openMoney(a);
      final entries = find.descendant(of: find.byKey(const ValueKey('money-numbers')), matching: find.byType(Scrollable)).first;
      a.tester.state<ScrollableState>(entries).position.jumpTo(420);
      await a.settle();
    },
  );
  shot(
    'money-earlier',
    squareTablet.flipped,
    tuesday(14, 40),
    steps: (a) async {
      await openMoney(a);
      await a.tap('month-${Day.ymd(2026, 8, 1).number}');
    },
  );
  shot('money-zoomed', squareTabletZoomed, tuesday(19, 30), steps: openMoney);
  shot('money-zoomed-upright', squareTabletZoomed.flipped, tuesday(19, 30), steps: openMoney);
  shot(
    'money-only-in',
    squareTabletZoomed,
    tuesday(19, 30),
    steps: (a) async {
      await openMoney(a);
      await a.tap('show-in');
    },
  );
  shot(
    'money-in-form',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await openMoney(a);
      await a.tap('add-money-in');
      await a.type('amount', '4500');
      await a.type('what-for', 'Freelance logo');
    },
  );
  shot(
    'money-balances',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await openMoney(a);
      await a.tap('change-balances');
    },
  );
  shot('money-phone', phone, tuesday(14, 40), steps: openMoney);
  shot('money-windows', desktop, tuesday(14, 40), steps: openMoney);
}

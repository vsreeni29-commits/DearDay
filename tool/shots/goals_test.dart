import 'package:dear_day/money/rules/repeats.dart' show monthOf;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/screens/goals_checks.dart';
import '../../test/screens/harness.dart';
import '../../test/screens/money_checks.dart' show dec29;
import 'shot.dart';

void main() {
  shot('goals-tablet', squareTablet, tuesday(19, 30), steps: openGoals);
  shot('goals-tablet-upright', squareTablet.flipped, tuesday(19, 30), steps: openGoals);
  shot('goals-tablet-morning', squareTablet, tuesday(9, 30), steps: openGoals);
  shot('goals-tablet-afternoon', squareTablet, tuesday(14, 40), steps: openGoals);
  shot('goals-tablet-night', squareTablet, tuesday(22, 10), steps: openGoals);
  shot('goals-phone', phone, tuesday(14, 40), steps: openGoals);
  for (final (name, size) in [('goals-one', squareTablet), ('goals-one-upright', squareTablet.flipped)]) {
    shot(
      name,
      size,
      tuesday(14, 40),
      steps: (a) async {
        await openGoals(a);
        await a.tap('open-car');
      },
    );
  }
  shot(
    'goals-what-if',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await openGoals(a);
      await a.tap('open-car');
      await a.tap('more-2000');
    },
  );
  Future<void> newGoal(App a, {int later = 24}) async {
    await openGoals(a);
    await reach(a, find.byKey(const ValueKey('add-goal')));
    await a.type('name', 'New bike');
    await a.type('goal-target', '1.5 lakh');
    await a.tap('goal-by');
    if (later > 12) await a.tap('year-after');
    await a.tap(find.byKey(ValueKey('pick-month-${monthOf(dec29) + later}')));
    FocusManager.instance.primaryFocus?.unfocus();
    await a.settle();
  }

  Future<void> newLoan(App a) async {
    await openGoals(a);
    await reach(a, find.byKey(const ValueKey('add-loan')));
    await a.tap('emi-new');
    await a.type('name', 'Home loan');
    await a.type('loan-owed', '4 lakh');
    await a.type('rate', '9.5');
    await a.type('loan-emi', '9000');
    await a.tap('loan-next');
    await a.tap(find.byTooltip('Next month'));
    await a.tap(find.text('5').hitTestable());
    await a.tapText('OK');
    await a.tapText('By a month I choose');
    await a.tap('goal-by');
    await a.tap('year-after');
    await a.tap(find.byKey(ValueKey('pick-month-${monthOf(dec29) + 24}')));
    await a.type('pot-rate', '6.5');
    await a.tap('way-year');
  }

  for (final (name, size) in [('', squareTablet), ('-upright', squareTablet.flipped)]) {
    shot('goals-new$name', size, tuesday(14, 40), steps: newGoal);
    shot('goals-new-loan$name', size, tuesday(14, 40), steps: newLoan);
    shot(
      'goals-new-loan-top$name',
      size,
      tuesday(14, 40),
      steps: (a) async {
        await newLoan(a);
        await Scrollable.ensureVisible(a.tester.element(find.byKey(const ValueKey('emi-new'))), alignment: .3);
        await a.settle();
      },
    );
  }
  shot('goals-new-early', squareTablet, tuesday(14, 40), steps: (a) => newGoal(a, later: 6));
  shot(
    'goals-loan',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await openGoals(a);
      await a.tap('open-laptop');
    },
  );
}

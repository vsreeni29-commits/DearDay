import '../../test/screens/goals_checks.dart';
import '../../test/screens/harness.dart';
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
  shot(
    'goals-new',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await openGoals(a);
      await a.tap('add-goal');
      await a.type('goal-target', '1.5 lakh');
      await a.type('goal-monthly', '4000');
    },
  );
  shot(
    'goals-loan',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await openGoals(a);
      await a.tap('open-laptop');
    },
  );
  shot(
    'goals-new-loan',
    squareTablet,
    tuesday(14, 40),
    steps: (a) async {
      await openGoals(a);
      await a.tap('add-loan');
      await a.type('loan-owed', '3 lakh');
      await a.type('rate', '9.5');
      await a.type('loan-emi', '15000');
    },
  );
}

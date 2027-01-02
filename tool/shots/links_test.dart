import '../../test/screens/food_checks.dart' show poha;
import '../../test/screens/harness.dart';
import '../../test/screens/links_checks.dart';

import 'package:dear_day/food/store.dart';

import 'shot.dart';

/// How the parts work together: the tasks of Time in Activity, writing about them, and food from a meal.
void main() {
  for (final (end, size) in [('', squareTablet), ('-upright', squareTablet.flipped), ('-phone', phone)]) {
    shot('links-day$end', size, tuesday(9, 40));
    shot('links-week$end', size, tuesday(14, 40), steps: (a) => a.tap('view-week'));
    shot('links-month$end', size, tuesday(14, 40), steps: (a) => a.tap('view-month'));
    shot('links-meal$end', size, tuesday(13, 50), steps: (a) => openOnDay(a, 'Lunch'));
    shot('links-meal-done$end', size, tuesday(14, 40), steps: (a) => openOnDay(a, 'Lunch'));
    shot('links-task$end', size, tuesday(13, 50), steps: (a) => openOnDay(a, 'Write the project summary'));
    shot(
      'links-ticked$end',
      size,
      tuesday(13, 20),
      steps: (a) async {
        await a.tester.runAsync(() => FoodStore(a.db).saveFood(poha));
        await logPoha(a);
        await goBack(a);
      },
    );
  }
  shot('links-day-afternoon', squareTablet, tuesday(14, 40));
  shot('links-day-evening', squareTablet, tuesday(19, 10));
  shot('links-day-night', squareTablet, tuesday(22, 10));
}

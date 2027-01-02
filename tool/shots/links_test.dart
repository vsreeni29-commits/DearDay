import '../../test/screens/harness.dart';
import 'shot.dart';

/// How the parts work together: the tasks of Time in Activity.
void main() {
  for (final (end, size) in [('', squareTablet), ('-upright', squareTablet.flipped), ('-phone', phone)]) {
    shot('links-day$end', size, tuesday(9, 40));
    shot('links-week$end', size, tuesday(14, 40), steps: (a) => a.tap('view-week'));
    shot('links-month$end', size, tuesday(14, 40), steps: (a) => a.tap('view-month'));
  }
  shot('links-day-afternoon', squareTablet, tuesday(14, 40));
  shot('links-day-evening', squareTablet, tuesday(19, 10));
  shot('links-day-night', squareTablet, tuesday(22, 10));
}

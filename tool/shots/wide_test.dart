import '../../test/screens/harness.dart';
import 'shot.dart';

void main() {
  shot('tablet-day', tablet, tuesday(19, 10));
  shot('tablet-week', tablet, tuesday(19, 10), steps: (a) => a.tap('view-week'));
  shot('tablet-month', tablet, tuesday(8, 10), steps: (a) => a.tap('view-month'));
  shot('tablet-upright', uprightTablet, tuesday(14, 40));
  shot('tablet-add', tablet, tuesday(14, 40), steps: (a) => a.tap('add'));
  shot('windows-day', desktop, tuesday(14, 40));
  shot('windows-week', desktop, tuesday(21, 20), steps: (a) => a.tap('view-week'));
}

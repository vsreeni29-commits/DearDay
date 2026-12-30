import '../../test/screens/harness.dart';
import 'shot.dart';

void main() {
  Future<void> time(App a) => a.tap('rail-Time');
  shot('time-tablet', squareTablet, tuesday(14, 40), steps: time);
  shot('time-tablet-upright', squareTablet.flipped, tuesday(14, 40), steps: time);
  shot('time-tablet-morning', squareTabletZoomed, tuesday(8, 10), steps: time);
  shot('time-tablet-upright-night', squareTabletZoomed.flipped, tuesday(21, 20), steps: time);
  shot(
    'time-tablet-add',
    squareTablet,
    tuesday(8, 10),
    steps: (a) async {
      await time(a);
      await a.tap('add-task');
      await a.type('name', 'Paint the balcony');
      await a.type('length-Optimistic', '20');
      await a.type('length-Most likely', '30');
      await a.type('length-Pessimistic', '70');
    },
  );
  shot(
    'time-tablet-task',
    squareTablet.flipped,
    tuesday(14, 40),
    steps: (a) async {
      await time(a);
      await a.tapText('Book the train tickets');
    },
  );
  shot('time-phone', phone, tuesday(14, 40), steps: (a) => a.tap('tab-Time'));
  shot(
    'time-phone-plan',
    phone,
    tuesday(19, 10),
    steps: (a) async {
      await a.tap('tab-Time');
      await a.tap('view-plan');
    },
  );
}

import 'food_checks.dart';
import 'harness.dart';

/// Apart from the other sizes of this tablet, so that both can be tested at the same time.
void main() => foodLayoutTests({'zoomed 7:5 tablet': squareTabletZoomed, 'upright zoomed 7:5 tablet': squareTabletZoomed.flipped});

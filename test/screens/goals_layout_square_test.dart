import 'goals_checks.dart';
import 'harness.dart';

void main() => goalsLayoutTests({
  '7:5 tablet': squareTablet,
  'upright 7:5 tablet': squareTablet.flipped,
  'zoomed 7:5 tablet': squareTabletZoomed,
  'upright zoomed 7:5 tablet': squareTabletZoomed.flipped,
});

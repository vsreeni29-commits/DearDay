import 'harness.dart';
import 'time_checks.dart';

void main() => timeLayoutTests({
  '7:5 tablet': squareTablet,
  'upright 7:5 tablet': squareTablet.flipped,
  'zoomed 7:5 tablet': squareTabletZoomed,
  'upright zoomed 7:5 tablet': squareTabletZoomed.flipped,
});

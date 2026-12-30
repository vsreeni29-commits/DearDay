import 'harness.dart';
import 'reflect_checks.dart';

void main() => reflectLayoutTests({
  '7:5 tablet': squareTablet,
  'upright 7:5 tablet': squareTablet.flipped,
  'zoomed 7:5 tablet': squareTabletZoomed,
  'upright zoomed 7:5 tablet': squareTabletZoomed.flipped,
});

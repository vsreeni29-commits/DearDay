import 'harness.dart';
import 'links_checks.dart';

void main() => linksLayoutTests({
  '7:5 tablet': squareTablet,
  'upright 7:5 tablet': squareTablet.flipped,
  'zoomed 7:5 tablet': squareTabletZoomed,
  'upright zoomed 7:5 tablet': squareTabletZoomed.flipped,
  'tablet': tablet,
  'upright tablet': uprightTablet,
  'phone': phone,
  'small phone': smallPhone,
});

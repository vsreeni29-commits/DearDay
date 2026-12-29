import 'dart:ui';

import 'checks.dart';
import 'harness.dart';

void main() => layoutTests({'tablet': tablet, 'upright tablet': uprightTablet, 'desktop': desktop, 'small window': const Size(900, 600)});

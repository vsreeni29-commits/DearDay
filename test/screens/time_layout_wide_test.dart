import 'dart:ui';

import 'harness.dart';
import 'time_checks.dart';

void main() =>
    timeLayoutTests({'tablet': tablet, 'upright tablet': uprightTablet, 'desktop': desktop, 'small window': const Size(900, 600)});

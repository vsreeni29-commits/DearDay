import 'package:flutter_test/flutter_test.dart';

import '../../test/screens/harness.dart';
import 'shot.dart';

void main() {
  shot('phone-morning', phone, tuesday(8, 10));
  shot('phone-afternoon', phone, tuesday(14, 40));
  shot('phone-evening', phone, tuesday(19, 10));
  shot('phone-night', phone, tuesday(21, 20));
  shot('phone-week', phone, tuesday(14, 40), steps: (a) => a.tap('view-week'));
  shot('phone-month', phone, tuesday(19, 10), steps: (a) => a.tap('view-month'));
  shot('phone-activity', phone, tuesday(14, 40), steps: (a) => a.tapText('Project review'));
  shot(
    'phone-add',
    phone,
    tuesday(8, 10),
    steps: (a) async {
      await a.tap('add');
      await a.type('name', 'Badminton');
    },
  );
  shot('phone-routines', phone, tuesday(19, 10), steps: (a) => a.tap(find.byTooltip('Routines')));
  shot(
    'phone-routine',
    phone,
    tuesday(8, 10),
    steps: (a) async {
      await a.tap(find.byTooltip('Routines'));
      await a.tapText('Office days');
    },
  );
  shot('phone-settings', phone, tuesday(21, 20), steps: (a) => a.tap(find.byTooltip('Settings')));
  shot('phone-large-text', phone, tuesday(14, 40), text: 2);
}

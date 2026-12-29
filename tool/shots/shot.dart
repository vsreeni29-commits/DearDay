import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

import '../../test/screens/harness.dart';

/// Draws screens to files: flutter test --dart-define=SHOTS=folder tool/shots
const folder = String.fromEnvironment('SHOTS', defaultValue: 'build/shots');

void shot(String name, Size size, DateTime now, {double text = 1, Future<void> Function(App app)? steps}) {
  testWidgets(name, (tester) async {
    final app = await startApp(tester, size: size, now: now, textScale: text, pixelRatio: 2);
    await steps?.call(app);
    await savePicture(tester, '$folder/$name.png');
  });
}

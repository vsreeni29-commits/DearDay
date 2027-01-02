import 'package:flutter/painting.dart' show debugDisableShadows;
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

import '../../test/screens/harness.dart';

/// Draws screens to files: flutter test --dart-define=SHOTS=folder tool/shots
const folder = String.fromEnvironment('SHOTS', defaultValue: 'build/shots');

void shot(
  String name,
  Size size,
  DateTime now, {
  double text = 1,
  bool speech = false,
  bool samples = true,
  Future<void> Function(App app)? steps,
}) {
  testWidgets(name, (tester) async {
    final app = await startApp(tester, size: size, now: now, textScale: text, speech: speech, samples: samples, pixelRatio: 2);
    await steps?.call(app);
    // Tests draw shadows as hard edges. On a picture they look as they do on a device.
    debugDisableShadows = false;
    for (final o in tester.allRenderObjects) {
      o.markNeedsPaint();
    }
    await tester.pump();
    await savePicture(tester, '$folder/$name.png');
    debugDisableShadows = true;
  });
}

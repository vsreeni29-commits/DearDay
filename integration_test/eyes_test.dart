import 'package:dear_day/food/eyes_device.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/food/pattern.dart';

/// Runs on a real device: the photo model that is built into the app opens and gives the right answer.
///
///     flutter test integration_test/eyes_test.dart -d windows
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the photo model runs on this device', (tester) async {
    Future<Uint8List> asset(String name) async => Uint8List.sublistView(await rootBundle.load('assets/food/$name'));
    final eyes = DeviceEyes(model: () => asset('eyes.onnx'), dishes: () => asset('dishes.gz'));
    final clock = Stopwatch()..start();
    final answer = await eyes.direction(pattern());
    debugPrint('The first look took ${clock.elapsedMilliseconds} ms');
    expect(alike([for (var i = 0; i < 512; i += 16) answer[i]], patternAnswer), greaterThan(.99));
    clock.reset();
    expect(await eyes.look(pattern()), hasLength(5));
    debugPrint('The second look took ${clock.elapsedMilliseconds} ms');
    await eyes.rest();
  });
}

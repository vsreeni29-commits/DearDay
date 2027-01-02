import 'dart:async';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:dear_day/food/pictures.dart';
import 'package:dear_day/food/pictures_device.dart';
import 'package:flutter_test/flutter_test.dart';

/// Android's camera as its library treats it: closing one camera lets go of whichever is on, not only of its own.
class OneCamera extends CameraPlatform {
  int _last = 0;
  int? on;
  final _ready = StreamController<CameraInitializedEvent>.broadcast();
  Completer<void>? question;

  Future<void> _takesTime() => Future.delayed(const Duration(milliseconds: 20));

  @override
  Future<List<CameraDescription>> availableCameras() async => const [
    CameraDescription(name: 'back', lensDirection: CameraLensDirection.back, sensorOrientation: 90),
  ];
  @override
  Future<int> createCameraWithSettings(CameraDescription description, MediaSettings? settings) async {
    await question?.future;
    await _takesTime();
    return ++_last;
  }

  @override
  Future<void> initializeCamera(int cameraId, {ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown}) async {
    await _takesTime();
    on = cameraId;
    _ready.add(CameraInitializedEvent(cameraId, 1280, 720, ExposureMode.auto, true, FocusMode.auto, true));
  }

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) => _ready.stream.where((e) => e.cameraId == cameraId);
  @override
  Stream<CameraErrorEvent> onCameraError(int cameraId) => StreamController<CameraErrorEvent>().stream;
  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() => const Stream.empty();
  @override
  Future<void> dispose(int cameraId) async {
    await _takesTime();
    on = null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pictures = DevicePictures();
  late OneCamera android;
  setUp(() => CameraPlatform.instance = android = OneCamera());

  test('a page that is opened again before the old one has let go keeps its camera', () async {
    final old = await pictures.open();
    final opening = pictures.open();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await old.close();
    final live = await opening;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(android.on, 2);
    await live.close();
    expect(android.on, isNull);
  });

  test('a page that was closed while Android still asked does not take the camera from the next one', () async {
    final question = android.question = Completer();
    final first = pictures.open().then((live) => live.close()); // its page is gone by then
    final second = pictures.open();
    question.complete();
    await first;
    final live = await second;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(android.on, isNotNull);
    await live.close();
    expect(android.on, isNull);
  });

  test('a camera that could not be opened does not hold up the next try', () async {
    final question = android.question = Completer();
    Timer(const Duration(milliseconds: 20), () => question.completeError(CameraException('CameraAccessDenied', 'no')));
    await expectLater(pictures.open(), throwsA(CameraTrouble.notAllowed));
    android.question = null;
    final live = await pictures.open();
    expect(android.on, isNotNull);
    await live.close();
  });
}

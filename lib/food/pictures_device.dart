import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:camera/camera.dart' as device;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';

import 'pictures.dart';
import 'rules/scan.dart';

/// The camera of a phone or tablet. Windows only has files to choose from.
class DevicePictures implements Pictures {
  const DevicePictures();

  @override
  bool get camera => Platform.isAndroid;

  /// There is one camera at a time, because closing any of them lets go of whichever is on.
  static _DeviceCamera? _on;
  static Future<void> _before = Future.value();

  @override
  Future<LiveCamera> open() async {
    final before = _before, done = Completer<void>();
    _before = done.future;
    await before;
    try {
      await _on?.close();
      return _on = await _open();
    } finally {
      done.complete();
    }
  }

  Future<_DeviceCamera> _open() async {
    try {
      final all = await device.availableCameras();
      final back = all.where((c) => c.lensDirection == device.CameraLensDirection.back).firstOrNull ?? all.firstOrNull;
      if (back == null) throw CameraTrouble.other;
      // 1280 by 720 is more than the photo recognition and the small copy need, and enough for a barcode.
      final eye = device.CameraController(
        back,
        device.ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: device.ImageFormatGroup.yuv420,
      );
      try {
        await eye.initialize();
      } catch (_) {
        await eye.dispose();
        rethrow;
      }
      return _DeviceCamera(eye);
    } on device.CameraException catch (e) {
      throw e.code.startsWith('CameraAccess') ? CameraTrouble.notAllowed : CameraTrouble.other;
    }
  }

  @override
  Future<Uint8List?> choose() => _pick(FileType.image);
  @override
  Future<Uint8List?> chooseFile() => _pick(FileType.any);

  static Future<Uint8List?> _pick(FileType type) async => (await FilePicker.pickFile(type: type))?.readAsBytes();
}

class _DeviceCamera implements LiveCamera {
  _DeviceCamera(this._eye) {
    _codes = StreamController(onListen: _watch);
  }
  final device.CameraController _eye;
  late final StreamController<String> _codes;
  bool _busy = false;
  Future<void>? _closing;
  final _sinceLast = Stopwatch()..start();

  @override
  Widget get view => device.CameraPreview(_eye);
  @override
  Stream<String> get codes => _codes.stream;

  Future<void> _watch() async {
    try {
      await _eye.startImageStream(_look);
    } on device.CameraException catch (e) {
      // Some cameras cannot do both at once. Pictures still work.
      debugPrint('No live barcodes: $e');
    }
  }

  /// Three times a second is enough, and the camera never waits for it.
  Future<void> _look(device.CameraImage frame) async {
    if (_busy || _closing != null || _sinceLast.elapsedMilliseconds < 300) return;
    _busy = true;
    _sinceLast.reset();
    try {
      final light = TransferableTypedData.fromList([frame.planes.first.bytes]);
      final width = frame.width, height = frame.height, stride = frame.planes.first.bytesPerRow;
      final code = await _read(light, width, height, stride);
      if (code != null && !_codes.isClosed) _codes.add(code);
    } catch (e) {
      debugPrint('A frame could not be read: $e');
    } finally {
      _busy = false;
    }
  }

  static Future<String?> _read(TransferableTypedData light, int width, int height, int stride) =>
      Isolate.run(() => readBarcodeFrom(light.materialize().asUint8List(), width: width, height: height, stride: stride));

  Future<void> _stop() async {
    if (_eye.value.isStreamingImages) await _eye.stopImageStream();
  }

  @override
  Future<Uint8List> shoot() async {
    await _stop();
    final shot = File((await _eye.takePicture()).path);
    try {
      return await shot.readAsBytes();
    } finally {
      await shot.delete();
    }
  }

  @override
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    try {
      await _stop();
    } catch (_) {
      // It may be gone already.
    }
    await _eye.dispose();
    if (_codes.hasListener) await _codes.close();
  }
}

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'eyes.dart';
import 'pictures.dart';
import 'rules/dishes.dart';
import 'rules/picture.dart';

/// Stands in for the camera where there is none: a painted breakfast to try the page with.
class SamplePictures implements Pictures {
  const SamplePictures();
  @override
  bool get camera => true;
  @override
  Future<LiveCamera> open() async => const _SampleCamera();
  @override
  Future<Uint8List?> choose() => paintBreakfast();
  @override
  Future<Uint8List?> chooseFile() async => null;
}

class _SampleCamera implements LiveCamera {
  const _SampleCamera();
  @override
  Widget get view => const AspectRatio(
    aspectRatio: 4 / 3,
    child: CustomPaint(painter: _Breakfast()),
  );
  @override
  Stream<String> get codes => const Stream.empty();
  @override
  Future<Uint8List> shoot() => paintBreakfast();
  @override
  Future<void> close() async {}
}

/// Knows what is where in the painted breakfast. It recognises nothing else.
class SampleEyes implements Eyes {
  const SampleEyes();
  @override
  bool get open => true;

  @override
  Future<List<Dish>> look(Pixels picture, {Box box = Box.whole}) async {
    final x = box.left + box.width / 2, y = box.top + box.height / 2;
    final names = box.width > .8
        ? const ['Idli', 'Sambar', 'Coconut chutney', 'Medu vada', 'Thali']
        : x < .55
        ? const ['Idli', 'Medu vada', 'Steamed rice', 'Appam', 'Puttu']
        : y < .5
        ? const ['Sambar', 'Rasam', 'Dal tadka', 'Tomato soup', 'Kadhi']
        : const ['Coconut chutney', 'Curd', 'Raita', 'Buttermilk', 'Kheer'];
    return [for (final n in names) (name: n, words: n.toLowerCase())];
  }

  @override
  Future<void> rest() async {}
}

/// The painted breakfast as a picture file.
Future<Uint8List> paintBreakfast() async {
  const size = ui.Size(800, 600);
  final recorder = ui.PictureRecorder();
  const _Breakfast().paint(Canvas(recorder), size);
  final image = await recorder.endRecording().toImage(800, 600);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

/// Three idlis, a bowl of sambar and one of chutney on a steel plate.
class _Breakfast extends CustomPainter {
  const _Breakfast();

  @override
  void paint(Canvas canvas, ui.Size size) {
    canvas.scale(size.width / 800, size.height / 600);
    Paint of(int colour) => Paint()..color = Color(colour);
    void circle(double x, double y, double r, int colour) => canvas.drawCircle(Offset(x, y), r, of(colour));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 800, 600), of(0xFF9A5B34));
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(Rect.fromLTWH(0, i * 104.0, 800, 3), of(0xFF7E4526));
    }
    circle(410, 312, 276, 0x55000000);
    circle(400, 300, 276, 0xFFC4CDD8);
    circle(400, 300, 256, 0xFFE9EEF4);
    for (final (x, y) in [(255.0, 235.0), (335.0, 350.0), (225.0, 375.0)]) {
      circle(x + 5, y + 8, 68, 0x33000000);
      circle(x, y, 68, 0xFFF3EEE2);
      circle(x - 8, y - 10, 52, 0xFFFDFBF5);
    }
    for (final (x, y, r, food, bits) in [(530.0, 205.0, 88.0, 0xFFD8731F, 0xFFF2B33D), (525.0, 405.0, 74.0, 0xFFF1F4E6, 0xFF4F7B37)]) {
      circle(x + 5, y + 8, r, 0x33000000);
      circle(x, y, r, 0xFFAEB9C6);
      circle(x, y, r - 9, food);
      for (final (dx, dy) in const [(-30.0, -20.0), (18.0, -34.0), (34.0, 14.0), (-12.0, 26.0), (-44.0, 18.0), (6.0, 2.0)]) {
        circle(x + dx, y + dy, 7, bits);
      }
    }
  }

  @override
  bool shouldRepaint(_Breakfast old) => false;
}

import 'dart:math';
import 'dart:typed_data';

import 'package:dear_day/food/rules/picture.dart';

/// The same made-up picture that the original tools were given: two slopes and a chessboard.
Pixels pattern() {
  const w = 640, h = 480;
  final bytes = Uint8List(w * h * 4);
  for (var y = 0, i = 0; y < h; y++) {
    for (var x = 0; x < w; x++, i += 4) {
      bytes[i] = x * 255 ~/ (w - 1);
      bytes[i + 1] = y * 255 ~/ (h - 1);
      bytes[i + 2] = (x ~/ 40 + y ~/ 40) % 2 * 255;
      bytes[i + 3] = 255;
    }
  }
  return Pixels(w, h, bytes);
}

/// Every 16th of the 512 numbers that the original tools give for it.
const patternAnswer = [
  .013, -.026, .039, .037, .022, -.017, -.071, .022, .04, -.003, .009, .114, -.007, -.065, -.028, -.026,
  .016, .017, .014, .024, -.003, -.001, -.026, -.002, -.013, -.076, -.0, .012, -.032, .037, .015, -.049, //
];

double alike(List<double> a, List<double> b) {
  double ab = 0, aa = 0, bb = 0;
  for (var i = 0; i < a.length; i++) {
    ab += a[i] * b[i];
    aa += a[i] * a[i];
    bb += b[i] * b[i];
  }
  return ab / sqrt(aa * bb);
}

import 'dart:math';
import 'dart:typed_data';

/// A picture as four bytes for each point: red, green, blue and nothing.
class Pixels {
  const Pixels(this.width, this.height, this.rgba);
  final int width, height;
  final Uint8List rgba;
}

/// A part of a picture, in shares of its width and height.
class Box {
  const Box(this.left, this.top, this.width, this.height);
  static const whole = Box(0, 0, 1, 1);
  final double left, top, width, height;
}

/// The model looks at a square of this many points.
const modelSize = 384;

/// What the model gets to see: [picture], or only [box] of it, squeezed into a square, as numbers from -1 to 1, first all reds.
///
/// Every point is the mean of all the points it stands for, as in the library the model was trained with.
Float32List modelInput(Pixels picture, {Box box = Box.whole}) {
  final x0 = (box.left * picture.width).round().clamp(0, picture.width - 1),
      y0 = (box.top * picture.height).round().clamp(0, picture.height - 1);
  final w = max(1, min((box.width * picture.width).round(), picture.width - x0));
  final h = max(1, min((box.height * picture.height).round(), picture.height - y0));
  final across = _Shrink(w, modelSize), down = _Shrink(h, modelSize), rgba = picture.rgba;

  final lines = Float32List(h * modelSize * 3);
  for (var y = 0, out = 0; y < h; y++) {
    final line = ((y0 + y) * picture.width + x0) * 4;
    for (var x = 0; x < modelSize; x++) {
      double r = 0, g = 0, b = 0;
      for (var k = across.first[x], at = line + across.from[x] * 4; k < across.first[x + 1]; k++, at += 4) {
        final share = across.shares[k];
        r += rgba[at] * share;
        g += rgba[at + 1] * share;
        b += rgba[at + 2] * share;
      }
      lines[out++] = r;
      lines[out++] = g;
      lines[out++] = b;
    }
  }
  const all = modelSize * modelSize;
  final seen = Float32List(all * 3);
  for (var y = 0; y < modelSize; y++) {
    for (var k = down.first[y], from = down.from[y] * modelSize * 3; k < down.first[y + 1]; k++) {
      final share = down.shares[k] / 127.5;
      for (var x = 0, to = y * modelSize; x < modelSize; x++, to++) {
        seen[to] += lines[from++] * share;
        seen[to + all] += lines[from++] * share;
        seen[to + 2 * all] += lines[from++] * share;
      }
    }
  }
  for (var i = 0; i < seen.length; i++) {
    seen[i] -= 1;
  }
  return seen;
}

/// Which points of a line of [length] go into each of [size] points, and with what share.
class _Shrink {
  _Shrink(int length, int size) {
    final scale = length / size, reach = max(scale, 1.0);
    for (var i = 0; i < size; i++) {
      final middle = (i + .5) * scale, start = max(0, (middle - reach + .5).floor()), end = min(length, (middle + reach + .5).floor());
      final here = [for (var k = start; k < end; k++) max(0.0, 1 - ((k + .5 - middle) / reach).abs())];
      final sum = here.fold(0.0, (a, b) => a + b);
      from.add(start);
      first.add(shares.length);
      shares.addAll([for (final s in here) s / sum]);
    }
    first.add(shares.length);
  }
  final from = <int>[], first = <int>[], shares = <double>[];
}

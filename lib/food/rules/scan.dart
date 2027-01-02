import 'dart:typed_data';

import 'package:zxing_lib/common.dart';
import 'package:zxing_lib/oned.dart';
import 'package:zxing_lib/zxing.dart';

import 'barcode.dart';
import 'picture.dart';

/// The number of a barcode in a picture, or null.
String? readBarcode(Pixels picture) {
  final grey = Uint8List(picture.width * picture.height), p = picture.rgba;
  for (var i = 0, at = 0; i < grey.length; i++, at += 4) {
    grey[i] = (p[at] * 77 + p[at + 1] * 150 + p[at + 2] * 29) >> 8;
  }
  return readBarcodeFrom(grey, width: picture.width, height: picture.height, stride: picture.width);
}

/// The same for the brightness alone, as a camera gives it. Its lines are [stride] long.
String? readBarcodeFrom(Uint8List grey, {required int width, required int height, required int stride}) {
  final level = Uint8List(width * height), turned = Uint8List(width * height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final v = grey[y * stride + x];
      level[y * width + x] = v;
      turned[x * height + height - 1 - y] = v;
    }
  }
  // The lines can lie across or along the picture. Two ways to tell dark from light: one for even light, one for shadows.
  for (final (lines, w, h) in [(level, width, height), (turned, height, width)]) {
    final source = RGBLuminanceSource.orig(w, h, lines);
    for (final binarizer in [GlobalHistogramBinarizer(source), HybridBinarizer(source)]) {
      try {
        final found = MultiFormatUPCEANReader(_hint).decode(BinaryBitmap(binarizer), _hint).text;
        if (Barcode.read(found) case final code?) return code;
      } on ReaderException {
        continue;
      }
    }
  }
  return null;
}

const _hint = DecodeHint(tryHarder: true, possibleFormats: [BarcodeFormat.ean13, BarcodeFormat.ean8]);

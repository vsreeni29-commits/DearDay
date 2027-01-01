import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import 'rules/picture.dart';

/// Opens a picture the right way up, at most [most] points long. Null when it is no picture.
Future<Pixels?> openPicture(Uint8List bytes, {int most = 1600}) async {
  ui.Codec? codec;
  ui.Image? picture;
  try {
    codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromUint8List(bytes),
      getTargetSize: (w, h) {
        final part = most / (w > h ? w : h);
        return part >= 1 ? const ui.TargetImageSize() : ui.TargetImageSize(width: (w * part).round(), height: (h * part).round());
      },
    );
    picture = (await codec.getNextFrame()).image;
    final points = await picture.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
    return points == null ? null : Pixels(picture.width, picture.height, points.buffer.asUint8List());
  } catch (_) {
    return null;
  } finally {
    picture?.dispose();
    codec?.dispose();
  }
}

/// The copy that stays with an entry: at most 800 points long and about 100 KB, without the place and time a camera writes into a file.
Future<Uint8List> smallCopy(Pixels picture) => compute(_shrink, picture, debugLabel: 'small copy');

Uint8List _shrink(Pixels p) {
  var small = img.Image.fromBytes(
    width: p.width,
    height: p.height,
    bytes: p.rgba.buffer,
    bytesOffset: p.rgba.offsetInBytes,
    numChannels: 4,
  );
  final longest = p.width > p.height ? p.width : p.height;
  if (longest > 800) {
    small = img.copyResize(
      small,
      width: (p.width * 800 / longest).round(),
      height: (p.height * 800 / longest).round(),
      interpolation: img.Interpolation.average,
    );
  }
  for (var quality = 82; ; quality -= 14) {
    final bytes = img.encodeJpg(small, quality: quality);
    if (bytes.length <= 130000 || quality < 40) return bytes;
  }
}

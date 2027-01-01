import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// A dish the photo recognition can name, and the words that find its foods.
typedef Dish = ({String name, String words});

/// The names and the directions they have in the eyes of the model. `tool/build_dishes.py` writes the file.
class Dishes {
  const Dishes._(this.names, this._length, this._directions);

  final List<Dish> names;
  final int _length;
  final Int8List _directions;

  static Dishes read(Uint8List packed) {
    final bytes = GZipDecoder().decodeBytes(packed), data = ByteData.sublistView(bytes);
    if (ascii.decode(bytes.sublist(0, 4)) != 'DDV1') throw const FormatException('Not the dishes of this app');
    final count = data.getUint16(4, Endian.little), length = data.getUint16(6, Endian.little), text = data.getUint32(8, Endian.little);
    final lines = utf8.decode(Uint8List.sublistView(bytes, 12, 12 + text)).split('\n');
    return Dishes._(
      [
        for (final line in lines)
          if (line.split('\t') case [final name, final words]) (name: name, words: words),
      ],
      length,
      Int8List.fromList(Int8List.sublistView(bytes, 12 + text, 12 + text + count * length)),
    );
  }

  /// The names whose direction is nearest to the one of a picture.
  List<Dish> nearest(List<double> direction, {int most = 5}) {
    final near = [
      for (var i = 0; i < names.length; i++)
        () {
          double sum = 0;
          for (var k = 0, at = i * _length; k < _length; k++) {
            sum += direction[k] * _directions[at + k];
          }
          return (i, sum);
        }(),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final (i, _) in near.take(most)) names[i]];
  }
}

import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'amount.dart';
import 'food.dart';
import 'nutrients.dart';

/// The built-in foods. `tool/build_foods.py` writes the file and describes it. A food is only put together when it is asked for.
class Catalogue {
  Catalogue._(this._keys, this._names, this._also, this._labels, this._values, this._firstMeasure, this._measures);

  final List<String> _keys, _names, _also, _labels;

  /// All foods of the first nutrient, then all of the next.
  final Uint16List _values;

  /// Where the measures of a food begin in [_measures], which holds a name and tenths of a gram for each.
  final Uint32List _firstMeasure;
  final Uint16List _measures;
  late final _places = {for (final (i, k) in _keys.indexed) k: i};
  late final _barcodes = {
    for (final (i, k) in _keys.indexed)
      if (k[0] == 'p' || k[0] == 'm') k.substring(1): i,
  };

  static Catalogue read(Uint8List packed) {
    // The browser preview has the file unpacked.
    final bytes = packed[0] == 0x1f ? GZipDecoder().decodeBytes(packed) : packed, data = ByteData.sublistView(bytes);
    if (ascii.decode(bytes.sublist(0, 4)) != 'DDF2') throw const FormatException('Not the foods of this app');
    final nutrients = data.getUint16(4, Endian.little), count = data.getUint32(6, Endian.little), sizes = data.getUint32(10, Endian.little);
    if (nutrients != Nutrient.values.length) throw const FormatException('Foods with other nutrients');
    var at = 16;
    List<String> lines() {
      final length = data.getUint32(at, Endian.little), text = utf8.decode(Uint8List.sublistView(bytes, at + 4, at + 4 + length));
      at += 4 + length;
      return text.split('\n');
    }

    Uint16List numbers(int length) {
      final all = Uint16List(length);
      for (var i = 0; i < length; i++, at += 2) {
        all[i] = bytes[at] | bytes[at + 1] << 8;
      }
      return all;
    }

    final keys = lines(), names = lines(), also = lines(), labels = lines(), values = numbers(nutrients * count);
    final first = Uint32List(count + 1);
    for (var i = 0; i < count; i++) {
      first[i + 1] = first[i] + bytes[at++];
    }
    return Catalogue._(keys, names, also, labels, values, first, numbers(sizes * 2));
  }

  int get length => _keys.length;

  /// All of them. Only what is looked at is put together, so the list itself needs no room.
  late final List<Food> all = _All(this);

  Food operator [](int i) {
    final key = _keys[i], product = key[0] == 'p' || key[0] == 'm';
    return Food(
      key: key,
      name: _names[i],
      also: _also[i],
      per100: Values({for (final n in Nutrient.values) n: ?_value(_values[n.index * length + i])}),
      measures: [
        for (var m = _firstMeasure[i]; m < _firstMeasure[i + 1]; m++) Measure(_labels[_measures[m * 2]], _measures[m * 2 + 1] / 10),
      ],
      barcode: product ? key.substring(1) : null,
      ml: key[0] == 'm',
    );
  }

  Food? byKey(String key) => switch (_places[key]) {
    final i? => this[i],
    null => null,
  };
  Food? byBarcode(String code) => switch (_barcodes[code]) {
    final i? => this[i],
    null => null,
  };
}

class _All extends ListBase<Food> {
  _All(this._of);
  final Catalogue _of;

  @override
  int get length => _of.length;
  @override
  Food operator [](int i) => _of[i];
  @override
  set length(int _) => throw UnsupportedError('The built-in foods stay as they are');
  @override
  void operator []=(int _, Food _) => throw UnsupportedError('The built-in foods stay as they are');
}

/// Dividing keeps 293.8 what it is. Multiplying by 0.1 would not.
double? _value(int v) {
  if (v == 0xFFFF) return null;
  final power = v >> 13, number = (v & 0x1FFF).toDouble();
  return power >= 4 ? number * const [1, 10, 100, 1000][power - 4] : number / const [10000, 1000, 100, 10][power];
}

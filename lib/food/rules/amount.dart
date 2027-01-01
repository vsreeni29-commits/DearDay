import 'package:flutter/foundation.dart';

import 'nutrients.dart' show grouped;

/// What a food is counted in, and how many grams one of it weighs. For drinks it is millilitres.
@immutable
class Measure {
  const Measure(this.name, this.weight);
  static const gram = Measure('g', 1), millilitre = Measure('ml', 1);

  final String name;
  final double weight;

  bool get plain => name == 'g' || name == 'ml';

  @override
  bool operator ==(Object other) => other is Measure && other.name == name && other.weight == weight;
  @override
  int get hashCode => Object.hash(name, weight);
  @override
  String toString() => '$name = $weight';
}

const _alike = {
  'g',
  'ml',
  'tbsp',
  'tsp',
  'small',
  'medium',
  'large',
  'regular',
  'jumbo',
  'miniature',
  'extra large',
  'extra small',
  'whole',
};

/// "cup, sliced" as "cups, sliced"
String _many(String name) {
  final at = name.indexOf(','), first = at < 0 ? name : name.substring(0, at), rest = at < 0 ? '' : name.substring(at);
  if (_alike.contains(first) || RegExp(r'[^s]s$').hasMatch(first)) return name;
  if (RegExp(r'[^aeiou]y$').hasMatch(first)) return '${first.substring(0, first.length - 1)}ies$rest';
  return '$first${RegExp(r'(ss|sh|ch|x)$').hasMatch(first) ? 'es' : 's'}$rest';
}

@immutable
class Amount {
  const Amount(this.count, this.measure);
  final double count;
  final Measure measure;

  double get grams => count * measure.weight;

  /// "1½ cups", "2 medium", "150 g"
  String get label {
    // The sizes in brackets help to choose. Afterwards they are only in the way.
    final name = measure.name.replaceAll(RegExp(r'\s*\([^)]*\)'), '').trim();
    return '${countLabel(count)} ${count > 1 ? _many(name) : name}';
  }

  @override
  bool operator ==(Object other) => other is Amount && other.count == count && other.measure == measure;
  @override
  int get hashCode => Object.hash(count, measure);
}

const _fractions = {'¼': 1 / 4, '½': 1 / 2, '¾': 3 / 4, '⅓': 1 / 3, '⅔': 2 / 3, '⅛': 1 / 8};

/// Reads "1.5", "1,5", "1 1/2", "1½" or "1,250". Null when it is no amount or could mean two things.
double? parseCount(String text) {
  final t = text.trim();
  double? of(double? v) => v != null && v.isFinite && v > 0 && v <= 10000 ? v : null;
  if (RegExp(r'^(\d{0,4})\s*([¼½¾⅓⅔⅛])$').firstMatch(t) case final m?) return of((int.tryParse(m[1]!) ?? 0) + _fractions[m[2]]!);
  if (RegExp(r'^(?:(\d{1,4})\s+)?(\d{1,2})/(\d{1,2})$').firstMatch(t) case final m?) {
    final below = int.parse(m[3]!);
    return below == 0 ? null : of(int.parse(m[1] ?? '0') + int.parse(m[2]!) / below);
  }
  // In India a comma before three digits groups thousands. Before one or two it stands for a point.
  if (RegExp(r'^\d{1,2},\d{3}$').hasMatch(t)) return of(double.parse(t.replaceAll(',', '')));
  if (RegExp(r'^\d{0,5}([.,]\d{1,2})?$').hasMatch(t)) return of(double.tryParse(t.replaceAll(',', '.')));
  return null;
}

/// "1½", "37.25"
String countLabel(double count) {
  final whole = count.floor();
  for (final MapEntry(key: sign, value: part) in _fractions.entries) {
    if (whole < 20 && (count - whole - part).abs() < .004) return '${whole == 0 ? '' : whole}$sign';
  }
  return grouped(countText(count));
}

/// The same with digits only, as it stands in a field.
String countText(double count) => count.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

int _place(Measure m) {
  final name = m.name;
  if (name.startsWith('cup')) return 1;
  if (RegExp(r'^(tbsp|tsp)').hasMatch(name)) return 3;
  return RegExp(r'^(package|container|jar|bunch|linear)').hasMatch(name) ? 4 : 0;
}

/// What a food can be counted in: pieces and servings first, then cups, then spoons, and always grams or millilitres.
List<Measure> measuresFor(List<Measure> own, {required bool ml}) {
  final all = [
    for (final m in own)
      if (!m.plain) m,
  ];
  final order = {for (final (i, m) in all.indexed) m: i};
  all.sort((a, b) => _place(a) != _place(b) ? _place(a) - _place(b) : order[a]! - order[b]!);
  return [...all, ml ? Measure.millilitre : Measure.gram];
}

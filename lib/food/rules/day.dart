import 'package:flutter/foundation.dart';

import 'amount.dart';
import 'nutrients.dart';

/// Something that was eaten. It keeps its own copy of the values, so a changed food never changes a past day.
@immutable
class Entry {
  const Entry({
    required this.id,
    required this.day,
    required this.minute,
    required this.name,
    required this.amount,
    required this.per100,
    this.ml = false,
    this.food,
    this.photo,
  });
  final String id, name;

  /// The number of the day in the app, and minutes from its midnight. After midnight they go on past 1440.
  final int day, minute;
  final Amount amount;
  final Values per100;

  /// Whether it is counted in millilitres.
  final bool ml;

  /// The key of its food, which may be gone by now, and the number of its photo.
  final String? food, photo;

  double get grams => amount.grams;
  Values get values => per100.times(grams / 100);

  /// "1½ cups, 300 g"
  String get howMuch => amount.measure.plain ? amount.label : '${amount.label}, ${countLabel(grams.roundToDouble())} ${ml ? 'ml' : 'g'}';
}

/// The sum of one nutrient over some foods.
@immutable
class Total {
  const Total(this.amount, this.missing);

  /// Null when it was measured for none of them.
  final double? amount;
  final List<Entry> missing;
  bool get complete => missing.isEmpty;
}

class DayOfFood {
  DayOfFood(this.entries);
  final List<Entry> entries;
  late final _values = [for (final e in entries) (entry: e, values: e.values)];
  final _totals = <Nutrient, Total>{};

  Total total(Nutrient nutrient) => _totals[nutrient] ??= _add(nutrient);

  Total _add(Nutrient nutrient) {
    double sum = 0;
    var measured = false;
    final missing = <Entry>[];
    for (final (:entry, :values) in _values) {
      if (entry.grams == 0) continue;
      final v = values[nutrient];
      if (v == null) {
        missing.add(entry);
      } else {
        measured = true;
        // Calories are shown without decimals. Added up as they are shown, the sum is the one a reader gets too.
        sum += nutrient == Nutrient.energy ? v.roundToDouble() : v;
      }
    }
    return Total(measured || missing.isEmpty ? sum : null, missing);
  }

  /// Where [nutrient] came from, the most first.
  List<({Entry entry, double amount, double share})> sources(Nutrient nutrient) {
    final all = [
      for (final (:entry, :values) in _values)
        if (values[nutrient] case final v? when v > 0) (entry, v),
    ];
    final sum = all.fold(0.0, (sum, e) => sum + e.$2);
    return [for (final (entry, v) in all) (entry: entry, amount: v, share: v / sum)]..sort((a, b) => b.amount.compareTo(a.amount));
  }
}

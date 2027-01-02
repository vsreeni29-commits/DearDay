import 'package:flutter/foundation.dart';

import 'amount.dart';
import 'nutrients.dart';

enum FoodSource {
  /// Typed in by the owner.
  own('Yours'),

  /// From the recipe file the owner imported.
  recipe('Indian recipe'),
  usda('USDA'),
  ifct('Indian food tables'),
  product('Packaged, Open Food Facts');

  const FoodSource(this.label);
  final String label;
}

/// Something that can be eaten, with its values for 100 g, or for 100 ml when it is a drink.
@immutable
class Food {
  const Food({
    required this.key,
    required this.name,
    required this.per100,
    this.brand = '',
    this.also = '',
    this.measures = const [],
    this.barcode,
    this.ml = false,
  });

  /// Its first letter says where it is from: u for USDA, i for the Indian food tables, p and m for packaged products,
  /// r for imported recipes, o for the owner's own.
  final String key;
  final String name, brand;

  /// Other names it can be found by.
  final String also;
  final Values per100;
  final List<Measure> measures;
  final String? barcode;
  final bool ml;

  FoodSource get source => switch (key[0]) {
    'u' => FoodSource.usda,
    'i' => FoodSource.ifct,
    'p' || 'm' => FoodSource.product,
    'r' => FoodSource.recipe,
    _ => FoodSource.own,
  };
}

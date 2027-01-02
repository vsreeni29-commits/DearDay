import 'dart:io';

import 'package:dear_day/food/rules/catalogue.dart';
import 'package:dear_day/food/rules/food.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:flutter_test/flutter_test.dart';

/// More than this in 100 g is a slip of the source, such as mcg written down as mg. Liver, cod liver oil, oysters, yeast, dried
/// herbs, enriched flakes and powders to take as a supplement hold that much, so they are named below.
const most = {
  Nutrient.copper: 20.0,
  Nutrient.manganese: 65.0,
  Nutrient.selenium: 700.0,
  Nutrient.zinc: 25.0,
  Nutrient.iron: 50.0,
  Nutrient.vitaminC: 600.0,
  Nutrient.vitaminA: 1650.0,
  Nutrient.vitaminE: 70.0,
  Nutrient.b1: 6.0,
  Nutrient.b2: 6.0,
  Nutrient.b6: 6.0,
};
final _rich = RegExp(
  'pate, truffle|incaparina|liver|giblets|kidney|spleen|oyster|fish oil|yeast|herb|spice|cumin|jeera|turmeric|haldi|cereal|enriched|fortified|whale|seaweed|'
  'spearmint|tea|protein|whey|vitamin|supplement|gumm|gainer|collagen|hydrat|pre-?workout|nutri|360 all|acerola|freeze-dried|'
  'high vitamin c|orange-flavor|wheat germ|brazil|bar|milkfat|paprika|pepper|carrot|braunschweiger|toddler|isolate|powder',
  caseSensitive: false,
);

Iterable<String> tooMuch(Iterable<Food> foods) => [
  for (final f in foods)
    if (!_rich.hasMatch(f.name))
      for (final MapEntry(key: n, value: limit) in most.entries)
        if ((f.per100[n] ?? 0) > limit) '${f.name}: ${n.show(f.per100[n]!)} of ${n.label}',
];

void main() {
  Catalogue read(String name) => Catalogue.read(File('assets/food/$name.gz').readAsBytesSync());
  final foods = read('foods'), products = read('products');

  test('no built-in food holds an amount that cannot be true', () {
    expect(tooMuch(foods.all), isEmpty);
    expect(tooMuch(products.all), isEmpty);
  });

  test('fish of the Indian tables holds as much vitamin B6 as fish elsewhere', () {
    final rohu = foods.all.firstWhere((f) => f.name == 'Rohu, raw (Indian)');
    expect(rohu.per100[Nutrient.b6], closeTo(.24, .01));
    final indian = [
      for (final f in foods.all)
        if (f.key.startsWith('i')) ?f.per100[Nutrient.b6],
    ];
    expect(indian.length, greaterThan(500));
    expect(indian.every((v) => v < 1.1), isTrue);
  });

  test('a powder in mcg is not taken for one in mg', () {
    for (final f in foods.all) {
      if (RegExp('formula|toddler|shake', caseSensitive: false).hasMatch(f.name)) {
        expect(f.per100[Nutrient.manganese] ?? 0, lessThan(10), reason: f.name);
        expect(f.per100[Nutrient.copper] ?? 0, lessThan(10), reason: f.name);
      }
      if (f.name.startsWith('Babyfood')) expect(f.per100[Nutrient.vitaminC] ?? 0, lessThan(600), reason: f.name);
    }
  });
}

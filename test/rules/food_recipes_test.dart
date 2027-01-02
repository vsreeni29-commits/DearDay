import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/food.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/rules/recipes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/recipe_sheet.dart';

void main() {
  const made = {
    'food_code': 'XX001',
    'food_name': 'Made-up porridge (Kanji & rice)',
    'energy_kcal': 50.0,
    'carb_g': 8.0,
    'protein_g': 1.5,
    'fat_g': 1.0,
    'freesugar_g': 0.0,
    'fibre_g': .5,
    'sfa_mg': 300.0,
    'mufa_mg': 0.0,
    'cholesterol_mg': 0.0,
    'calcium_mg': 20.0,
    'iron_mg': 0.0,
    'selenium_ug': 1.25,
    'vita_ug': 24.0,
    'carotenoids_ug': 12.0,
    'vitd2_ug': .25,
    'vitd3_ug': .5,
    'vitk1_ug': 0.0,
    'vitk2_ug': 0.0,
    'folate_ug': 4.0,
    'vitb1_mg': .05,
    'servings_unit': 'bowl',
    'unit_serving_energy_kcal': 125.0,
  };

  test('a row becomes a food', () {
    final all = readRecipes(recipeSheet([made]));
    final f = all.single;
    expect(f.key, 'rXX001');
    expect(f.source, FoodSource.recipe);
    expect(f.name, 'Made-up porridge (Kanji & rice)');
    expect(f.per100[Nutrient.energy], 50);
    expect(f.per100[Nutrient.carbs], 8.5, reason: 'the file tells them without fibre, the app counts them with it');
    expect(f.per100[Nutrient.saturated], closeTo(.3, 1e-9), reason: 'milligrams there, grams here');
    expect(f.per100[Nutrient.selenium], 1.25);
    expect(f.per100[Nutrient.vitaminD], .75);
    expect(f.per100[Nutrient.folate], 4);
    expect(f.measures, [const Measure('bowl', 250)], reason: 'a bowl has 125 kcal and 100 g have 50');
  });

  test('a zero there often means that it was not measured', () {
    final f = readRecipes(recipeSheet([made])).single;
    for (final n in [Nutrient.mono, Nutrient.cholesterol, Nutrient.iron, Nutrient.vitaminK, Nutrient.choline, Nutrient.b12]) {
      expect(f.per100[n], isNull, reason: n.label);
    }
    expect(f.per100[Nutrient.sugar], 0, reason: 'sugar, fibre, protein and fat can really be none');
  });

  test('vitamin A that leaves the vegetables out is not taken', () {
    double? a(double retinol, double carotene) => readRecipes(
      recipeSheet([
        {...made, 'vita_ug': retinol, 'carotenoids_ug': carotene},
      ]),
    ).single.per100[Nutrient.vitaminA];
    expect(a(24, 12), 24);
    expect(a(24, 1200), isNull);
    expect(a(0, 0), isNull);
  });

  test('more salt than anybody could eat is a slip of the file, except in pickles and spice mixes', () {
    double? sodium(String name, double mg) => readRecipes(
      recipeSheet([
        {...made, 'food_name': name, 'sodium_mg': mg},
      ]),
    ).single.per100[Nutrient.sodium];
    expect(sodium('Made-up soup', 12000), isNull);
    expect(sodium('Made-up soup', 420), 420);
    expect(sodium('Made-up mango pickle (Aam ka achaar)', 6400), 6400);
    expect(sodium('Chat masala', 11800), 11800);
    expect(sodium('Masala omelette', 2900), isNull);
  });

  test('a recipe without a serving has grams only, and one that is no food is left out', () {
    final all = readRecipes(
      recipeSheet([
        {...made, 'servings_unit': '', 'unit_serving_energy_kcal': null},
        {...made, 'food_code': 'XX002', 'servings_unit': 'bowl', 'unit_serving_energy_kcal': 0.0},
        {...made, 'food_code': 'XX003', 'food_name': ''},
        {...made, 'food_code': 'XX004', 'energy_kcal': null},
        {...made, 'food_code': 'XX005', 'energy_kcal': 4000.0},
        {...made, 'food_code': ''},
      ]),
    );
    expect([for (final f in all) f.key], ['rXX001', 'rXX002']);
    expect(all.every((f) => f.measures.isEmpty), isTrue);
  });

  test('the same code twice counts once', () {
    expect(readRecipes(recipeSheet([made, made])), hasLength(1));
  });

  test('columns may be in another order, and texts inside the cells', () {
    final turned = Map.fromEntries(made.entries.toList().reversed);
    expect(readRecipes(recipeSheet([turned], inline: true)).single.name, 'Made-up porridge (Kanji & rice)');
  });

  test('any other file is refused with a reason', () {
    Uint8List zip(Map<String, String> files) {
      final a = Archive();
      files.forEach((name, text) => a.addFile(ArchiveFile.bytes(name, utf8.encode(text))));
      return ZipEncoder().encodeBytes(a);
    }

    for (final bad in [
      Uint8List(0),
      utf8.encode('just a text'),
      zip({'note.txt': 'hello'}),
      zip({'xl/worksheets/sheet1.xml': '<worksheet><sheetData></sheetData></worksheet>'}),
      recipeSheet([
        {'name': 'My list', 'price': 3.0},
      ]),
      recipeSheet([]),
    ]) {
      expect(() => readRecipes(bad), throwsA(isA<NotRecipes>()));
    }
  });
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'amount.dart';
import 'food.dart';
import 'nutrients.dart';

/// The file is another one than the Indian recipe file.
class NotRecipes implements Exception {
  const NotRecipes();
}

/// Reads the workbook of the Indian Nutrient Databank, which the owner downloads. It may not be shared, so it is not part of the app.
List<Food> readRecipes(Uint8List bytes) {
  final rows = _rows(bytes);
  final heads = rows.firstOrNull?.map((column, text) => MapEntry(text.trim().toLowerCase(), column)) ?? const {};
  if (!['food_code', 'food_name', 'energy_kcal', 'protein_g', 'fat_g', 'carb_g'].every(heads.containsKey)) throw const NotRecipes();
  final foods = <String, Food>{};
  for (final row in rows.skip(1)) {
    String text(String head) => row[heads[head]]?.trim() ?? '';
    double? number(String head) => switch (double.tryParse(text(head))) {
      final v? when v.isFinite && v >= 0 => v,
      _ => null,
    };
    // For what there is little of, a zero cannot be told from "nobody measured it".
    double? some(String head, [double by = 1]) => switch (number(head)) {
      final v? when v > 0 => v / by,
      _ => null,
    };
    double? both(String a, String b) => switch ((some(a), some(b))) {
      (null, null) => null,
      (final a, final b) => (a ?? 0) + (b ?? 0),
    };
    final code = text('food_code'), name = text('food_name'), energy = number('energy_kcal');
    if (code.isEmpty || name.isEmpty || energy == null || energy > 905) continue;
    final serving = number('unit_serving_energy_kcal'), unit = text('servings_unit');
    // Vitamin A there counts only what comes from animals. Where vegetables give much more than a little, it would be far too low.
    final retinol = some('vita_ug'), fromPlants = (number('carotenoids_ug') ?? 0) / 12;
    foods['r$code'] ??= Food(
      key: 'r$code',
      name: name,
      per100: Values({
        Nutrient.energy: energy,
        Nutrient.protein: ?number('protein_g'),
        Nutrient.carbs: ?switch (number('carb_g')) {
          final carbs? => carbs + (number('fibre_g') ?? 0),
          null => null,
        },
        Nutrient.sugar: ?number('freesugar_g'),
        Nutrient.fibre: ?number('fibre_g'),
        Nutrient.fat: ?number('fat_g'),
        Nutrient.saturated: ?some('sfa_mg', 1000),
        Nutrient.mono: ?some('mufa_mg', 1000),
        Nutrient.poly: ?some('pufa_mg', 1000),
        Nutrient.cholesterol: ?some('cholesterol_mg'),
        Nutrient.calcium: ?some('calcium_mg'),
        Nutrient.iron: ?some('iron_mg'),
        Nutrient.magnesium: ?some('magnesium_mg'),
        Nutrient.phosphorus: ?some('phosphorus_mg'),
        Nutrient.potassium: ?some('potassium_mg'),
        Nutrient.sodium: ?switch (some('sodium_mg')) {
          // Some soups of the file have as much salt as sea water five times over.
          final v? when v > 2000 && !_salty.hasMatch(name) => null,
          final v => v,
        },
        Nutrient.zinc: ?some('zinc_mg'),
        Nutrient.copper: ?some('copper_mg'),
        Nutrient.manganese: ?some('manganese_mg'),
        Nutrient.selenium: ?some('selenium_ug'),
        Nutrient.vitaminA: ?(retinol != null && fromPlants <= retinol * .1 ? retinol : null),
        Nutrient.vitaminC: ?some('vitc_mg'),
        Nutrient.vitaminD: ?both('vitd2_ug', 'vitd3_ug'),
        Nutrient.vitaminE: ?some('vite_mg'),
        Nutrient.vitaminK: ?both('vitk1_ug', 'vitk2_ug'),
        Nutrient.b1: ?some('vitb1_mg'),
        Nutrient.b2: ?some('vitb2_mg'),
        Nutrient.b3: ?some('vitb3_mg'),
        Nutrient.b5: ?some('vitb5_mg'),
        Nutrient.b6: ?some('vitb6_mg'),
        Nutrient.folate: ?some('folate_ug'),
      }),
      measures: [
        if (unit.isNotEmpty && serving != null && serving > 0 && energy > 0)
          // The file gives the energy of a serving and of 100 g, and so its weight.
          Measure(unit, (serving / energy * 1000).roundToDouble() / 10),
      ],
    );
  }
  if (foods.isEmpty) throw const NotRecipes();
  return foods.values.toList();
}

final _salty = RegExp(r'pickle|achaar|\bpapad|(?:chat|chaat|garam|kashmiri|sambar|rasam) masala', caseSensitive: false);
final _row = RegExp(r'<row\b[^>]*?(?:/>|>(.*?)</row>)', dotAll: true), _string = RegExp(r'<si\b[^>]*>(.*?)</si>', dotAll: true);
final _cell = RegExp(r'<c\b([^>]*?)(?:/>|>(.*?)</c>)', dotAll: true), _text = RegExp(r'<t\b[^>]*>(.*?)</t>', dotAll: true);
final _value = RegExp(r'<v>(.*?)</v>', dotAll: true), _place = RegExp(r'\br="([A-Z]+)\d+"'), _sign = RegExp(r'&(#x?[0-9a-fA-F]+|\w+);');

String _plain(String xml) => xml.replaceAllMapped(_sign, (m) {
  final name = m[1]!;
  if (name.startsWith('#')) {
    final code = name[1] == 'x' ? int.tryParse(name.substring(2), radix: 16) : int.tryParse(name.substring(1));
    return code == null || code > 0x10FFFF ? '' : String.fromCharCode(code);
  }
  return const {'amp': '&', 'lt': '<', 'gt': '>', 'quot': '"', 'apos': "'"}[name] ?? '';
});

/// The cells of the first sheet, by the letters of their column.
List<Map<String, String>> _rows(Uint8List bytes) {
  final Archive book;
  final String sheet, shared;
  try {
    if (bytes.length < 4 || bytes[0] != 0x50 || bytes[1] != 0x4B) throw const NotRecipes();
    book = ZipDecoder().decodeBytes(bytes);
    String? read(String name) => switch (book.findFile(name)?.readBytes()) {
      final b? => utf8.decode(b, allowMalformed: true),
      null => null,
    };
    sheet = read('xl/worksheets/sheet1.xml') ?? (throw const NotRecipes());
    shared = read('xl/sharedStrings.xml') ?? '';
  } on NotRecipes {
    rethrow;
  } on Object {
    throw const NotRecipes();
  }
  String inside(String xml) => [for (final t in _text.allMatches(xml)) _plain(t[1]!)].join();
  final strings = [for (final s in _string.allMatches(shared)) inside(s[1]!)];
  return [
    for (final row in _row.allMatches(sheet))
      {
        for (final c in _cell.allMatches(row[1] ?? ''))
          if (_place.firstMatch(c[1]!) case final at? when c[2] != null)
            at[1]!: switch (_value.firstMatch(c[2]!)?[1]) {
              final v? when c[1]!.contains('t="s"') => strings.elementAtOrNull(int.tryParse(v) ?? -1) ?? '',
              final v? => _plain(v),
              null => inside(c[2]!),
            },
      },
  ];
}

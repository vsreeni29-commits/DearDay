import 'package:flutter/foundation.dart';

enum NutrientGroup {
  main('Energy and the big four'),
  sugarAndFat('Sugar and kinds of fat'),
  vitamins('Vitamins and choline'),
  minerals('Minerals'),
  other('Others');

  const NutrientGroup(this.label);
  final String label;
}

/// What the app knows about a food. The names are stored, and the order is the one in the files with the built-in foods
/// (`tool/build_foods.py`), so new ones only go to the end.
enum Nutrient {
  energy('Calories', 'kcal', NutrientGroup.main),
  protein('Protein', 'g', NutrientGroup.main),
  carbs('Carbohydrate', 'g', NutrientGroup.main),
  sugar('Sugar', 'g', NutrientGroup.sugarAndFat),
  fibre('Fibre', 'g', NutrientGroup.main),
  fat('Fat', 'g', NutrientGroup.main),
  saturated('Saturated fat', 'g', NutrientGroup.sugarAndFat),
  mono('Monounsaturated fat', 'g', NutrientGroup.sugarAndFat),
  poly('Polyunsaturated fat', 'g', NutrientGroup.sugarAndFat),
  omega3('Omega-3 fat', 'g', NutrientGroup.sugarAndFat),
  trans('Trans fat', 'g', NutrientGroup.sugarAndFat),
  cholesterol('Cholesterol', 'mg', NutrientGroup.sugarAndFat),
  calcium('Calcium', 'mg', NutrientGroup.minerals),
  iron('Iron', 'mg', NutrientGroup.minerals),
  magnesium('Magnesium', 'mg', NutrientGroup.minerals),
  phosphorus('Phosphorus', 'mg', NutrientGroup.minerals),
  potassium('Potassium', 'mg', NutrientGroup.minerals),
  sodium('Sodium', 'mg', NutrientGroup.minerals),
  zinc('Zinc', 'mg', NutrientGroup.minerals),
  copper('Copper', 'mg', NutrientGroup.minerals),
  manganese('Manganese', 'mg', NutrientGroup.minerals),
  selenium('Selenium', 'mcg', NutrientGroup.minerals),
  vitaminA('Vitamin A', 'mcg', NutrientGroup.vitamins),
  vitaminC('Vitamin C', 'mg', NutrientGroup.vitamins),
  vitaminD('Vitamin D', 'mcg', NutrientGroup.vitamins),
  vitaminE('Vitamin E', 'mg', NutrientGroup.vitamins),
  vitaminK('Vitamin K', 'mcg', NutrientGroup.vitamins),
  b1('Vitamin B1, thiamine', 'mg', NutrientGroup.vitamins),
  b2('Vitamin B2, riboflavin', 'mg', NutrientGroup.vitamins),
  b3('Vitamin B3, niacin', 'mg', NutrientGroup.vitamins),
  b5('Vitamin B5, pantothenic acid', 'mg', NutrientGroup.vitamins),
  b6('Vitamin B6', 'mg', NutrientGroup.vitamins),
  folate('Vitamin B9, folate', 'mcg', NutrientGroup.vitamins),
  b12('Vitamin B12', 'mcg', NutrientGroup.vitamins),
  choline('Choline', 'mg', NutrientGroup.vitamins),
  water('Water', 'g', NutrientGroup.other),
  caffeine('Caffeine', 'mg', NutrientGroup.other),
  alcohol('Alcohol', 'g', NutrientGroup.other);

  const Nutrient(this.label, this.unit, this.group);
  final String label, unit;
  final NutrientGroup group;

  /// The ones of a group in the order they are shown in.
  static List<Nutrient> of(NutrientGroup group) => group == NutrientGroup.main
      ? const [energy, protein, carbs, fat, fibre]
      : [
          for (final n in values)
            if (n.group == group) n,
        ];

  /// "62 g", "0.89 mcg", "1,840 kcal"
  String show(double amount) => '${number(amount)} $unit';

  /// Short, but a little is never shown as nothing.
  String number(double amount) {
    final least = this == energy ? 1.0 : .01;
    if (amount > 0 && amount < least / 2) return 'less than ${this == energy ? '1' : '0.01'}';
    final digits = this == energy || amount >= 9.95
        ? 0
        : amount >= .995
        ? 1
        : 2;
    return grouped(_trimmed(amount.toStringAsFixed(digits)));
  }
}

String _trimmed(String number) => number.contains('.') ? number.replaceFirst(RegExp(r'\.?0+$'), '') : number;

/// "1840" as "1,840"
String grouped(String number) {
  final parts = number.split('.');
  return [parts.first.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},'), ...parts.skip(1)].join('.');
}

/// Amounts of nutrients. One that is not in here was not measured, which is something else than zero.
@immutable
class Values {
  const Values(this._of);
  static const none = Values({});

  final Map<Nutrient, double> _of;

  double? operator [](Nutrient nutrient) => _of[nutrient];
  Iterable<Nutrient> get known => _of.keys;
  bool get isEmpty => _of.isEmpty;

  Values times(double factor) => Values({for (final MapEntry(:key, :value) in _of.entries) key: value * factor});
  Values withValue(Nutrient nutrient, double? value) => Values(
    {..._of}
      ..remove(nutrient)
      ..addAll({nutrient: ?value}),
  );

  /// "energy:128.5,protein:6"
  String write() => [
    for (final n in Nutrient.values)
      if (_of[n] case final v?) '${n.name}:${_trimmed(v.toStringAsFixed(6))}',
  ].join(',');

  static Values read(String text) {
    final all = <Nutrient, double>{};
    for (final part in text.split(',')) {
      final at = part.indexOf(':');
      if (at < 0) continue;
      final nutrient = Nutrient.values.asNameMap()[part.substring(0, at)], value = double.tryParse(part.substring(at + 1));
      if (nutrient != null && value != null && value.isFinite && value >= 0) all[nutrient] = value;
    }
    return Values(all);
  }

  @override
  bool operator ==(Object other) => other is Values && mapEquals(other._of, _of);
  @override
  int get hashCode => Object.hashAllUnordered([for (final e in _of.entries) Object.hash(e.key, e.value)]);
  @override
  String toString() => write();
}

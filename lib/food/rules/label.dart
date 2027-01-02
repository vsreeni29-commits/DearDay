import 'nutrients.dart';

/// Turns what stands on a packet into values for 100 g. [of] is how much the label speaks of, such as 30 g for one serving.
/// What is not written is not measured.
Values fromLabel(Map<Nutrient, double> written, {required double of, bool kilojoules = false, bool salt = false}) => Values({
  for (final MapEntry(key: n, value: v) in written.entries)
    n:
        v *
        100 /
        of *
        switch (n) {
          Nutrient.energy when kilojoules => 1 / 4.184,
          // A gram of salt holds 400 mg of sodium.
          Nutrient.sodium when salt => 400,
          _ => 1,
        },
});

/// Reads "12.5", "12,5", "1,628" or "0". Null when it is no number.
double? parseValue(String text) {
  final t = text.trim();
  if (RegExp(r'^\d{1,3},\d{3}$').hasMatch(t)) return double.parse(t.replaceAll(',', ''));
  return RegExp(r'^(\d{1,6}([.,]\d{0,3})?|[.,]\d{1,3})$').hasMatch(t) ? double.tryParse(t.replaceAll(',', '.')) : null;
}

/// "12.5", as it stands in a field.
String plainNumber(double value) => value.toStringAsFixed(value < 1 ? 3 : 2).replaceFirst(RegExp(r'\.?0+$'), '');

/// What is impossible in 100 g, or null.
String? labelProblem(Values per100) {
  double of(Nutrient n) => per100[n] ?? 0;
  if (of(Nutrient.protein) + of(Nutrient.carbs) + of(Nutrient.fat) > 105) {
    return 'Protein, carbohydrate and fat are more than 100 g in 100 g. Are these the numbers for one serving?';
  }
  if (of(Nutrient.energy) > 905) return 'These are more calories than pure fat has. Are they kilojoules, or the numbers for one serving?';
  for (final (part, whole, name) in [
    (Nutrient.sugar, Nutrient.carbs, 'Sugar'),
    (Nutrient.saturated, Nutrient.fat, 'Saturated fat'),
    (Nutrient.trans, Nutrient.fat, 'Trans fat'),
  ]) {
    if (per100[whole] case final w? when of(part) > w * 1.05 + .1) return '$name cannot be more than ${whole.label.toLowerCase()}.';
  }
  return null;
}

/// What looks wrong but may be right: calories that do not fit the rest of the label.
String? labelDoubt(Values per100) {
  if ((per100[Nutrient.energy], per100[Nutrient.protein], per100[Nutrient.carbs], per100[Nutrient.fat]) case (
    final energy?,
    final protein?,
    final carbs?,
    final fat?,
  )) {
    final sum = protein * 4 + carbs * 4 + fat * 9;
    if ((energy - sum).abs() > 40 + sum * .3) {
      return 'Protein, carbohydrate and fat make about ${Nutrient.energy.show(sum)} in 100 g, the label says ${Nutrient.energy.show(energy)}.';
    }
  }
  return null;
}

import '../core/day_time.dart';
import '../core/db/database.dart' show newId;
import '../food/rules/amount.dart';
import '../food/rules/day.dart';
import '../food/rules/food.dart';
import '../food/rules/needs.dart';
import '../food/rules/nutrients.dart';
import '../food/rules/targets.dart';
import '../food/store.dart';

/// Two months of made-up meals and weights. The values of the built-in foods are their real ones.
Future<void> foodSamples(FoodStore store, Day today, int minute) async {
  // A kitchen's own bhaji with a few values only, so that "not measured" can be seen too.
  const bhaji = Food(
    key: 'osample-bhaji',
    name: 'Potato bhaji from our kitchen',
    per100: Values({
      Nutrient.energy: 118,
      Nutrient.protein: 2,
      Nutrient.carbs: 16,
      Nutrient.fat: 5.2,
      Nutrient.fibre: 2.1,
      Nutrient.sodium: 310,
    }),
    measures: [Measure('katori', 120)],
  );
  await store.saveFood(bhaji);
  _Dish own(Food f) => _Dish(f.key, f.name, f.per100, f.measures.first);

  const grams = [71400, 71600, 71200, 71300, 70900, 71000, 70700, 70800, 70400, 70500, 70300];
  final begin = today.add(-(grams.length - 1) * 6), meals = <Entry>[];
  for (var day = begin; day <= today; day = day.add(1)) {
    // Some weeks have bigger portions than others.
    final n = day.number % 4,
        more = const [2, 1, 0, 1, 0][(day.number - begin.number) ~/ 7 % 5],
        eaten = <(int, _Dish, double)>[
          (8 * 60 + 10, n.isEven ? _idli : _roti, n.isEven ? 3 : 2),
          (8 * 60 + 10, n.isEven ? _sambar : _egg, n.isEven ? 1 : 2),
          (8 * 60 + 25, _coffee, 1),
          if (n != 1) (11 * 60, _banana, 1),
          (13 * 60 + 15, _rice, 1 + more / 2),
          (13 * 60 + 15, n == 3 ? _spinach : _lentils, 1),
          (13 * 60 + 20, _curd, .5),
          if (n.isOdd) (17 * 60 + 20, _almonds, 15),
          if (n != 2) (17 * 60 + 30, _papaya, 1),
          (20 * 60 + 20, _roti, 2 + more.toDouble()),
          (20 * 60 + 20, n == 0 ? own(bhaji) : _lentils, 1),
          (21 * 60 + 40, _milk, 1),
        ];
    meals.addAll([
      for (final (at, d, count) in eaten)
        if (day < today || at <= minute)
          Entry(id: newId(), day: day.number, minute: at, name: d.name, amount: Amount(count, d.measure), per100: d.per100, food: d.key),
    ]);
  }
  await store.add(meals);
  // Somebody made up, with one number of their own.
  await store.savePerson(
    Person(
      from: begin,
      sex: Sex.man,
      born: today.year - 34,
      height: 1720,
      grams: grams.first,
      life: Lifestyle.some,
      aim: Aim.muscleAndBelly,
    ),
  );
  await store.setTarget(Target(Nutrient.fibre, begin, TargetKind.atLeast, 35));
  for (final (i, g) in grams.indexed) {
    await store.weigh(today.add(-(grams.length - 1 - i) * 6), g);
  }
  for (final (i, mm) in const [889, 884, 886, 878, 873, 869].indexed) {
    await store.measureWaist(today.add(-(5 - i) * 11), mm);
  }
}

class _Dish {
  const _Dish(this.key, this.name, this.per100, this.measure);
  final String key, name;
  final Values per100;
  final Measure measure;
}

final _idli = _Dish(
  'u2708346',
  'Idli',
  Values.read(
    'energy:128,protein:6.36,carbs:24.98,sugar:1.85,fibre:5.8,fat:0.35,saturated:0.056,mono:0.09,poly:0.142,omega3:0.019,cholesterol:0,calcium:10,iron:0.89,magnesium:25,phosphorus:67,potassium:233,sodium:252,'
    'zinc:0.86,copper:0.141,selenium:3.5,vitaminA:0,vitaminC:0.2,vitaminD:0,vitaminE:0.04,vitaminK:3.1,b1:0.122,b2:0.04,b3:0.676,b6:0.042,folate:39,b12:0,choline:21.7,water:67.21,caffeine:0,alcohol:0',
  ),
  const Measure('item', 38.0),
);
final _sambar = _Dish(
  'u2707430',
  'Sambar, vegetable stew',
  Values.read(
    'energy:86,protein:4.33,carbs:11.77,sugar:1.97,fibre:4,fat:2.71,saturated:0.367,mono:1.102,poly:1.046,omega3:0.132,cholesterol:0,calcium:19,iron:1.67,magnesium:23,phosphorus:90,potassium:237,sodium:207,'
    'zinc:0.64,copper:0.134,selenium:1.7,vitaminA:7,vitaminC:3.2,vitaminD:0,vitaminE:0.63,vitaminK:7.5,b1:0.092,b2:0.047,b3:0.654,b6:0.11,folate:86,b12:0,choline:16.8,water:80.06,caffeine:0,alcohol:0',
  ),
  const Measure('cup', 248.0),
);
final _roti = _Dish(
  'u2707713',
  'Bread, chappatti or roti',
  Values.read(
    'energy:299,protein:7.85,carbs:46.13,sugar:2.93,fibre:9.7,fat:9.2,saturated:3.311,mono:2.091,poly:0.761,omega3:0.03,cholesterol:0,calcium:36,iron:2.2,magnesium:56,phosphorus:158,potassium:196,sodium:298,'
    'zinc:1.54,copper:0.229,selenium:26.6,vitaminA:0,vitaminC:0,vitaminD:0,vitaminE:0.55,vitaminK:3.3,b1:0.36,b2:0.18,b3:4.61,b6:0.28,folate:38,b12:0,choline:7.8,water:35.43,caffeine:0,alcohol:0',
  ),
  const Measure('medium chappatti or roti (7")', 40.0),
);
final _egg = _Dish(
  'u2707154',
  'Egg, whole, boiled or poached',
  Values.read(
    'energy:143,protein:12.4,carbs:0.96,sugar:0.2,fibre:0,fat:9.96,saturated:3.2,mono:3.63,poly:1.82,omega3:0.011,cholesterol:411,calcium:48,iron:1.67,magnesium:11,phosphorus:184,potassium:132,sodium:129,'
    'zinc:1.24,copper:0,selenium:31.1,vitaminA:180,vitaminC:0,vitaminD:2.5,vitaminE:1.05,vitaminK:0.3,b1:0.062,b2:0.398,b3:0,b6:0.06,folate:53,b12:0.82,choline:268,water:75.8,caffeine:0,alcohol:0',
  ),
  const Measure('egg', 50.0),
);
final _coffee = _Dish(
  'u2710375',
  'Coffee, brewed',
  Values.read(
    'energy:1,protein:0.12,carbs:0,sugar:0,fibre:0,fat:0.02,saturated:0.002,mono:0.015,poly:0.001,omega3:0,cholesterol:0,calcium:2,iron:0.01,magnesium:3,phosphorus:3,potassium:49,sodium:2,zinc:0.02,'
    'copper:0.002,selenium:0,vitaminA:0,vitaminC:0,vitaminD:0,vitaminE:0.01,vitaminK:0.1,b1:0.014,b2:0.076,b3:0.191,b6:0.001,folate:2,b12:0,choline:2.6,water:99.4,caffeine:40,alcohol:0',
  ),
  const Measure('cup', 240.0),
);
final _banana = _Dish(
  'u2709224',
  'Banana, raw',
  Values.read(
    'energy:97,protein:0.74,carbs:22.71,sugar:15.8,fibre:1.7,fat:0.28,saturated:0.112,mono:0.032,poly:0.073,omega3:0.027,cholesterol:0,calcium:5,iron:0,magnesium:28,phosphorus:22,potassium:326,sodium:0,'
    'zinc:0.16,copper:0.101,selenium:0,vitaminA:1,vitaminC:12,vitaminD:0,vitaminE:0.1,vitaminK:0.1,b1:0.054,b2:0,b3:0.653,b6:0.212,folate:15,b12:0,choline:9.8,water:75.6,caffeine:0,alcohol:0',
  ),
  const Measure('banana', 126.0),
);
final _rice = _Dish(
  'u2708408',
  'Rice, white, cooked, no added fat',
  Values.read(
    'energy:129,protein:2.67,carbs:27.99,sugar:0.05,fibre:0.4,fat:0.28,saturated:0.077,mono:0.087,poly:0.076,omega3:0.013,cholesterol:0,calcium:10,iron:1.19,magnesium:12,phosphorus:43,potassium:35,sodium:245,'
    'zinc:0.49,copper:0.069,selenium:7.5,vitaminA:0,vitaminC:0,vitaminD:0,vitaminE:0.04,vitaminK:0,b1:0.162,b2:0.013,b3:1.467,b6:0.092,folate:96,b12:0,choline:2.1,water:68.01,caffeine:0,alcohol:0',
  ),
  const Measure('cup, cooked', 158.0),
);
final _spinach = _Dish(
  'u2709620',
  'Spinach, cooked',
  Values.read(
    'energy:59,protein:3.32,carbs:3.01,sugar:0.48,fibre:1.8,fat:3.68,saturated:0.855,mono:1.074,poly:1.047,omega3:0.253,cholesterol:2,calcium:77,iron:1.2,magnesium:106,phosphorus:47,potassium:524,sodium:264,'
    'zinc:0.48,copper:0.09,selenium:0,vitaminA:344,vitaminC:24.2,vitaminD:0,vitaminE:2.76,vitaminK:552.4,b1:0.078,b2:0.208,b3:0.552,b6:0.251,folate:97,b12:0,choline:22.3,water:88,caffeine:0,alcohol:0',
  ),
  const Measure('cup', 185.0),
);
final _lentils = _Dish(
  'u2707431',
  'Lentil curry',
  Values.read(
    'energy:111,protein:3.68,carbs:12.33,sugar:3.21,fibre:3.4,fat:5.65,saturated:1.288,mono:1.983,poly:1.908,omega3:0.205,cholesterol:0,calcium:25,iron:1.42,magnesium:23,phosphorus:78,potassium:292,sodium:383,'
    'zinc:0.59,copper:0.154,selenium:1.5,vitaminA:37,vitaminC:7.7,vitaminD:0,vitaminE:1.41,vitaminK:8.6,b1:0.07,b2:0.062,b3:0.806,b6:0.131,folate:63,b12:0.01,choline:19.1,water:76.63,caffeine:0,alcohol:0',
  ),
  const Measure('cup', 240.0),
);
final _curd = _Dish(
  'u2705418',
  'Yogurt, whole milk, plain',
  Values.read(
    'energy:78,protein:3.82,carbs:5.57,sugar:4.09,fibre:0,fat:4.48,saturated:2.32,mono:0.874,poly:0.092,omega3:0.027,cholesterol:14,calcium:127,iron:0,magnesium:11,phosphorus:101,potassium:164,sodium:42,zinc:0.43,'
    'copper:0.003,selenium:2.2,vitaminA:48,vitaminC:0.5,vitaminD:1.2,vitaminE:0.06,vitaminK:0.2,b1:0.055,b2:0.243,b3:0.135,b6:0.045,folate:7,b12:0.37,choline:15.2,water:85.3,caffeine:0,alcohol:0',
  ),
  const Measure('cup', 245.0),
);
final _almonds = _Dish(
  'u2707486',
  'Almonds, unroasted',
  Values.read(
    'energy:626,protein:21.45,carbs:20.03,sugar:4.35,fibre:10.8,fat:51.09,saturated:3.78,mono:31.3,poly:11.2,omega3:0.003,cholesterol:0,calcium:254,iron:3.74,magnesium:258,phosphorus:503,potassium:733,sodium:0,'
    'zinc:2.86,copper:0.91,selenium:4.1,vitaminA:0,vitaminC:0,vitaminD:0,vitaminE:25.63,vitaminK:0,b1:0.16,b2:1.138,b3:3.77,b6:0.101,folate:44,b12:0,choline:52.1,water:4.26,caffeine:0,alcohol:0',
  ),
  const Measure('nut', 1.2),
);
final _papaya = _Dish(
  'u2709246',
  'Papaya, raw',
  Values.read(
    'energy:43,protein:0.47,carbs:10.82,sugar:7.82,fibre:1.7,fat:0.26,saturated:0.081,mono:0.072,poly:0.058,omega3:0.047,cholesterol:0,calcium:20,iron:0.25,magnesium:21,phosphorus:10,potassium:182,sodium:8,'
    'zinc:0.08,copper:0.045,selenium:0.6,vitaminA:47,vitaminC:60.9,vitaminD:0,vitaminE:0.3,vitaminK:2.6,b1:0.023,b2:0.027,b3:0.357,b6:0.038,folate:37,b12:0,choline:6.1,water:88.1,caffeine:0,alcohol:0',
  ),
  const Measure('cup', 165.0),
);
final _milk = _Dish(
  'u2705385',
  'Milk, whole',
  Values.read(
    'energy:61,protein:3.27,carbs:4.63,sugar:4.81,fibre:0,fat:3.2,saturated:1.86,mono:0.688,poly:0.108,omega3:0.016,cholesterol:12,calcium:123,iron:0,magnesium:12,phosphorus:101,potassium:150,sodium:38,zinc:0.42,'
    'copper:0.001,selenium:1.9,vitaminA:32,vitaminC:0,vitaminD:1.1,vitaminE:0.05,vitaminK:0.3,b1:0.056,b2:0.138,b3:0.105,b6:0.061,folate:0,b12:0.54,choline:17.8,water:88.1,caffeine:0,alcohol:0',
  ),
  const Measure('cup', 244.0),
);

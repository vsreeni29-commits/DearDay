import 'package:dear_day/app/state.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/day.dart';
import 'package:dear_day/food/rules/food.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/rules/targets.dart';
import 'package:dear_day/food/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

/// Opens the app at the Food page.
Future<App> foodPage(
  WidgetTester tester, {
  Size size = squareTablet,
  DateTime? now,
  double textScale = 1,
  bool samples = false,
  Future<void> Function(AppDatabase db)? prepare,
}) async {
  final app = await startApp(tester, size: size, now: now ?? tuesday(13, 20), textScale: textScale, samples: samples, prepare: prepare);
  await showFood(app);
  return app;
}

Future<void> showFood(App app) async {
  app.container.read(moduleProvider.notifier).open(Module.food);
  await app.settle();
}

final tuesdayDay = Day.of(tuesday(0, 0));
Future<List<Entry>> eatenOn(App app, [Day? day]) async =>
    (await app.tester.runAsync(() => FoodStore(app.db).days(day ?? tuesdayDay, day ?? tuesdayDay)))!;

const poha = Food(
  key: 'opoha',
  name: 'My poha',
  per100: Values({Nutrient.energy: 180, Nutrient.protein: 4, Nutrient.carbs: 30, Nutrient.fat: 5, Nutrient.fibre: 2, Nutrient.iron: 2}),
  measures: [Measure('bowl', 200)],
);

Entry bite(
  String name, {
  Day? day,
  int minute = 8 * 60,
  double grams = 100,
  Values per100 = const Values({
    Nutrient.energy: 200,
    Nutrient.protein: 10,
    Nutrient.carbs: 20,
    Nutrient.fat: 8,
    Nutrient.fibre: 3,
    Nutrient.choline: 40,
  }),
  String? food,
  String? id,
}) => Entry(
  id: id ?? newId(),
  day: (day ?? tuesdayDay).number,
  minute: minute,
  name: name,
  amount: Amount(grams, Measure.gram),
  per100: per100,
  food: food,
);

/// The words in the thing with [key].
Finder inside(String key, Object words) => find.descendant(
  of: find.byKey(ValueKey(key), skipOffstage: false),
  matching: switch (words) {
    // A number and its unit are held together by a space that does not break.
    final String s => find.textContaining(RegExp(RegExp.escape(s).replaceAll(' ', '[ \u00A0]')), skipOffstage: false),
    _ => words as Finder,
  },
  skipOffstage: false,
);

Future<void> withTargets(AppDatabase db, [Map<Nutrient, double> all = const {Nutrient.energy: 2000, Nutrient.protein: 80}]) async {
  for (final MapEntry(key: n, value: v) in all.entries) {
    await FoodStore(db).setTarget(Target(n, tuesdayDay.add(-30), n == Nutrient.energy ? TargetKind.atMost : TargetKind.atLeast, v));
  }
}

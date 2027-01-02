import 'package:dear_day/app/controls.dart';
import 'package:dear_day/app/home.dart';
import 'package:dear_day/app/state.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/day.dart';
import 'package:dear_day/food/rules/food.dart';
import 'package:dear_day/food/rules/needs.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/rules/targets.dart';
import 'package:dear_day/food/store.dart';
import 'package:dear_day/food/ui/photo_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'checks.dart';
import 'harness.dart';
import 'money_checks.dart' show through;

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

/// A number and its unit are held together by a space that does not break.
RegExp _loose(String words) => RegExp(RegExp.escape(words).replaceAll(' ', '[ \u00A0]'));

/// Something that says [words], on any page.
Finder said(String words) => find.textContaining(_loose(words));

/// The words in the thing with [key].
Finder inside(String key, Object words) => find.descendant(
  of: find.byKey(ValueKey(key), skipOffstage: false),
  matching: switch (words) {
    final String s => find.textContaining(_loose(s), skipOffstage: false),
    _ => words as Finder,
  },
  skipOffstage: false,
);

Future<void> withTargets(AppDatabase db, [Map<Nutrient, double> all = const {Nutrient.energy: 2000, Nutrient.protein: 80}]) async {
  for (final MapEntry(key: n, value: v) in all.entries) {
    await FoodStore(db).setTarget(Target(n, tuesdayDay.add(-30), n == Nutrient.energy ? TargetKind.atMost : TargetKind.atLeast, v));
  }
}

/// Nobody real.
Person someone({int ago = 0, int grams = 72000, Aim? aim = Aim.loseFat, int height = 1700, int born = 1992}) =>
    Person(from: tuesdayDay.add(-ago), sex: Sex.man, born: born, height: height, grams: grams, life: Lifestyle.some, aim: aim);

/// Opens every page and form of Food.
void foodLayoutTests(Map<String, Size> sizes) {
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      Future<App> start(WidgetTester tester, {bool samples = true, Future<void> Function(AppDatabase db)? prepare}) =>
          foodPage(tester, size: size, textScale: scale, samples: samples, now: tuesday(21, 50), prepare: prepare);
      Future<void> back(App app) async {
        await app.tester.binding.handlePopRoute();
        await app.settle();
      }

      testWidgets('$name, text x$scale: the page, and before anything was eaten', (tester) async {
        final handle = tester.ensureSemantics();
        await through(await start(tester), find.byType(Home), pages: 12);
        await tester.pumpWidget(const SizedBox());
        await through(await start(tester, samples: false), find.byType(Home), pages: 4);
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: finding a food and how much of it', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester, prepare: (db) => FoodStore(db).saveFood(poha));
        await app.tap('add-food');
        await through(app, find.byType(Panel), pages: 3);
        await app.type('find-food', 'banana');
        await through(app, find.byType(Panel), pages: 2);
        await app.tap(find.byKey(const ValueKey('food-u2709224')));
        await app.tap('all-values');
        await app.type('count', '12.25');
        await through(app, find.byType(Panel).last, pages: 6);
        await app.tap('new-measure');
        await app.type('measure-name', 'the big steel bowl of grandmother');
        await through(app, find.byType(Panel).last, pages: 2);
        await back(app);
        await app.tapText('Add');
        await app.type('find-food', 'nothing like this');
        await through(app, find.byType(Panel).last, pages: 2);
        await app.type('find-food', 'my poha');
        await app.tap(find.byKey(const ValueKey('food-opoha')));
        await through(app, find.byType(Panel).last, pages: 2);
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: a label, the recipes, a target, a nutrient and the weight', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester);
        await app.tap('add-food');
        await app.tap('find-label');
        await app.tapText('Save');
        await app.tap('label-serving');
        await through(app, find.byType(Panel).last, pages: 6);
        await back(app);
        await app.tap('find-recipes');
        await through(app, find.byType(Panel).last, pages: 3);
        await back(app);
        await back(app);
        await app.tap('targets');
        await app.type('target-energy', 'many');
        await app.tapText('Save');
        // Android hangs its handle below the cursor, over the message.
        FocusManager.instance.primaryFocus?.unfocus();
        await app.settle();
        await through(app, find.byType(Panel).last, pages: 4);
        await back(app);
        await app.tap('nutrient-choline');
        await through(app, find.byType(Panel).last, pages: 4);
        await back(app);
        await app.tap('weigh');
        await app.type('weight', '7');
        await app.tapText('Save');
        await check(tester);
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: the goal, its targets, a new weight and the waist', (tester) async {
        final handle = tester.ensureSemantics();
        var app = await start(tester, samples: false);
        await app.tap(find.text('Work out my targets', skipOffstage: false));
        await app.tapText('Save');
        FocusManager.instance.primaryFocus?.unfocus();
        await app.settle();
        await through(app, find.byType(Panel).last, pages: 4);
        await app.tap('sex-woman');
        await app.type('aim-born', '1992');
        await app.type('aim-weight', '82');
        await app.type('aim-height', '170');
        await app.tap('height-feet');
        await app.tap('life-heavy');
        await app.tap('goal-muscleAndVisceral');
        await app.tap('pace-faster');
        FocusManager.instance.primaryFocus?.unfocus();
        await app.settle();
        await through(app, find.byType(Panel).last, pages: 8);
        await app.tapText('Save');
        await app.tap('targets');
        await app.tap('targets-vitamins');
        await app.tap('targets-minerals');
        await through(app, find.byType(Panel).last, pages: 12);
        await tester.pumpWidget(const SizedBox());

        app = await start(
          tester,
          samples: false,
          prepare: (db) async {
            final store = FoodStore(db);
            await store.savePerson(someone(ago: 300, grams: 80000));
            await store.weigh(tuesdayDay, 76000);
            await store.measureWaist(tuesdayDay.add(-20), 921);
            await store.measureWaist(tuesdayDay, 904);
            await store.add([
              bite('Everything', per100: Values({for (final n in Nutrient.values) n: n == Nutrient.sodium ? 2500 : 1.5})),
            ]);
          },
        );
        await app.tap('measure-waist');
        await through(app, find.byType(Home), pages: 12);
        await app.tap('nutrient-selenium');
        await through(app, find.byType(Panel).last, pages: 4);
        await back(app);
        await app.tap('weigh');
        await app.type('waist', '9');
        await app.tapText('Save');
        await check(tester);
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: the camera and a photo', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester);
        await app.tap('camera');
        await check(tester);
        await app.tap('shoot');
        await app.wait(700);
        await through(app, find.byType(PhotoPage), pages: 4);
        await app.tap('guess-Idli');
        await app.tap(find.byKey(const ValueKey('food-u2708346')));
        await app.tapText('Add');
        await app.wait(400);
        await through(app, find.byType(PhotoPage), pages: 4);
        handle.dispose();
      }, variant: platformOf(name));
    }
  }
}

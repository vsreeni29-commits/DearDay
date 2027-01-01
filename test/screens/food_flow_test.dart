import 'dart:ui' show Tristate;

import 'package:dear_day/app/state.dart';
import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/day.dart';
import 'package:dear_day/food/rules/food.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/rules/recipes.dart';
import 'package:dear_day/food/rules/targets.dart';
import 'package:dear_day/food/store.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fixtures/recipe_sheet.dart';
import 'food_checks.dart';
import 'goals_checks.dart' show failToSave;
import 'harness.dart';

void main() {
  testWidgets('a food is found, counted and lands in its part of the day with its values', (tester) async {
    final app = await foodPage(tester);
    expect(find.text('Nothing eaten yet'), findsOneWidget);
    await app.tap('add-food');
    await app.type('find-food', 'banana raw');
    await app.tapText('Banana, raw');
    // What it would bring is there before anything is saved.
    await app.tap('measure-banana');
    await app.type('count', '2');
    expect(inside('bite-values', '244 kcal'), findsOneWidget);
    await app.tapText('Add');
    expect(inside('added', 'Banana, raw'), findsOneWidget, reason: 'the finder stays for the next food');
    await app.tapText('Done');

    final e = (await eatenOn(app)).single;
    expect((e.name, e.minute, e.amount.count, e.grams), ('Banana, raw', 13 * 60 + 20, 2, 252));
    expect(inside('part-food-afternoon', 'Banana, raw'), findsOneWidget);
    expect(inside('calories', '244 kcal eaten'), findsOneWidget);
  });

  testWidgets('several foods in a row, and one taken back at once', (tester) async {
    final app = await foodPage(tester, prepare: (db) => FoodStore(db).saveFood(poha));
    await app.tap('add-morning');
    for (final (words, name) in [('poha', 'My poha'), ('milk whole', 'Milk, whole')]) {
      await app.type('find-food', words);
      await app.tapText(name);
      await app.tapText('Add');
    }
    expect((await eatenOn(app)).map((e) => e.name), ['My poha', 'Milk, whole']);
    await app.tap(inside('added', find.byTooltip('Remove My poha')));
    expect((await eatenOn(app)).map((e) => e.name), ['Milk, whole']);
    await app.tapText('Done');
    expect(inside('part-food-morning', 'Milk, whole'), findsOneWidget);
  });

  testWidgets('what is eaten often is there with one press, as it was the last time', (tester) async {
    final app = await foodPage(
      tester,
      now: tuesday(8, 30),
      prepare: (db) async {
        final store = FoodStore(db);
        await store.saveFood(poha);
        for (var back = 1; back <= 3; back++) {
          await store.add([bite('My poha', day: tuesdayDay.add(-back), grams: 150, food: 'opoha')]);
        }
        await store.add([bite('Dal', day: tuesdayDay.add(-1), minute: 13 * 60)]);
      },
    );
    await app.tap('add-food');
    expect(find.text('Often in the morning'), findsOneWidget);
    await app.tap('again-opoha');
    final e = (await eatenOn(app)).single;
    expect((e.name, e.grams, e.minute), ('My poha', 150, 8 * 60 + 30));
  });

  testWidgets('a part without entries gets a time inside it, and another time can be chosen', (tester) async {
    final app = await foodPage(tester, prepare: (db) => FoodStore(db).saveFood(poha));
    await app.tap('add-night');
    await app.type('find-food', 'poha');
    await app.tapText('My poha');
    expect(find.text('10:00 pm'), findsOneWidget);
    await app.tapText('Add');
    expect((await eatenOn(app)).single.minute, 22 * 60);
  });

  testWidgets('what was eaten can be changed, and deleted and brought back', (tester) async {
    final app = await foodPage(
      tester,
      prepare: (db) async {
        await FoodStore(db).saveFood(poha);
        await FoodStore(db).add([bite('My poha', id: 'one', per100: poha.per100, food: 'opoha')]);
      },
    );
    await app.tap('one');
    await app.tap('measure-bowl');
    await app.type('count', '1 1/2');
    await app.tapText('Save');
    expect(inside('one', '1½ bowls, 300 g'), findsOneWidget);
    expect((await eatenOn(app)).single.values[Nutrient.energy], closeTo(540, 1e-9));

    await app.tap('one');
    await app.tap('remove-entry');
    expect(await eatenOn(app), isEmpty);
    await app.tapText('Undo');
    expect((await eatenOn(app)).single.id, 'one');
  });

  testWidgets('an amount that is none is not saved and says so', (tester) async {
    final app = await foodPage(tester, prepare: (db) => FoodStore(db).saveFood(poha));
    await app.tap('add-food');
    await app.type('find-food', 'poha');
    await app.tapText('My poha');
    await app.type('count', '0');
    await app.tapText('Add');
    expect(find.textContaining('Write how much'), findsOneWidget);
    expect(await eatenOn(app), isEmpty);
  });

  testWidgets('pressed twice it is added once, and nothing is lost when saving fails', (tester) async {
    final app = await foodPage(tester, prepare: (db) => FoodStore(db).saveFood(poha));
    await app.tap('add-food');
    await app.type('find-food', 'poha');
    await app.tapText('My poha');
    final repair = await failToSave(app, 'food_entries');
    await app.tapText('Add');
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    await repair();
    await tester.tap(find.text('Add').last);
    await tester.tap(find.text('Add').last, warnIfMissed: false);
    await app.settle();
    expect(await eatenOn(app), hasLength(1));
  });

  testWidgets('a food of my own can be deleted and brought back, and what was eaten of it stays', (tester) async {
    final app = await foodPage(
      tester,
      prepare: (db) async {
        await FoodStore(db).saveFood(poha);
        await FoodStore(db).add([bite('My poha', id: 'one', per100: poha.per100, food: 'opoha')]);
      },
    );
    Future<bool> there() async => (await app.tester.runAsync(() => FoodStore(app.db).shelf()))!.foods.any((f) => f.key == 'opoha');
    await app.tap('add-food');
    await app.type('find-food', 'my poha');
    await app.tap('food-opoha');
    await app.tap('delete-food');
    expect(await there(), isFalse);
    expect(find.byKey(const ValueKey('food-opoha')), findsNothing);
    expect((await eatenOn(app)).single.name, 'My poha');
    await app.tapText('Undo');
    expect(await there(), isTrue);
    expect(find.byKey(const ValueKey('food-opoha')), findsOneWidget);
  });

  testWidgets('with a screen reader on, the search stays the same field from the first letter on', (tester) async {
    final app = await foodPage(tester);
    await app.tap('add-food');
    List<(int, String)> path() {
      final found = <(int, String)>[];
      for (SemanticsNode? n = tester.getSemantics(find.byKey(const ValueKey('find-food'))); n != null; n = n.parent) {
        final d = n.getSemanticsData();
        found.add((n.id, d.flagsCollection.isTextField ? d.label : ''));
      }
      return found;
    }

    final before = path();
    expect(before.first.$2, 'Name, brand or barcode');
    await app.type('find-food', 'b');
    expect(path(), before);
    await app.type('find-food', '');
    expect(path(), before);
  });

  testWidgets('a screen reader says of everything that can be pressed that it can, and names every field', (tester) async {
    final app = await foodPage(tester, samples: true);
    final silent = <String>{};
    void look(String where) {
      void go(SemanticsNode node) {
        final d = node.getSemanticsData(), f = d.flagsCollection;
        final can = d.hasAction(SemanticsAction.tap), off = f.isEnabled == Tristate.isFalse;
        if (can && !f.isButton && !f.isTextField && d.label != 'Dismiss') silent.add('$where: ${d.label} does not say so');
        if (f.isButton && !can && !off) silent.add('$where: ${d.label} says so and cannot');
        if (f.isTextField && d.label.isEmpty) silent.add('$where: a field without a name, ${d.value}');
        node.visitChildren((child) {
          go(child);
          return true;
        });
      }

      go(tester.getSemantics(find.byType(MaterialApp)));
    }

    look('page');
    await app.tap('add-food');
    look('usual');
    await app.type('find-food', 'banana raw');
    look('found');
    await app.tap('food-u2709224');
    look('amount');
    await app.tapText('Add');
    await app.tapText('Done');
    await app.tap('targets');
    look('targets');
    await tester.binding.handlePopRoute();
    await app.settle();
    await app.tap('nutrient-choline');
    look('choline');
    await tester.binding.handlePopRoute();
    await app.settle();
    await app.tap('weigh');
    look('weight');
    await tester.binding.handlePopRoute();
    await app.settle();
    await app.tap('camera');
    look('camera');
    await app.tap('shoot');
    await app.wait(700);
    look('guesses');
    expect(silent, isEmpty);
  });

  testWidgets('a built-in food cannot be deleted', (tester) async {
    final app = await foodPage(tester);
    await app.tap('add-food');
    await app.type('find-food', 'banana');
    await app.tap('food-u2709224');
    expect(find.byKey(const ValueKey('count')), findsOneWidget);
    expect(find.byKey(const ValueKey('delete-food')), findsNothing);
  });

  testWidgets('a measure of this kitchen is kept for its food', (tester) async {
    final app = await foodPage(tester, prepare: (db) => FoodStore(db).saveFood(poha));
    await app.tap('add-food');
    await app.type('find-food', 'poha');
    await app.tapText('My poha');
    await app.tap('new-measure');
    await app.type('measure-name', 'steel cup');
    await app.type('measure-weight', '140');
    await app.tap('save-measure');
    await app.type('count', '2');
    await app.tapText('Add');
    expect((await eatenOn(app)).single.grams, 280);
    await app.tapText('My poha');
    expect(find.byKey(const ValueKey('measure-steel cup')), findsOneWidget);
    // One that cannot be taken away stays, and the page says so.
    await app.tap('measure-steel cup');
    await tester.runAsync(
      () => app.db.customStatement("CREATE TRIGGER stuck BEFORE DELETE ON food_measures BEGIN SELECT RAISE(ABORT, 'broken'); END"),
    );
    await app.tap('remove-measure');
    expect(find.text('That could not be saved. Try again.'), findsOneWidget);
    await tester.runAsync(() => app.db.customStatement('DROP TRIGGER stuck'));
    await app.tap('remove-measure');
    expect(find.byKey(const ValueKey('measure-steel cup')), findsNothing);
    expect(find.text('That could not be saved. Try again.'), findsNothing);
  });

  group('a label', () {
    testWidgets('of an unknown barcode is typed in once and found from then on', (tester) async {
      final app = await foodPage(tester);
      await app.tap('add-food');
      await app.type('find-food', '8901234567890');
      expect(find.textContaining('not known yet'), findsOneWidget);
      await app.tap('find-label');
      await app.type('label-name', 'Ragi biscuits');
      await app.tap('label-serving');
      await app.type('label-serving-weight', '25');
      await app.type('label-energy', '110');
      await app.type('label-protein', '2');
      await app.tapText('Save');
      // It goes on with how much was eaten.
      await app.tapText('Add');
      await app.type('find-food', '8901234567890');
      expect(find.text('Ragi biscuits'), findsWidgets);
      final e = (await eatenOn(app)).single;
      expect(e.per100[Nutrient.energy], closeTo(440, 1e-9));
      expect(e.per100[Nutrient.iron], isNull);
      expect(e.amount.measure, const Measure('serving', 25));
    });

    testWidgets('that cannot be right is not saved', (tester) async {
      final app = await foodPage(tester);
      await app.tap('add-food');
      await app.tap('find-label');
      await app.tapText('Save');
      expect(find.textContaining('Write a name'), findsOneWidget);
      await app.type('label-name', 'Biscuits');
      await app.tapText('Save');
      expect(find.textContaining('at least one number'), findsOneWidget);
      await app.type('label-energy', '1900');
      await app.tapText('Save');
      expect(find.textContaining('pure fat'), findsWidgets);
      await app.tap('label-kj');
      await app.tapText('Save');
      expect(find.text('Biscuits'), findsWidgets);
      expect(find.byKey(const ValueKey('count')), findsOneWidget);
    });

    testWidgets('wrong digits below the lines are noticed', (tester) async {
      final app = await foodPage(tester);
      await app.tap('add-food');
      await app.type('find-food', '8901234567894');
      expect(find.textContaining('digits do not fit'), findsOneWidget);
    });

    testWidgets('of a built-in product can be corrected, and the past stays', (tester) async {
      final app = await foodPage(tester);
      await app.tap('add-food');
      await app.type('find-food', 'parle-g');
      await app.tap(find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key! as ValueKey).value}'.startsWith('food-p')).first);
      await app.tap('correct-food');
      await app.type('label-energy', '444');
      await app.tapText('Save');
      await app.tapText('Add');
      expect((await eatenOn(app)).single.per100[Nutrient.energy], closeTo(444, 1e-9));
      expect((await eatenOn(app)).single.food, startsWith('o'));
    });
  });

  group('the sums', () {
    testWidgets('say what was not measured, and where a nutrient came from', (tester) async {
      final app = await foodPage(
        tester,
        prepare: (db) => FoodStore(db).add([
          bite('Eggs', id: 'eggs', grams: 200),
          bite('Kanji', per100: const Values({Nutrient.energy: 50, Nutrient.protein: 1})),
        ]),
      );
      expect(inside('nutrient-choline', '80 mg'), findsOneWidget);
      expect(inside('nutrient-choline', '1 food not measured'), findsOneWidget);
      expect(inside('nutrient-selenium', 'Not measured'), findsOneWidget);
      await app.tap('nutrient-choline');
      expect(inside('sources', 'Eggs'), findsOneWidget);
      expect(inside('sources', '100%'), findsOneWidget);
      expect(find.textContaining('Kanji'), findsWidgets);
    });

    testWidgets('are held against targets that count from today on', (tester) async {
      final app = await foodPage(tester, prepare: (db) => FoodStore(db).add([bite('Eggs', grams: 200)]));
      await app.tap('targets');
      await app.type('target-energy', '2000');
      await app.type('target-protein', '80');
      await app.tapText('Save');
      expect(inside('calories', '1,600 kcal left'), findsOneWidget);
      expect(inside('bowl-protein', '60 g to go'), findsOneWidget);
      final all = (await tester.runAsync(() => FoodStore(app.db).targets()))!;
      expect(all.on(tuesdayDay)[Nutrient.energy]!.kind, TargetKind.atMost);
      expect(all.on(tuesdayDay)[Nutrient.protein]!.kind, TargetKind.atLeast);
      expect(all.on(tuesdayDay.add(-1)), isEmpty);

      await app.tap('targets');
      await app.type('target-energy', '');
      await app.tapText('Save');
      expect((await tester.runAsync(() => FoodStore(app.db).targets()))!.on(tuesdayDay).keys, [Nutrient.protein]);
    });

    testWidgets('of a nutrient get a target of its own', (tester) async {
      final app = await foodPage(tester, prepare: (db) => FoodStore(db).add([bite('Eggs', grams: 200)]));
      await app.tap('nutrient-choline');
      await app.tap('set-target');
      await app.type('target-choline', '400');
      await app.tapText('Save');
      expect(inside('nutrient-choline', '320 mg to go'), findsOneWidget);
    });
  });

  group('the weight', () {
    testWidgets('stands above the calories of the same days', (tester) async {
      final app = await foodPage(
        tester,
        prepare: (db) async {
          final store = FoodStore(db);
          for (final (ago, grams, kcal) in const [(40, 72400, 1500.0), (20, 72000, 1700.0), (1, 71800, 1900.0), (0, 71700, 300.0)]) {
            await store.weigh(tuesdayDay.add(-ago), grams);
            await store.add([
              Entry(
                id: 'day-$ago',
                day: tuesdayDay.add(-ago).number,
                minute: 500,
                name: 'Everything of the day',
                amount: const Amount(100, Measure.gram),
                per100: Values({Nutrient.energy: kcal}),
              ),
            ]);
          }
        },
      );
      expect(inside('weight-card', 'A column for each week, with its average for a day.'), findsOneWidget);
      String? told(String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data;
      // The last week is at the right edge. Today is not over and does not count yet.
      final columns = find.byKey(const ValueKey('calories-columns'));
      await tester.ensureVisible(columns);
      await app.settle();
      await tester.tapAt(tester.getRect(columns).centerRight - const Offset(10, 0));
      await app.settle();
      expect(told('calories-words'), 'Wed 23 Dec to Tue 29 Dec: 1,900 kcal a day');
      // Both pictures tell about the same place.
      expect(told('weight-words'), 'Tue 29 Dec: 71.7 kg');
      // The pressed day stays pressed in another span of time.
      // The picture never goes away in between, or the page would jump.
      await tester.tap(find.text('A month'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 1));
        expect(columns, findsOneWidget, reason: 'frame $i');
      }
      await app.settle();
      expect(told('calories-words'), 'Tue 29 Dec: 300 kcal');
    });

    testWidgets('has no empty picture below it when nothing was eaten', (tester) async {
      await foodPage(tester, prepare: (db) => FoodStore(db).weigh(tuesdayDay, 72400));
      expect(find.byKey(const ValueKey('calories-columns')), findsNothing);
    });

    testWidgets('is entered, changed and deleted', (tester) async {
      final app = await foodPage(tester, prepare: (db) => FoodStore(db).weigh(tuesdayDay.add(-3), 72400));
      expect(inside('weight-card', '72.4 kg'), findsWidgets);
      await app.tap('weigh');
      await app.type('weight', '71,9');
      await app.tapText('Save');
      expect(inside('weight-card', '0.5 kg less than on Sat 26 Dec'), findsOneWidget);
      await app.tap('weigh');
      await app.tap('unweigh');
      expect((await tester.runAsync(() => FoodStore(app.db).weights()))!.map((w) => w.grams), [72400]);
    });

    testWidgets('that cannot be one is asked again', (tester) async {
      final app = await foodPage(tester);
      await app.tap('weigh');
      await app.type('weight', '7');
      await app.tapText('Save');
      expect(find.textContaining('Write a weight'), findsOneWidget);
      expect(await tester.runAsync(() => FoodStore(app.db).weights()), isEmpty);
    });
  });

  group('the recipe file', () {
    testWidgets('is read on the device, and its foods can be found', (tester) async {
      final app = await foodPage(tester);
      app.pictures.file = recipeSheet([
        for (final name in ['Made-up porridge', 'Made-up curry'])
          {'food_code': name, 'food_name': name, 'energy_kcal': 90.0, 'carb_g': 8.0, 'protein_g': 1.5, 'fat_g': 1.0},
      ]);
      final there = readRecipes(app.pictures.file!);
      await app.tap('add-food');
      await app.tap('find-recipes');
      await app.tap('choose-recipes');
      await app.wait();
      expect(find.textContaining('${there.length} recipes'), findsWidgets);
      expect((await tester.runAsync(() => FoodStore(app.db).shelf()))!.recipes, there.length);
      await tester.binding.handlePopRoute();
      await app.settle();
      await app.type('find-food', there.first.name);
      expect(find.text(there.first.name), findsWidgets);
    });

    testWidgets('is also reached from Settings, which says how many recipes there are', (tester) async {
      final app = await foodPage(tester);
      await app.tap('rail-Settings');
      await app.tap('settings-recipes');
      expect(find.byKey(const ValueKey('choose-recipes')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await app.settle();
      expect(find.text('No Indian recipes yet.'), findsOneWidget);
      await tester.runAsync(
        () => FoodStore(app.db).importRecipes([
          const Food(key: 'rA1', name: 'Made-up porridge', per100: Values({Nutrient.energy: 90})),
          const Food(key: 'rA2', name: 'Made-up curry', per100: Values({Nutrient.energy: 120})),
        ]),
      );
      await app.settle();
      expect(find.text('2 Indian recipes are on this device.'), findsOneWidget);
    });

    testWidgets('is refused when it is another one', (tester) async {
      final app = await foodPage(tester);
      app.pictures.file = Uint8List.fromList([1, 2, 3, 4, 5]);
      await app.tap('add-food');
      await app.tap('find-recipes');
      await app.tap('choose-recipes');
      await app.wait();
      expect(find.textContaining('not the recipe file'), findsOneWidget);
    });
  });

  testWidgets('another day shows its own foods, and adds to that day', (tester) async {
    final app = await foodPage(
      tester,
      prepare: (db) async {
        await FoodStore(db).saveFood(poha);
        await FoodStore(db).add([bite('Old dal', day: tuesdayDay.add(-1), minute: 780)]);
      },
    );
    expect(find.text('Old dal'), findsNothing);
    app.container.read(placeProvider.notifier).goTo(tuesdayDay.add(-1));
    await app.settle();
    expect(find.text('Old dal'), findsOneWidget);
    await app.tap('add-evening');
    await app.type('find-food', 'poha');
    await app.tapText('My poha');
    await app.tapText('Add');
    expect((await eatenOn(app, tuesdayDay.add(-1))).map((e) => e.name), ['Old dal', 'My poha']);
    expect(await eatenOn(app), isEmpty);
  });
}

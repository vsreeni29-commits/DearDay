import 'package:dear_day/app/state.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/food/rules/needs.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'food_checks.dart';
import 'harness.dart';

Future<void> withPerson(AppDatabase db, [Person? p]) => FoodStore(db).savePerson(p ?? someone());

Future<Persons> personsOf(App app) async => (await app.tester.runAsync(() => FoodStore(app.db).persons()))!;
Future<Iterable<Nutrient>> ownOf(App app) async => (await app.tester.runAsync(() => FoodStore(app.db).targets()))!.on(tuesdayDay).keys;
Future<List<int>> weightsOf(App app) async => [for (final w in (await app.tester.runAsync(() => FoodStore(app.db).weights()))!) w.grams];

/// Fills in everything about the made-up person.
Future<void> fillAim(App app, {String born = '1992', String height = '170', String weight = '72', String goal = 'loseFat'}) async {
  await app.tap('sex-man');
  await app.type('aim-born', born);
  await app.type('aim-weight', weight);
  await app.type('aim-height', height);
  await app.tap('life-some');
  await app.tap('goal-$goal');
}

void main() {
  group('what are you aiming for', () {
    testWidgets('is asked on a page without targets, and the targets follow from the answers', (tester) async {
      final app = await foodPage(tester);
      expect(inside('aim-card', 'What are you aiming for?'), findsOneWidget);
      expect(find.text('Work out my targets'), findsOneWidget, reason: 'one button for it is enough');
      await app.tapText('Work out my targets');
      await fillAim(app);
      // What comes out is there before anything is saved.
      expect(inside('aim-result', 'BMI 24.9'), findsOneWidget);
      expect(inside('aim-result', '53.5 to 66.4 kg'), findsOneWidget);
      expect(inside('aim-result', '1,529 kcal'), findsOneWidget);
      expect(inside('aim-result', '2,447 kcal'), findsOneWidget);
      expect(inside('aim-result', '2,060 kcal'), findsOneWidget);
      expect(inside('aim-result', '115 g'), findsOneWidget);
      await app.tapText('Save');
      expect(find.byKey(const ValueKey('aim-card')), findsNothing);
      expect(inside('calories', '2,060 kcal'), findsOneWidget);
      expect(inside('bowl-protein', '115 g to go'), findsOneWidget);
      expect((await personsOf(app)).all.single, someone());
      expect(await weightsOf(app), [72000], reason: 'the weight of today is not asked for twice');
    });

    testWidgets('can wait, and is not asked again', (tester) async {
      final app = await foodPage(tester);
      await app.tapText('Not now');
      expect(find.byKey(const ValueKey('aim-card')), findsNothing);
      // The way in stays.
      await app.tap('first-targets');
      expect(find.byKey(const ValueKey('aim-born')), findsOneWidget);
    });

    testWidgets('says what is still missing, and saves nothing', (tester) async {
      final app = await foodPage(tester);
      await app.tapText('Work out my targets');
      await app.tapText('Save');
      expect(said('Man or woman?'), findsOneWidget);
      await fillAim(app, born: '19');
      await app.tapText('Save');
      expect(said('Write the year you were born'), findsOneWidget);
      await app.type('aim-born', '1992');
      await app.type('aim-height', '17');
      await app.tapText('Save');
      expect(said('Write your height'), findsOneWidget);
      await app.type('aim-height', '170');
      await app.type('aim-weight', '7');
      await app.tapText('Save');
      expect(said('Write your weight'), findsOneWidget);
      expect((await personsOf(app)).all, isEmpty);
      expect(await weightsOf(app), isEmpty);
    });

    testWidgets('takes the height in feet and inches too', (tester) async {
      final app = await foodPage(tester);
      await app.tapText('Work out my targets');
      await fillAim(app);
      await app.tap('height-feet');
      expect(tester.widget<TextField>(find.byKey(const ValueKey('aim-feet'))).controller!.text, '5');
      expect(tester.widget<TextField>(find.byKey(const ValueKey('aim-inches'))).controller!.text, '7');
      await app.type('aim-inches', '8');
      await app.tapText('Save');
      expect((await personsOf(app)).all.single.height, 1727);
    });

    testWidgets('a height that was only looked at in feet stays as it was', (tester) async {
      final app = await foodPage(tester);
      await app.tapText('Work out my targets');
      await fillAim(app);
      await app.tap('height-feet');
      await app.tap('height-cm');
      await app.tapText('Save');
      expect((await personsOf(app)).all.single.height, 1700);
    });

    testWidgets('each pace says what it means', (tester) async {
      final app = await foodPage(tester);
      await app.tapText('Work out my targets');
      await fillAim(app);
      expect(inside('pace-gentle', '0.2 kg less a week, 2,230 kcal a day'), findsOneWidget);
      expect(inside('pace-steady', '0.35 kg less a week, 2,060 kcal a day'), findsOneWidget);
      expect(inside('pace-faster', '0.5 kg less a week, 1,900 kcal a day'), findsOneWidget);
      await app.tap('pace-faster');
      expect(inside('aim-result', '1,900 kcal'), findsOneWidget);
      await app.tap('goal-bulk');
      expect(inside('pace-steady', '0.2 kg more a week'), findsOneWidget);
      // There is nothing to hurry for someone who keeps the weight.
      await app.tap('goal-keep');
      expect(find.byKey(const ValueKey('pace-steady')), findsNothing);
      await app.tapText('Save');
      expect((await personsOf(app)).all.single.aim, Aim.keep);
    });

    testWidgets('belly fat comes with an honest word', (tester) async {
      final app = await foodPage(tester);
      await app.tapText('Work out my targets');
      await fillAim(app, goal: 'muscleAndBelly');
      expect(said('can choose where fat goes'), findsOneWidget);
    });

    testWidgets('someone below 19, or too light to lose weight, gets a reason instead of numbers', (tester) async {
      final app = await foodPage(tester);
      await app.tapText('Work out my targets');
      await fillAim(app, born: '2010');
      expect(inside('aim-result', 'from 19 on'), findsOneWidget);
      await app.type('aim-born', '1992');
      await app.type('aim-weight', '50');
      expect(inside('aim-result', 'would not be healthy'), findsOneWidget);
      await app.tapText('Save');
      expect((await personsOf(app)).all, isEmpty);
      await app.tap('goal-keep');
      await app.tapText('Save');
      expect((await personsOf(app)).all.single.grams, 50000);
    });

    testWidgets('asks what happens with numbers that were typed in before', (tester) async {
      final app = await foodPage(tester, prepare: withTargets);
      await app.tapText('Work out my targets');
      await fillAim(app);
      await app.tapText('Save');
      await app.tapText('Keep my own numbers');
      expect((await ownOf(app)).toSet(), {Nutrient.energy, Nutrient.protein});
      expect(inside('bowl-protein', '80 g to go'), findsOneWidget);
      expect(inside('nutrient-selenium', '55 mcg'), findsNothing, reason: 'nothing was eaten yet');

      await app.tap('targets');
      await app.tap('aim');
      await app.tapText('Save');
      await app.tapText('Use the worked-out ones');
      expect(await ownOf(app), isEmpty);
      expect(inside('bowl-protein', '115 g to go'), findsOneWidget);
    });

    testWidgets('a question about own numbers that is closed saves nothing', (tester) async {
      final app = await foodPage(tester, prepare: withTargets);
      await app.tapText('Work out my targets');
      await fillAim(app);
      await app.tapText('Save');
      await app.tapText('Cancel');
      expect((await personsOf(app)).all, isEmpty);
      await app.tapText('Save');
      await app.tapText('Keep my own numbers');
      expect((await personsOf(app)).all, hasLength(1));
    });

    testWidgets('knows the last weight and the details of before', (tester) async {
      final app = await foodPage(
        tester,
        prepare: (db) async {
          await withPerson(db, someone(ago: 30, grams: 74000));
          await FoodStore(db).weigh(tuesdayDay.add(-3), 73600);
        },
      );
      await app.tap('targets');
      await app.tap('aim');
      String there(String key) => tester.widget<TextField>(find.byKey(ValueKey(key))).controller!.text;
      expect((there('aim-born'), there('aim-weight'), there('aim-height')), ('1992', '73.6', '170'));
      await app.tap('pace-gentle');
      await app.tapText('Save');
      final all = (await personsOf(app)).all;
      expect(
        [for (final p in all) (p.from, p.grams, p.pace)],
        [(tuesdayDay.add(-30), 74000, Pace.steady), (tuesdayDay, 73600, Pace.gentle)],
        reason: 'earlier days keep what they had',
      );
      expect(await weightsOf(app), [73600], reason: 'no weight is made up for today');
    });
  });

  group('the targets', () {
    testWidgets('stand below the fields, a typed number wins, and it can be taken out again', (tester) async {
      final app = await foodPage(tester, prepare: withPerson);
      await app.tap('targets');
      expect(said('Lose fat'), findsWidgets);
      expect(inside('targets-protein', '115 g'), findsOneWidget);
      expect(
        inside('targets-protein', find.text('115')),
        findsOneWidget,
        reason: 'it stands in the empty field, as long as nothing is typed',
      );
      expect(inside('targets-protein', '1.6 g for each kilogram'), findsOneWidget);
      await app.type('target-protein', '140');
      await app.tapText('Save');
      expect(inside('bowl-protein', '140 g to go'), findsOneWidget);
      expect(await ownOf(app), [Nutrient.protein]);

      await app.tap('targets');
      expect(inside('targets-protein', 'Worked out: 115 g'), findsOneWidget, reason: 'what was worked out stays known');
      await app.type('target-protein', '');
      await app.tapText('Save');
      expect(inside('bowl-protein', '115 g to go'), findsOneWidget);
      expect(await ownOf(app), isEmpty);
    });

    testWidgets('of vitamins and minerals say which table they are from', (tester) async {
      final app = await foodPage(tester, prepare: withPerson);
      await app.tap('targets');
      await app.tap('targets-minerals');
      expect(inside('targets-selenium', '55 mcg'), findsOneWidget);
      expect(inside('targets-selenium', 'American table'), findsOneWidget);
      expect(inside('targets-zinc', 'Indian table'), findsOneWidget);
    });

    testWidgets('can be one\'s own numbers only', (tester) async {
      final app = await foodPage(
        tester,
        prepare: (db) async {
          await withPerson(db, someone(ago: 10));
          await withTargets(db, {Nutrient.protein: 90});
        },
      );
      await app.tap('targets');
      await app.tap('own-only');
      expect(inside('bowl-protein', '90 g to go'), findsOneWidget);
      expect(inside('bowl-fat', 'to go'), findsNothing);
      expect(inside('bowl-fat', 'left'), findsNothing);
      await app.tapText('Undo');
      expect(inside('bowl-fat', 'left'), findsOneWidget);
      expect(find.byKey(const ValueKey('aim-card')), findsNothing);
    });

    testWidgets('count from today on', (tester) async {
      final app = await foodPage(tester, prepare: (db) => withPerson(db, someone(ago: 1)));
      expect(inside('bowl-protein', '115 g to go'), findsOneWidget);
      app.container.read(placeProvider.notifier).goTo(tuesdayDay.add(-2));
      await app.settle();
      expect(inside('bowl-protein', 'to go'), findsNothing);
    });
  });

  group('how much is fulfilled', () {
    Future<void> eaten(AppDatabase db) async {
      await withPerson(db, someone(ago: 20));
      const values = Values({
        Nutrient.energy: 900,
        Nutrient.protein: 50,
        Nutrient.carbs: 100,
        Nutrient.fat: 30,
        Nutrient.fibre: 29,
        Nutrient.selenium: 32,
        Nutrient.iron: 3,
        Nutrient.sodium: 2500,
      });
      await FoodStore(db).add([
        for (final (ago, share) in const [(0, 100.0), (1, 150.0), (2, 50.0)])
          bite('Everything', id: 'e$ago', day: tuesdayDay.add(-ago), grams: share, per100: values),
      ]);
    }

    testWidgets('stands at every nutrient and for the whole day', (tester) async {
      await foodPage(tester, prepare: eaten);
      expect(inside('calories', '43% of 2,060 kcal, 1,160 kcal left'), findsOneWidget);
      expect(inside('bowl-protein', '43%, 65 g to go'), findsOneWidget);
      expect(inside('nutrient-selenium', '58% of 55 mcg, 23 mcg to go'), findsOneWidget);
      expect(inside('nutrient-sodium', '125% of 2,000 mg, 500 mg over'), findsOneWidget);
      expect(inside('nutrient-choline', 'Target 550 mg'), findsOneWidget);
      // Protein, fibre, selenium and iron were measured. Of the calories and the other three there can be too much.
      expect(inside('day-stands', '1 of 4 targets reached'), findsOneWidget);
      expect(inside('day-stands', 'Furthest behind: iron 15%, protein 43%, selenium 58%'), findsOneWidget);
      expect(inside('day-stands', 'Over the limit: sodium'), findsOneWidget);
    });

    testWidgets('is explained on the page of a nutrient, with the usual day', (tester) async {
      final app = await foodPage(tester, prepare: eaten);
      await app.tap('nutrient-selenium');
      expect(said('American table (NIH)'), findsOneWidget);
      expect(said('On an average day: 32 mcg, 58% of it. From the 2 days before with entries.'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await app.settle();
      await app.tap('nutrient-cholesterol');
      expect(said('The tables give no number for it'), findsOneWidget);
    });

    testWidgets('warns of what is too much for years', (tester) async {
      final app = await foodPage(
        tester,
        prepare: (db) => FoodStore(db).add([
          bite('Brazil nuts', per100: const Values({Nutrient.selenium: 1900})),
        ]),
      );
      await app.tap('nutrient-selenium');
      expect(said('More than 400 mcg every day'), findsOneWidget);
    });
  });

  group('a new weight', () {
    Future<void> lighter(AppDatabase db) async {
      await withPerson(db, someone(ago: 40, grams: 80000));
      await FoodStore(db).weigh(tuesdayDay, 76000);
    }

    testWidgets('shows old and new targets side by side, and changes nothing by itself', (tester) async {
      final app = await foodPage(tester, prepare: lighter);
      expect(inside('new-targets', 'You weigh 76.0 kg now'), findsOneWidget);
      expect(inside('new-targets', '2,190 kcal'), findsOneWidget);
      expect(inside('new-targets', '2,130 kcal'), findsOneWidget);
      expect(inside('calories', '2,190 kcal'), findsOneWidget);
      await app.tapText('Use the new ones');
      expect(find.byKey(const ValueKey('new-targets')), findsNothing);
      expect(inside('calories', '2,130 kcal'), findsOneWidget);
      expect([for (final p in (await personsOf(app)).all) p.grams], [80000, 76000]);
    });

    testWidgets('can leave the targets as they are', (tester) async {
      final app = await foodPage(tester, prepare: lighter);
      await app.tapText('Keep the old ones');
      expect(find.byKey(const ValueKey('new-targets')), findsNothing);
      expect(inside('calories', '2,190 kcal'), findsOneWidget);
      // It asks again when the weight has changed as much once more.
      await app.tap('weigh');
      await app.type('weight', '72');
      await app.tapText('Save');
      expect(inside('new-targets', 'You weigh 72.0 kg now'), findsOneWidget);
    });

    testWidgets('that makes the goal unhealthy asks for another one', (tester) async {
      final app = await foodPage(
        tester,
        prepare: (db) async {
          await withPerson(db, someone(ago: 40, grams: 54000));
          await FoodStore(db).weigh(tuesdayDay, 53000);
        },
      );
      expect(inside('new-targets', 'would not be healthy'), findsOneWidget);
      await app.tapText('Choose another goal');
      expect(find.byKey(const ValueKey('goal-keep')), findsOneWidget);
    });
  });

  group('the waist', () {
    testWidgets('has its own curve next to the weight', (tester) async {
      final app = await foodPage(
        tester,
        prepare: (db) async {
          await withPerson(db, someone(ago: 40));
          await FoodStore(db).weigh(tuesdayDay.add(-5), 72000);
          await FoodStore(db).measureWaist(tuesdayDay.add(-20), 920);
        },
      );
      expect(inside('weight-card', 'BMI 24.9'), findsOneWidget);
      await app.tap('measure-waist');
      expect(inside('weight-card', '92.0 cm'), findsWidgets);
      await app.tap('weigh');
      await app.type('waist', '90,5');
      await app.tapText('Save');
      expect(inside('weight-card', '1.5 cm less than on Wed 9 Dec'), findsOneWidget);
      expect(inside('weight-card', 'Half your height is 85 cm'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Curve of 2 waists, from 92\.0 cm')), findsOneWidget);
      await app.tap('weigh');
      await app.tap('unweigh');
      expect((await tester.runAsync(() => FoodStore(app.db).waists()))!.map((w) => w.mm), [920]);
    });

    testWidgets('that cannot be one is asked again', (tester) async {
      final app = await foodPage(tester);
      await app.tap('measure-waist');
      await app.tap('weigh');
      await app.type('waist', '9');
      await app.tapText('Save');
      expect(said('Write the waist in centimetres'), findsOneWidget);
    });
  });
}

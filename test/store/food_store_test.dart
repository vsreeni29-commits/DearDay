import 'dart:typed_data';

import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/day.dart';
import 'package:dear_day/food/rules/food.dart';
import 'package:dear_day/food/rules/needs.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/rules/targets.dart';
import 'package:dear_day/food/rules/weight.dart';
import 'package:dear_day/food/store.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const monday = Day(20000);
const idli = Food(
  key: 'u2708346',
  name: 'Idli',
  per100: Values({Nutrient.energy: 128, Nutrient.choline: 21.7, Nutrient.b12: 0}),
  measures: [Measure('item', 38)],
);

Entry eaten(String id, {Day day = monday, int minute = 490, double count = 3, String? photo}) => Entry(
  id: id,
  day: day.number,
  minute: minute,
  name: idli.name,
  amount: Amount(count, idli.measures.first),
  per100: idli.per100,
  food: idli.key,
  photo: photo,
);

void main() {
  late AppDatabase db;
  late FoodStore store;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = FoodStore(db);
  });
  tearDown(() => db.close());

  Future<List<Entry>> on(Day day) => store.days(day, day);

  test('an entry comes back as it was, in the order of the day', () async {
    await store.add([eaten('b', minute: 1500), eaten('a')]);
    final day = await on(monday);
    expect([for (final e in day) e.id], ['a', 'b']);
    final a = day.first;
    expect(
      (a.day, a.minute, a.name, a.amount, a.per100, a.food, a.photo, a.ml),
      (monday.number, 490, 'Idli', const Amount(3, Measure('item', 38)), idli.per100, 'u2708346', null, false),
    );
    expect(await on(monday.add(1)), isEmpty);
    expect(await store.days(monday.add(-3), monday.add(3)), hasLength(2));
  });

  test('a changed entry keeps its place and its id', () async {
    await store.add([eaten('a')]);
    await store.change(eaten('a', count: 2, minute: 800));
    expect((await on(monday)).single.amount.count, 2);
    expect((await on(monday)).single.minute, 800);
  });

  test('foods from one photo share it, and it goes with the last of them', () async {
    final picture = Uint8List.fromList([1, 2, 3]);
    await store.add([eaten('a'), eaten('b'), eaten('c')], photo: picture);
    final id = (await on(monday)).first.photo!;
    expect((await on(monday)).every((e) => e.photo == id), isTrue);
    expect(await store.photo(id), picture);

    final first = await store.remove(['a']);
    expect(await store.photo(id), picture);
    final rest = await store.remove(['b', 'c']);
    expect(await store.photo(id), isNull);

    await store.putBack(rest);
    await store.putBack(first);
    expect([for (final e in await on(monday)) (e.id, e.photo)], unorderedEquals([('a', id), ('b', id), ('c', id)]));
    expect(await store.photo(id), picture);

    await store.removePhoto(id);
    expect([for (final e in await on(monday)) e.photo], [null, null, null]);
    expect(await store.photo(id), isNull);
  });

  test('an own food can be found by its barcode, changed and deleted, and what was eaten stays', () async {
    const biscuit = Food(
      key: 'obiscuit',
      name: 'Sample biscuit',
      brand: 'Sample brand',
      per100: Values({Nutrient.energy: 480, Nutrient.sodium: 300}),
      measures: [Measure('serving', 30), Measure('packet', 120)],
      barcode: '8901058000290',
    );
    await store.saveFood(biscuit);
    final f = (await store.shelf()).foods.single;
    expect(
      (f.key, f.name, f.brand, f.per100, f.barcode, f.ml, f.source),
      ('obiscuit', 'Sample biscuit', 'Sample brand', biscuit.per100, '8901058000290', false, FoodSource.own),
    );
    expect(f.measures, biscuit.measures);

    await store.add([eaten('x')]);
    await store.saveFood(const Food(key: 'obiscuit', name: 'Sample biscuit, new', per100: Values({Nutrient.energy: 500}), ml: true));
    final changed = (await store.shelf()).foods.single;
    expect((changed.name, changed.brand, changed.barcode, changed.ml, changed.measures.length), ('Sample biscuit, new', '', null, true, 0));
    await store.removeFood('obiscuit');
    expect((await store.shelf()).foods, isEmpty);
    expect(await on(monday), hasLength(1));
  });

  test('an own measure is kept for its food, and a new weight takes the place of the old one', () async {
    await store.saveMeasure('iA015', const Measure('cup', 160));
    await store.saveMeasure('iA015', const Measure('cup', 155));
    await store.saveMeasure('iA015', const Measure('ladle', 60));
    expect((await store.shelf()).measures, {
      'iA015': [const Measure('cup', 155), const Measure('ladle', 60)],
    });
    await store.removeMeasure('iA015', 'cup');
    expect((await store.shelf()).measures['iA015'], [const Measure('ladle', 60)]);
  });

  test('recipes are brought in once, however often the file is opened', () async {
    Food recipe(String code, double energy) =>
        Food(key: 'r$code', name: 'Sample $code', per100: Values({Nutrient.energy: energy}), measures: const [Measure('bowl', 180)]);
    await store.saveFood(const Food(key: 'omine', name: 'Mine', per100: Values({Nutrient.energy: 1})));
    await store.importRecipes([recipe('A', 100), recipe('B', 200)]);
    await store.importRecipes([recipe('B', 250), recipe('C', 300)]);
    final shelf = await store.shelf();
    expect({for (final f in shelf.foods) f.key: f.per100[Nutrient.energy]}, {'omine': 1, 'rB': 250, 'rC': 300});
    expect(shelf.recipes, 2);
    expect(shelf.byKey('rB')!.measures, const [Measure('bowl', 180)]);
    await store.removeRecipes();
    expect([for (final f in (await store.shelf()).foods) f.key], ['omine']);
  });

  test('targets count from their day, and another one on the same day takes its place', () async {
    await store.setTarget(const Target(Nutrient.protein, monday, TargetKind.atLeast, 90));
    await store.setTarget(const Target(Nutrient.protein, monday, TargetKind.atLeast, 95));
    await store.setTarget(Target(Nutrient.protein, monday.add(7), TargetKind.atMost, 120));
    await store.setTarget(Target(Nutrient.protein, monday.add(9), TargetKind.atLeast, null));
    final all = await store.targets();
    expect(all.all, hasLength(3));
    expect(all.on(monday)[Nutrient.protein]!.amount, 95);
    expect(all.on(monday.add(8))[Nutrient.protein]!.kind, TargetKind.atMost);
    expect(all.on(monday.add(9)), isEmpty);
  });

  test('there is one weight a day', () async {
    await store.weigh(monday.add(1), 72000);
    await store.weigh(monday, 73000);
    await store.weigh(monday.add(1), 72500);
    final all = await store.weights();
    expect([for (final w in all) (w.day, w.grams)], [(monday, 73000), (monday.add(1), 72500)]);
    await store.unweigh(monday);
    expect(await store.weights(), hasLength(1));
  });

  test('there is one waist a day', () async {
    await store.measureWaist(monday.add(1), 845);
    await store.measureWaist(monday, 850);
    await store.measureWaist(monday.add(1), 840);
    expect(await store.waists(), [Waisted(monday, 850), Waisted(monday.add(1), 840)]);
    await store.unmeasureWaist(monday);
    expect(await store.waists(), hasLength(1));
  });

  group('the details of the person', () {
    const person = Person(from: monday, sex: Sex.woman, born: 1990, height: 1580, grams: 60000, life: Lifestyle.some, aim: Aim.loseFat);

    test('are kept from a day on, and typed in again on the same day they take the place of the first', () async {
      await store.savePerson(person);
      await store.savePerson(person.copyWith(aim: Aim.cut, pace: Pace.faster));
      await store.savePerson(person.copyWith(from: monday.add(9), grams: 58000));
      final all = (await store.persons()).all;
      expect(all, [person.copyWith(aim: Aim.cut, pace: Pace.faster), person.copyWith(from: monday.add(9), grams: 58000)]);
    });

    test('a no to new targets is remembered, and new details forget it', () async {
      await store.savePerson(person);
      await store.decline(person, 57000, monday.add(20));
      expect((await store.persons()).all.single.declined, (57000, monday.add(20)));
      await store.savePerson(person.copyWith(grams: 57000));
      expect((await store.persons()).all.single.declined, isNull);
    });

    test("without a goal the details stay, and the app works out nothing", () async {
      const none = Person(from: monday, sex: Sex.woman, born: 1990, height: 1580, grams: 60000, life: Lifestyle.some, aim: null);
      await store.savePerson(none);
      expect((await store.persons()).all.single, none);
    });

    test('with new details the targets typed in before can go, from that day on', () async {
      await store.setTargets([
        const Target(Nutrient.protein, monday, TargetKind.atLeast, 90),
        const Target(Nutrient.energy, monday, TargetKind.atMost, 2000),
      ]);
      await store.savePerson(person.copyWith(from: monday.add(3)), without: {Nutrient.protein, Nutrient.energy});
      final own = await store.targets(), persons = await store.persons();
      expect(targetsOn(monday.add(2), own, persons)[Nutrient.protein]!.amount, 90);
      expect(targetsOn(monday.add(3), own, persons)[Nutrient.protein]!.why, isNotNull);
    });
  });

  test('the calories of many days are read alone, and they are the same', () async {
    await store.add([
      eaten('a'),
      eaten('b', minute: 800, count: 1.5),
      eaten('c', day: monday.add(1)),
      eaten('later', day: monday.add(2)),
      Entry(
        id: 'd',
        day: monday.number,
        minute: 900,
        name: 'No calories on its label',
        amount: const Amount(50, Measure.gram),
        per100: const Values({Nutrient.protein: 4}),
      ),
      Entry(
        id: 'e',
        day: monday.number,
        minute: 910,
        name: 'Nothing but calories',
        amount: const Amount(50, Measure.gram),
        per100: const Values({Nutrient.energy: 310.5}),
      ),
    ]);
    final light = await store.calories(monday, monday.add(1)), full = await store.days(monday, monday.add(1));
    expect(light.map((e) => e.day), full.map((e) => e.day));
    expect(light.map((e) => e.values[Nutrient.energy]), full.map((e) => e.values[Nutrient.energy]));
    expect(light.expand((e) => e.values.known).toSet(), {Nutrient.energy});
  });

  test('a page hears about a change', () async {
    final seen = <int>[];
    final listening = store.watchDays(monday, monday).listen((e) => seen.add(e.length));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await store.add([eaten('a')]);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await store.remove(['a']);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await listening.cancel();
    expect(seen, [0, 1, 0]);
  });
}

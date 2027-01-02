import 'package:drift/drift.dart';

import '../core/day_time.dart';
import '../core/db/database.dart';
import 'rules/amount.dart';
import 'rules/day.dart';
import 'rules/food.dart';
import 'rules/needs.dart';
import 'rules/nutrients.dart';
import 'rules/targets.dart';
import 'rules/weight.dart';

/// The owner's own foods, the imported recipes and the measures of this kitchen.
class Shelf {
  const Shelf({this.foods = const [], this.measures = const {}});
  final List<Food> foods;

  /// By the key of the food.
  final Map<String, List<Measure>> measures;

  int get recipes => foods.where((f) => f.source == FoodSource.recipe).length;
  Food? byKey(String key) => foods.where((f) => f.key == key).firstOrNull;
  Food? byBarcode(String code) => foods.where((f) => f.barcode == code).firstOrNull;
}

/// What was taken away, so that it can be put back.
typedef Removed = ({List<FoodEntryRow> entries, List<FoodPhotoRow> photos});

/// The only code that touches the tables for food.
class FoodStore {
  FoodStore(this.db);
  final AppDatabase db;

  Stream<List<Entry>> watchDays(Day from, Day until) => db.onChange({db.foodEntries}).asyncMap((_) => days(from, until));
  Stream<List<Entry>> watchCalories(Day from, Day until) => db.onChange({db.foodEntries}).asyncMap((_) => calories(from, until));
  Stream<bool> watchAny() => db
      .customSelect(
        'SELECT EXISTS(SELECT 1 FROM food_entries) OR EXISTS(SELECT 1 FROM weights) AS found',
        readsFrom: {db.foodEntries, db.weights},
      )
      .watchSingle()
      .map((r) => r.read<bool>('found'));
  Stream<Shelf> watchShelf() => db.onChange({db.ownFoods, db.foodMeasures}).asyncMap((_) => shelf());
  Stream<Targets> watchTargets() => db.onChange({db.foodTargets}).asyncMap((_) => targets());
  Stream<List<Weighed>> watchWeights() => db.onChange({db.weights}).asyncMap((_) => weights());
  Stream<List<Waisted>> watchWaists() => db.onChange({db.waists}).asyncMap((_) => waists());
  Stream<Persons> watchPersons() => db.onChange({db.bodies}).asyncMap((_) => persons());

  /// What was eaten from one day to another with nothing but its calories, for the pictures of many months. Calories are written
  /// first (`Values.write`), so the rest need not be read.
  Future<List<Entry>> calories(Day from, Day until) async {
    final rows = await db
        .customSelect(
          'SELECT day, minute, count * weight AS grams, '
          "CASE instr(per100, ',') WHEN 0 THEN per100 ELSE substr(per100, 1, instr(per100, ',') - 1) END AS first "
          'FROM food_entries WHERE day BETWEEN ? AND ? ORDER BY day, minute, rowid',
          variables: [Variable(from.number), Variable(until.number)],
          readsFrom: {db.foodEntries},
        )
        .get();
    return [
      for (final r in rows)
        Entry(
          id: '',
          day: r.read('day'),
          minute: r.read('minute'),
          name: '',
          amount: Amount(r.read('grams'), Measure.gram),
          per100: Values({Nutrient.energy: ?Values.read(r.read('first'))[Nutrient.energy]}),
        ),
    ];
  }

  /// Everything eaten from one day to another, both included, in its order.
  Future<List<Entry>> days(Day from, Day until) async {
    final rows =
        await (db.select(db.foodEntries)
              ..where((t) => t.day.isBetweenValues(from.number, until.number))
              ..orderBy([(t) => OrderingTerm.asc(t.day), (t) => OrderingTerm.asc(t.minute), (t) => OrderingTerm.asc(t.rowId)]))
            .get();
    return [
      for (final r in rows)
        Entry(
          id: r.id,
          day: r.day,
          minute: r.minute,
          name: r.name,
          amount: Amount(r.count, Measure(r.measure, r.weight)),
          per100: Values.read(r.per100),
          ml: r.ml,
          food: r.food,
          photo: r.photo,
        ),
    ];
  }

  static FoodEntriesCompanion _row(Entry e, String? photo) => FoodEntriesCompanion(
    day: Value(e.day),
    minute: Value(e.minute),
    name: Value(e.name),
    count: Value(e.amount.count),
    measure: Value(e.amount.measure.name),
    weight: Value(e.amount.measure.weight),
    ml: Value(e.ml),
    per100: Value(e.per100.write()),
    food: Value(e.food),
    photo: Value(photo),
    updatedAt: Value(DateTime.now()),
  );

  /// With a [photo] all of them are on that one. Returns its number, for what is added to it later.
  Future<String?> add(List<Entry> entries, {Uint8List? photo}) => db.transaction(() async {
    final picture = photo == null ? null : newId();
    if (photo != null) await db.into(db.foodPhotos).insert(FoodPhotosCompanion.insert(id: Value(picture!), picture: photo));
    for (final e in entries) {
      await db.into(db.foodEntries).insert(_row(e, picture ?? e.photo).copyWith(id: Value(e.id)));
    }
    return picture;
  });

  Future<void> change(Entry e) => (db.update(db.foodEntries)..where((t) => t.id.equals(e.id))).write(_row(e, e.photo));

  Future<Removed> remove(List<String> ids) => db.transaction(() async {
    final entries = await (db.select(db.foodEntries)..where((t) => t.id.isIn(ids))).get();
    await (db.delete(db.foodEntries)..where((t) => t.id.isIn(ids))).go();
    final photos = <FoodPhotoRow>[];
    for (final id in {for (final e in entries) ?e.photo}) {
      final left = await (db.select(db.foodEntries)..where((t) => t.photo.equals(id))).get();
      if (left.isNotEmpty) continue;
      photos.addAll(await (db.select(db.foodPhotos)..where((t) => t.id.equals(id))).get());
      await (db.delete(db.foodPhotos)..where((t) => t.id.equals(id))).go();
    }
    return (entries: entries, photos: photos);
  });

  Future<void> putBack(Removed what) => db.transaction(() async {
    for (final p in what.photos) {
      await db.into(db.foodPhotos).insert(p, mode: InsertMode.insertOrIgnore);
    }
    for (final e in what.entries) {
      await db.into(db.foodEntries).insert(e, mode: InsertMode.insertOrIgnore);
    }
  });

  Future<Uint8List?> photo(String id) async => (await (db.select(db.foodPhotos)..where((t) => t.id.equals(id))).getSingleOrNull())?.picture;

  /// Takes the photo away. What was eaten stays.
  Future<void> removePhoto(String id) => db.transaction(() async {
    await (db.delete(db.foodPhotos)..where((t) => t.id.equals(id))).go();
    db.markTablesUpdated({db.foodEntries});
  });

  Future<Shelf> shelf() => db.transaction(() async {
    final foods = await (db.select(db.ownFoods)..orderBy([(t) => OrderingTerm.asc(t.rowId)])).get(), measures = <String, List<Measure>>{};
    for (final m in await (db.select(db.foodMeasures)..orderBy([(t) => OrderingTerm.asc(t.rowId)])).get()) {
      (measures[m.food] ??= []).add(Measure(m.name, m.weight));
    }
    return Shelf(
      measures: measures,
      foods: [
        for (final r in foods)
          Food(
            key: r.code == null ? 'o${r.id}' : 'r${r.code}',
            name: r.name,
            brand: r.brand,
            per100: Values.read(r.per100),
            measures: [
              for (final line in r.measures.split('\n'))
                if (line.lastIndexOf('=') case final at when at > 0) Measure(line.substring(0, at), double.parse(line.substring(at + 1))),
            ],
            barcode: r.barcode,
            ml: r.ml,
          ),
      ],
    );
  });

  static OwnFoodsCompanion _food(Food f) => OwnFoodsCompanion(
    name: Value(f.name),
    brand: Value(f.brand),
    ml: Value(f.ml),
    per100: Value(f.per100.write()),
    measures: Value([for (final m in f.measures) '${m.name.replaceAll('\n', ' ')}=${m.weight}'].join('\n')),
    barcode: Value(f.barcode),
    updatedAt: Value(DateTime.now()),
  );

  /// Saves a food of the owner. Its key is an "o" and its id.
  Future<void> saveFood(Food f) => db.transaction(() async {
    final id = f.key.substring(1), row = _food(f);
    final found = await (db.update(db.ownFoods)..where((t) => t.id.equals(id))).write(row);
    if (found == 0) await db.into(db.ownFoods).insert(row.copyWith(id: Value(id)));
  });

  Future<void> removeFood(String key) => (db.delete(db.ownFoods)..where((t) => t.id.equals(key.substring(1)))).go();

  /// The recipes of a file take the place of those of an earlier one.
  Future<void> importRecipes(List<Food> recipes) => db.transaction(() async {
    await removeRecipes();
    await db.batch((b) => b.insertAll(db.ownFoods, [for (final f in recipes) _food(f).copyWith(code: Value(f.key.substring(1)))]));
  });
  Future<void> removeRecipes() => (db.delete(db.ownFoods)..where((t) => t.code.isNotNull())).go();

  Future<void> saveMeasure(String food, Measure measure) => db
      .into(db.foodMeasures)
      .insert(
        FoodMeasuresCompanion.insert(food: food, name: measure.name, weight: measure.weight),
        onConflict: DoUpdate(
          (_) => FoodMeasuresCompanion(weight: Value(measure.weight), updatedAt: Value(DateTime.now())),
          target: [db.foodMeasures.food, db.foodMeasures.name],
        ),
      );
  Future<void> removeMeasure(String food, String name) =>
      (db.delete(db.foodMeasures)..where((t) => t.food.equals(food) & t.name.equals(name))).go();

  Future<Targets> targets() async => Targets([
    for (final r in await db.select(db.foodTargets).get())
      if ((Nutrient.values.asNameMap()[r.nutrient], TargetKind.values.asNameMap()[r.kind]) case (final nutrient?, final kind?))
        Target(nutrient, Day(r.fromDay), kind, r.amount),
  ]);

  Future<void> setTarget(Target t) => db
      .into(db.foodTargets)
      .insert(
        FoodTargetsCompanion.insert(nutrient: t.nutrient.name, fromDay: t.from.number, kind: t.kind.name, amount: Value(t.amount)),
        onConflict: DoUpdate(
          (_) => FoodTargetsCompanion(kind: Value(t.kind.name), amount: Value(t.amount), updatedAt: Value(DateTime.now())),
          target: [db.foodTargets.nutrient, db.foodTargets.fromDay],
        ),
      );

  Future<void> setTargets(List<Target> all) => db.transaction(() async {
    for (final t in all) {
      await setTarget(t);
    }
  });

  Future<List<Weighed>> weights() async => [
    for (final r in await (db.select(db.weights)..orderBy([(t) => OrderingTerm.asc(t.day)])).get()) Weighed(r.id, Day(r.day), r.grams),
  ];

  Future<void> weigh(Day day, int grams) => db
      .into(db.weights)
      .insert(
        WeightsCompanion.insert(day: day.number, grams: grams),
        onConflict: DoUpdate(
          (_) => WeightsCompanion(grams: Value(grams), updatedAt: Value(DateTime.now())),
          target: [db.weights.day],
        ),
      );
  Future<void> unweigh(Day day) => (db.delete(db.weights)..where((t) => t.day.equals(day.number))).go();

  Future<List<Waisted>> waists() async => [
    for (final r in await (db.select(db.waists)..orderBy([(t) => OrderingTerm.asc(t.day)])).get()) Waisted(Day(r.day), r.width),
  ];

  Future<void> measureWaist(Day day, int mm) => db
      .into(db.waists)
      .insert(
        WaistsCompanion.insert(day: day.number, width: mm),
        onConflict: DoUpdate(
          (_) => WaistsCompanion(width: Value(mm), updatedAt: Value(DateTime.now())),
          target: [db.waists.day],
        ),
      );
  Future<void> unmeasureWaist(Day day) => (db.delete(db.waists)..where((t) => t.day.equals(day.number))).go();

  Future<Persons> persons() async => Persons([
    for (final r in await db.select(db.bodies).get())
      if ((Sex.values.asNameMap()[r.sex], Lifestyle.values.asNameMap()[r.life]) case (final sex?, final life?))
        Person(
          from: Day(r.fromDay),
          sex: sex,
          born: r.born,
          height: r.height,
          grams: r.grams,
          life: life,
          aim: Aim.values.asNameMap()[r.aim],
          pace: Pace.values.asNameMap()[r.pace] ?? Pace.steady,
          declined: switch ((r.declinedGrams, r.declinedDay)) {
            (final grams?, final day?) => (grams, Day(day)),
            _ => null,
          },
        ),
  ]);

  /// Saves the details from their day on. The owner's own targets for [without] make way for the worked-out ones from that day on.
  Future<void> savePerson(Person p, {Set<Nutrient> without = const {}}) => db.transaction(() async {
    final row = BodiesCompanion(
      sex: Value(p.sex.name),
      born: Value(p.born),
      height: Value(p.height),
      grams: Value(p.grams),
      life: Value(p.life.name),
      aim: Value(p.aim?.name),
      pace: Value(p.pace.name),
      declinedGrams: Value(p.declined?.$1),
      declinedDay: Value(p.declined?.$2.number),
      updatedAt: Value(DateTime.now()),
    );
    final found = await (db.update(db.bodies)..where((t) => t.fromDay.equals(p.from.number))).write(row);
    if (found == 0) await db.into(db.bodies).insert(row.copyWith(fromDay: Value(p.from.number)));
    for (final n in without) {
      await setTarget(Target(n, p.from, TargetKind.atLeast, null));
    }
  });

  /// Remembers that the targets for this weight and day were not wanted.
  Future<void> decline(Person p, int grams, Day day) => (db.update(db.bodies)..where((t) => t.fromDay.equals(p.from.number))).write(
    BodiesCompanion(declinedGrams: Value(grams), declinedDay: Value(day.number), updatedAt: Value(DateTime.now())),
  );
}

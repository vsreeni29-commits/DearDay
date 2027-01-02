import 'dart:math';

import 'package:drift/drift.dart';

part 'database.g.dart';

final _random = Random.secure();

/// A random version 4 UUID.
String newId() {
  final b = [for (var i = 0; i < 16; i++) _random.nextInt(256)];
  b[6] = b[6] & 0x0f | 0x40;
  b[8] = b[8] & 0x3f | 0x80;
  final h = b.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}

/// Every record has a permanent ID and edit times.
mixin Record on Table {
  TextColumn get id => text().clientDefault(newId)();
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();

  @override
  Set<Column> get primaryKey => {id};
}

// Dates are day numbers. Times are minutes from midnight of the date in the row.

mixin Content on Table {
  TextColumn get name => text()();
  TextColumn get emoji => text()();
  IntColumn get colour => integer()();
  IntColumn get start => integer()();
  IntColumn get length => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();
  IntColumn get lead => integer().nullable()();
}

mixin Marked on Table {
  /// 0 open, 1 done, 2 skipped.
  IntColumn get mark => integer().withDefault(const Constant(0))();
  IntColumn get actualStart => integer().nullable()();
  IntColumn get actualLength => integer().nullable()();
}

@DataClassName('ActivityRow')
@TableIndex(name: 'activities_day', columns: {#day})
class Activities extends Table with Record, Content, Marked {
  IntColumn get day => integer()();
}

@DataClassName('RoutineRow')
class Routines extends Table with Record {
  TextColumn get name => text()();
  TextColumn get emoji => text()();
}

@DataClassName('SpanRow')
class RoutineSpans extends Table with Record {
  TextColumn get routineId => text().references(Routines, #id, onDelete: KeyAction.cascade)();
  IntColumn get fromDay => integer()();
  IntColumn get untilDay => integer().nullable()();
  IntColumn get weekdays => integer()();
}

@DataClassName('ItemRow')
class RoutineItems extends Table with Record, Content {
  TextColumn get seriesId => text()();
  TextColumn get routineId => text().references(Routines, #id, onDelete: KeyAction.cascade)();
  IntColumn get fromDay => integer().nullable()();
  IntColumn get untilDay => integer().nullable()();
}

/// Null content means "as in the routine".
@DataClassName('ItemDayRow')
@TableIndex(name: 'item_days_day', columns: {#day})
class ItemDays extends Table with Record, Marked {
  TextColumn get seriesId => text()();
  IntColumn get day => integer()();
  BoolColumn get cancelled => boolean().withDefault(const Constant(false))();
  TextColumn get name => text().nullable()();
  TextColumn get emoji => text().nullable()();
  IntColumn get colour => integer().nullable()();
  IntColumn get start => integer().nullable()();
  IntColumn get length => integer().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get lead => integer().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {seriesId, day},
  ];
}

@DataClassName('TakeoverRow')
class Takeovers extends Table with Record {
  TextColumn get winner => text().references(Routines, #id, onDelete: KeyAction.cascade)();
  TextColumn get loser => text().references(Routines, #id, onDelete: KeyAction.cascade)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {winner, loser},
  ];
}

/// Something to do on a day, with three guesses of how long it takes, in minutes.
@DataClassName('TaskRow')
@TableIndex(name: 'tasks_day', columns: {#day})
class Tasks extends Table with Record {
  IntColumn get day => integer()();

  /// Its place in the day's list. The first is the most important.
  IntColumn get position => integer()();
  TextColumn get name => text()();
  TextColumn get emoji => text()();
  IntColumn get colour => integer()();
  IntColumn get optimistic => integer()();
  IntColumn get likely => integer()();
  IntColumn get pessimistic => integer()();

  /// Its own start. Empty when it follows directly after the one before it.
  IntColumn get at => integer().nullable()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get doneAt => integer().nullable()();
  IntColumn get realLength => integer().nullable()();

  /// Where a finished task stays after the rest of the day was planned again.
  IntColumn get heldFrom => integer().nullable()();
  IntColumn get heldLength => integer().nullable()();

  /// Unfinished, and left on its day on purpose.
  BoolColumn get left => boolean().withDefault(const Constant(false))();
}

/// How one day's tasks are planned.
@DataClassName('PlanDayRow')
class PlanDays extends Table with Record {
  IntColumn get day => integer().unique()();
  IntColumn get start => integer()();
  IntColumn get pause => integer().withDefault(const Constant(0))();
  BoolColumn get around => boolean().withDefault(const Constant(true))();
  BoolColumn get fill => boolean().withDefault(const Constant(false))();
}

/// What was written about a stretch of a day.
@DataClassName('ReflectionRow')
@TableIndex(name: 'reflections_day', columns: {#day})
class Reflections extends Table with Record {
  IntColumn get day => integer()();
  IntColumn get start => integer()();
  IntColumn get finish => integer()();
  TextColumn get body => text().withDefault(const Constant(''))();
  TextColumn get mood => text().nullable()();

  /// Emoji with a space between them.
  TextColumn get reactions => text().withDefault(const Constant(''))();

  /// How wide the paper is, in its own units.
  RealColumn get paper => real()();
}

/// One line of ink on a reflection.
@DataClassName('StrokeRow')
@TableIndex(name: 'strokes_reflection', columns: {#reflectionId})
class Strokes extends Table with Record {
  TextColumn get reflectionId => text().references(Reflections, #id, onDelete: KeyAction.cascade)();

  /// Its place in the pile. Later strokes lie on earlier ones.
  IntColumn get z => integer()();
  IntColumn get colour => integer()();
  RealColumn get width => real()();

  /// Packed by `pack` in `lib/reflect/rules/ink.dart`.
  BlobColumn get points => blob()();
}

/// One thing that happened to the money. Balances are not kept anywhere, they are always added up from these.
@DataClassName('MoneyRow')
@TableIndex(name: 'money_entries_day', columns: {#day})
class MoneyEntries extends Table with Record {
  /// The calendar date.
  IntColumn get day => integer()();
  IntColumn get minute => integer().nullable()();

  /// The names in `lib/money/rules/ledger.dart`.
  TextColumn get kind => text()();
  TextColumn get side => text()();

  /// In paise, never below zero.
  IntColumn get amount => integer()();
  TextColumn get category => text()();
  TextColumn get title => text()();

  /// The repeat that entered it, which may be gone by now.
  TextColumn get repeat => text().nullable()();

  /// The goal it went to or came back from, which may be gone too.
  TextColumn get goal => text().nullable()();
}

/// A salary, an EMI, a subscription.
@DataClassName('MoneyRepeatRow')
class MoneyRepeats extends Table with Record {
  TextColumn get title => text()();
  TextColumn get category => text()();
  TextColumn get kind => text()();
  TextColumn get side => text()();
  IntColumn get amount => integer()();
  IntColumn get dayOfMonth => integer()();

  /// Every how many months, counted from [month].
  IntColumn get every => integer()();
  IntColumn get month => integer()();
  IntColumn get since => integer()();
  IntColumn get until => integer().nullable()();
  BoolColumn get varies => boolean()();

  /// How much comes on the last day, when it is another amount.
  IntColumn get last => integer().nullable()();
}

/// The months of a repeat that are settled, so nothing can enter itself twice.
@DataClassName('MoneyDueRow')
class MoneyDues extends Table with Record {
  TextColumn get repeatId => text().references(MoneyRepeats, #id, onDelete: KeyAction.cascade)();
  IntColumn get period => integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {repeatId, period},
  ];
}

/// Something to save for, or a loan to pay back. How far it is and when it is reached are always worked out anew.
@DataClassName('GoalRow')
class Goals extends Table with Record {
  /// Its place in the owner's list. The first is the most important.
  IntColumn get position => integer()();
  TextColumn get name => text()();
  TextColumn get emoji => text()();
  IntColumn get colour => integer()();

  /// "saving" or "loan".
  TextColumn get kind => text()();

  /// The day [start] was true: what was kept elsewhere, or what was owed. Amounts are in paise.
  IntColumn get fromDay => integer()();
  IntColumn get start => integer()();

  /// What it takes: the amount to save, or what was owed at first.
  IntColumn get whole => integer()();

  /// Interest a year, in thousandths of a percent.
  IntColumn get rate => integer()();

  /// The amount saved each month, or the EMI, and what is paid on top of the EMI.
  IntColumn get monthly => integer()();
  IntColumn get extra => integer()();

  /// The month it is wished for.
  IntColumn get wished => integer().nullable()();

  /// Whether the money is kept outside the bank account.
  BoolColumn get elsewhere => boolean()();

  /// For a loan the day its EMI is due. The repeat in Money that pays it, or that goes to a saving goal by itself.
  IntColumn get dueDay => integer().nullable()();
  TextColumn get repeat => text().nullable()();

  /// For a loan: how the money on top of the EMI gets to it, the interest a year on what is saved for it, and the month from which
  /// on that can be paid in. The names of the first are in `lib/goals/rules/goal.dart`. Empty means every month at once.
  TextColumn get payBy => text().nullable()();
  IntColumn get potRate => integer().nullable()();
  IntColumn get later => integer().nullable()();

  /// The day it was put away.
  IntColumn get closed => integer().nullable()();
}

/// Money set aside for a goal inside the bank account, or taken back when it is below zero.
@DataClassName('GoalMoveRow')
class GoalMoves extends Table with Record {
  TextColumn get goalId => text().references(Goals, #id, onDelete: KeyAction.cascade)();
  IntColumn get day => integer()();
  IntColumn get amount => integer()();
}

/// The months whose question was answered, so nothing is asked twice.
@DataClassName('GoalMonthRow')
class GoalMonths extends Table with Record {
  TextColumn get goalId => text().references(Goals, #id, onDelete: KeyAction.cascade)();
  IntColumn get period => integer()();

  /// How much money of reached goals was in the question. Below zero, it left some to others.
  IntColumn get free => integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {goalId, period},
  ];
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();

  @override
  Set<Column> get primaryKey => {key};
}

/// Something that was eaten. It keeps its own copy of the food's values, so a changed or deleted food never changes a past day.
@DataClassName('FoodEntryRow')
@TableIndex(name: 'food_entries_day', columns: {#day})
class FoodEntries extends Table with Record {
  IntColumn get day => integer()();
  IntColumn get minute => integer()();
  TextColumn get name => text()();

  /// "1.5" of a measure that is called "cup" and weighs 200 g. With [ml] it is 200 ml.
  RealColumn get count => real()();
  TextColumn get measure => text()();
  RealColumn get weight => real()();
  BoolColumn get ml => boolean()();

  /// For 100 g or 100 ml, written by `Values.write` in `lib/food/rules/nutrients.dart`.
  TextColumn get per100 => text()();

  /// The key of its food, which may be gone by now.
  TextColumn get food => text().nullable()();
  TextColumn get photo => text().nullable().references(FoodPhotos, #id, onDelete: KeyAction.setNull)();
}

/// A small copy of a photo. Several entries can be on one.
@DataClassName('FoodPhotoRow')
class FoodPhotos extends Table with Record {
  BlobColumn get picture => blob()();
}

/// A food the owner typed in, or a recipe from the file the owner imported.
@DataClassName('OwnFoodRow')
class OwnFoods extends Table with Record {
  TextColumn get name => text()();
  TextColumn get brand => text()();
  BoolColumn get ml => boolean()();
  TextColumn get per100 => text()();

  /// "serving=30" on lines of their own.
  TextColumn get measures => text()();
  TextColumn get barcode => text().nullable()();

  /// The recipe's code in its file. Empty for the owner's own.
  TextColumn get code => text().nullable().unique()();
}

/// What a cup or a ladle of a food weighs in this kitchen.
@DataClassName('FoodMeasureRow')
class FoodMeasures extends Table with Record {
  TextColumn get food => text()();
  TextColumn get name => text()();
  RealColumn get weight => real()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {food, name},
  ];
}

/// How much the owner wants of a nutrient from a day on. Without an amount it has no target from then on.
@DataClassName('FoodTargetRow')
class FoodTargets extends Table with Record {
  TextColumn get nutrient => text()();
  IntColumn get fromDay => integer()();

  /// The names in `lib/food/rules/targets.dart`.
  TextColumn get kind => text()();
  RealColumn get amount => real().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {nutrient, fromDay},
  ];
}

/// The body weight of a day, in grams.
@DataClassName('WeightRow')
class Weights extends Table with Record {
  IntColumn get day => integer().unique()();
  IntColumn get grams => integer()();
}

/// What the targets are worked out from, from a day on. The names are those in `lib/food/rules/needs.dart`.
@DataClassName('BodyRow')
class Bodies extends Table with Record {
  IntColumn get fromDay => integer().unique()();
  TextColumn get sex => text()();

  /// A year, millimetres and grams.
  IntColumn get born => integer()();
  IntColumn get height => integer()();
  IntColumn get grams => integer()();
  TextColumn get life => text()();

  /// Empty when nothing is to be worked out.
  TextColumn get aim => text().nullable()();
  TextColumn get pace => text()();

  /// A weight and a day whose new targets were not wanted.
  IntColumn get declinedGrams => integer().nullable()();
  IntColumn get declinedDay => integer().nullable()();
}

/// The waist of a day, in millimetres.
@DataClassName('WaistRow')
class Waists extends Table with Record {
  IntColumn get day => integer().unique()();
  IntColumn get width => integer()();
}

@DriftDatabase(
  tables: [
    Activities, Routines, RoutineSpans, RoutineItems, ItemDays, Takeovers, Settings, Tasks, PlanDays, Reflections, Strokes, //
    MoneyEntries, MoneyRepeats, MoneyDues, Goals, GoalMoves, GoalMonths, //
    FoodPhotos, FoodEntries, OwnFoods, FoodMeasures, FoodTargets, Weights, Bodies, Waists,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Raise this with every table change, and add a tested step to [migration].
  static const version = 9;

  @override
  int get schemaVersion => version;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Each step can run again, in case the device lost power in the middle of one.
    onUpgrade: (m, from, to) async {
      // Version 2, Step 2: only new tables. Everything from Step 1 stays as it is.
      if (from < 2) {
        await m.createTable(tasks);
        await customStatement('DROP INDEX IF EXISTS tasks_day');
        await m.create(tasksDay);
        await m.createTable(planDays);
      }
      // Version 3: a task can have its own start.
      if (from < 3) await m.alterTable(TableMigration(tasks, newColumns: [tasks.at]));
      // Version 4, Step 3: only new tables.
      if (from < 4) {
        await m.createTable(reflections);
        await customStatement('DROP INDEX IF EXISTS reflections_day');
        await m.create(reflectionsDay);
        await m.createTable(strokes);
        await customStatement('DROP INDEX IF EXISTS strokes_reflection');
        await m.create(strokesReflection);
      }
      // Version 5, Step 4: only new tables.
      if (from < 5) {
        await m.createTable(moneyEntries);
        await customStatement('DROP INDEX IF EXISTS money_entries_day');
        await m.create(moneyEntriesDay);
        await m.createTable(moneyRepeats);
        await m.createTable(moneyDues);
      }
      // Version 6, Step 5: new tables, and an empty column in two tables of money.
      if (from < 6) {
        await m.alterTable(TableMigration(moneyEntries, newColumns: [moneyEntries.goal]));
        await m.alterTable(TableMigration(moneyRepeats, newColumns: [moneyRepeats.last]));
        await m.createTable(goals);
        await m.createTable(goalMoves);
        await m.createTable(goalMonths);
      }
      // Version 7, the corrections to Step 5: three empty columns.
      if (from < 7) await m.alterTable(TableMigration(goals, newColumns: [goals.payBy, goals.potRate, goals.later]));
      // Version 8, Step 6: only new tables.
      if (from < 8) {
        for (final t in <TableInfo>[foodPhotos, foodEntries, ownFoods, foodMeasures, foodTargets, weights]) {
          await m.createTable(t);
        }
        await customStatement('DROP INDEX IF EXISTS food_entries_day');
        await m.create(foodEntriesDay);
      }
      // Version 9, the corrections to Step 6: two new tables, and the vitamin B6 of Indian fish and eggs in what was eaten.
      if (from < 9) {
        await m.createTable(bodies);
        await m.createTable(waists);
        await _rightVitaminB6();
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// The Indian food tables came with mcg of it under mg for all fish and shellfish, and with 25 times too much for two eggs.
  /// Right values stay below 1.1 mg, so this can run again.
  Future<void> _rightVitaminB6() async {
    final amount = RegExp(r'(^|,)b6:([\d.]+)');
    for (final r in await customSelect("SELECT id, per100 FROM food_entries WHERE food LIKE 'i%' AND per100 LIKE '%b6:%'").get()) {
      final was = r.read<String>('per100');
      final now = was.replaceFirstMapped(amount, (m) {
        final mg = double.parse(m[2]!);
        if (mg > 40) return '${m[1]}b6:${double.parse((mg / 1000).toStringAsFixed(6))}';
        return mg > 4 ? '' : m[0]!;
      });
      if (now != was) await customStatement('UPDATE food_entries SET per100 = ? WHERE id = ?', [now, r.read<String>('id')]);
    }
  }

  /// Speaks up at the start and after every change to [tables].
  ///
  /// The text names the tables because Drift shares one stream between queries with the same text,
  /// whatever tables they read. Two parts of the app would then only hear about one part's changes.
  Stream<void> onChange(Set<TableInfo> tables) =>
      customSelect("SELECT '${[for (final t in tables) t.actualTableName].join(' ')}'", readsFrom: tables).watch();
}

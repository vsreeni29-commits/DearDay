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

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Activities, Routines, RoutineSpans, RoutineItems, ItemDays, Takeovers, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Raise this with every table change, and add a tested step to [migration].
  static const version = 1;

  @override
  int get schemaVersion => version;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );
}

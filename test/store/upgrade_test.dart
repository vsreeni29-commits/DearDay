import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/day.dart' as meals;
import 'package:dear_day/food/rules/needs.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/store.dart';
import 'package:dear_day/goals/rules/goal.dart';
import 'package:dear_day/goals/store.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/store.dart';
import 'package:dear_day/reflect/rules/reflection.dart';
import 'package:dear_day/reflect/rules/span.dart';
import 'package:dear_day/reflect/store.dart';
import 'package:dear_day/time/rules/plan.dart';
import 'package:dear_day/time/store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// The database that an older [version] of the app made, taken from a backup file that is never changed.
File made(int version, Directory dir) {
  final zip = ZipDecoder().decodeBytes(File('test/fixtures/backup_v$version.dearday').readAsBytesSync());
  return File('${dir.path}/dear_day.sqlite')..writeAsBytesSync(zip.findFile('data.sqlite')!.content);
}

T look<T>(File file, T Function(Database db) read) {
  final db = sqlite3.open(file.path);
  try {
    return read(db);
  } finally {
    db.close();
  }
}

Map<String, List<Map<String, Object?>>> rows(Database db, Iterable<String> tables) => {
  for (final t in tables)
    t: [
      for (final r in db.select('SELECT * FROM "$t" ORDER BY 1')) {...r},
    ],
};
List<String> tables(Database db) => [
  for (final r in db.select("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'")) r['name'] as String,
];

/// Every table and index, as it was made.
Set<String> shape(Database db) => {
  for (final r in db.select('SELECT name, sql FROM sqlite_master WHERE sql IS NOT NULL')) '${r['name']}: ${r['sql']}',
};

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('upgrade'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> open(File file, [Future<void> Function(AppDatabase db)? use]) async {
    final db = AppDatabase(NativeDatabase(file));
    await db.customSelect('SELECT 1').get();
    await use?.call(db);
    await db.close();
  }

  for (final version in [1, 2, 3, 4, 5, 6, 7, 8]) {
    test('updating from version $version keeps every entry and ends like a new installation', () async {
      final file = made(version, dir);
      final old = look(file, tables), was = look(file, (db) => rows(db, old));
      expect(look(file, (db) => db.userVersion), version);
      expect(was['activities'], isNotEmpty);
      expect(was['routine_items'], isNotEmpty);
      if (version > 1) expect(was['tasks'], hasLength(version == 2 ? 3 : 4));

      await open(file);
      expect(look(file, (db) => db.userVersion), AppDatabase.version);
      final now = look(file, (db) => rows(db, old));
      for (final t in now['tasks'] ?? const <Map<String, Object?>>[]) {
        if (version < 3) expect(t.remove('at'), isNull);
      }
      for (final t in now['money_entries'] ?? const <Map<String, Object?>>[]) {
        if (version < 6) expect((t.containsKey('goal'), t.remove('goal')), (true, null));
      }
      for (final t in now['money_repeats'] ?? const <Map<String, Object?>>[]) {
        if (version < 6) expect((t.containsKey('last'), t.remove('last')), (true, null));
      }
      for (final t in now['goals'] ?? const <Map<String, Object?>>[]) {
        for (final column in ['pay_by', 'pot_rate', 'later']) {
          if (version < 7) expect((t.containsKey(column), t.remove(column)), (true, null));
        }
      }
      if (version == 6) expect([now['goals']!.length, now['goal_moves']!.length, now['goal_months']!.length], [3, 1, 1]);
      if (version == 5) expect([now['money_entries']!.length, now['money_repeats']!.length, now['money_dues']!.length], [2, 2, 1]);
      expect(now, was);
      final fresh = File('${dir.path}/fresh.sqlite');
      await open(fresh);
      expect(look(file, shape), look(fresh, shape));

      await open(
        file,
        (db) => TimeStore(db).add(const Day(1), (name: 'A', emoji: '⭐', colour: 0, guess: const Guess(1, 2, 3)), start: 540),
      );
      expect(look(file, (db) => rows(db, ['tasks']))['tasks'], hasLength(const [1, 4, 5, 5, 5, 5, 5, 5][version - 1]));
      await open(file, (db) => ReflectionStore(db).save(const Reflection(id: 'r', day: Day(1), span: Span(1, 2), text: 'A')));
      expect(look(file, (db) => rows(db, ['reflections']))['reflections'], hasLength(version < 4 ? 1 : 3));
      await open(file, (db) => MoneyStore(db).save(const Entry(id: 'm', day: Day(1), kind: Kind.spent, amount: 100)));
      expect(look(file, (db) => rows(db, ['money_entries']))['money_entries'], hasLength(const [1, 1, 1, 1, 3, 4, 5, 5][version - 1]));
      const goal = Saving(id: 'g', name: 'Car', emoji: '🚗', from: Day(1), monthly: 100, target: 1000);
      await open(file, (db) async {
        await GoalStore(db).save(goal);
        await GoalStore(db).put(goal, 100, const Day(1));
      });
      expect(look(file, (db) => rows(db, ['goal_moves']))['goal_moves'], hasLength(const [1, 1, 1, 1, 1, 2, 2, 2][version - 1]));
      const meal = meals.Entry(id: 'f', day: 1, minute: 480, name: 'Idli', amount: Amount(3, Measure('item', 38)), per100: Values.none);
      await open(file, (db) => FoodStore(db).add([meal], photo: Uint8List(3)));
      expect(
        look(
          file,
          (db) => [
            for (final t in rows(db, ['food_entries', 'food_photos', 'food_targets', 'weights']).values) t.length,
          ],
        ),
        version < 8 ? [1, 1, 0, 0] : [4, 2, 1, 1],
      );
      await open(file, (db) async {
        final store = FoodStore(db);
        await store.savePerson(
          const Person(from: Day(1), sex: Sex.man, born: 1990, height: 1700, grams: 65000, life: Lifestyle.some, aim: Aim.keep),
        );
        await store.measureWaist(const Day(1), 840);
      });
      expect(look(file, (db) => rows(db, ['bodies', 'waists'])).values, everyElement(hasLength(1)));
    });
  }

  test('vitamin B6 that an Indian fish had 1,000 times too much of is put right in what was eaten', () async {
    final file = made(8, dir);
    look(file, (db) {
      db.execute('DELETE FROM food_entries');
      for (final (id, food, values) in const [
        ('a', "'iN001'", 'energy:97,b3:2.1,b6:240,folate:12'),
        ('b', "'iM001'", 'energy:160,b6:4.36'),
        ('c', "'iA001'", 'energy:350,b6:0.41'),
        ('d', "'u1'", 'energy:10,b6:240'),
        ('e', 'NULL', 'energy:10,b6:55'),
        ('f', "'iP001'", 'b6:61'),
      ]) {
        db.execute(
          'INSERT INTO food_entries (id, created_at, updated_at, day, minute, name, count, measure, weight, ml, per100, food) '
          "VALUES ('$id', 5, 5, 1, 1, 'x', 1, 'g', 1, 0, '$values', $food)",
        );
      }
    });
    for (var again = 0; again < 2; again++) {
      await open(file);
      expect(look(file, (db) => {for (final r in db.select('SELECT id, per100 FROM food_entries')) r['id']: r['per100']}), {
        'a': 'energy:97,b3:2.1,b6:0.24,folate:12',
        'b': 'energy:160',
        'c': 'energy:350,b6:0.41',
        'd': 'energy:10,b6:240',
        'e': 'energy:10,b6:55',
        'f': 'b6:0.061',
      });
      look(file, (db) => db.userVersion = 8);
    }
  });

  test('a plan from version 2 looks the same after the update', () async {
    final file = made(2, dir);
    await open(file, (db) async {
      final day = await TimeStore(db).read(Day.ymd(2027, 1, 4));
      final plan = layOut(tasks: day.tasks, setup: day.setup!, limit: 1740);
      expect([for (final s in plan.slots) '${s.task.name} ${s.from}'], ['Sample one 570', 'Sample two 610', 'Sample three 650']);
    });
  });

  test('entries of money keep the order in which they were saved', () async {
    final file = made(5, dir);
    look(file, (db) {
      db.execute('DELETE FROM money_entries');
      for (final id in ['z', 'a', 'm', 'b']) {
        db.execute(
          "INSERT INTO money_entries (id, created_at, updated_at, day, kind, side, amount, category, title) "
          "VALUES ('$id', 5, 5, 1, 'spent', 'debit', 100, 'food', '')",
        );
      }
    });
    await open(file, (db) async => expect([for (final e in (await MoneyStore(db).read()).entries) e.id], ['b', 'm', 'a', 'z']));
  });

  test('an update that was cut off in the middle can be finished later', () async {
    final fresh = File('${dir.path}/fresh.sqlite');
    await open(fresh);
    for (final version in [1, 2, 3, 4, 5, 6, 7, 8]) {
      final file = made(version, dir);
      await open(file);
      look(file, (db) => db.userVersion = version);
      await open(file);
      expect(look(file, shape), look(fresh, shape));
      expect(look(file, (db) => rows(db, ['tasks']))['tasks'], hasLength(const [0, 3, 4, 4, 4, 4, 4, 4][version - 1]));
    }
    final file = made(1, dir);
    await open(file);
    look(file, (db) => db.execute('DROP TABLE plan_days; DROP INDEX tasks_day; PRAGMA user_version = 1'));
    await open(file);
    expect(look(file, shape), look(fresh, shape));
  });
}

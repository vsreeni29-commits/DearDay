import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:dear_day/activity/rules/model.dart';
import 'package:dear_day/activity/rules/schedule.dart';
import 'package:dear_day/activity/store.dart';
import 'package:dear_day/core/backup.dart';
import 'package:dear_day/core/backup_rules.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/core/settings.dart';
import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/day.dart' as meals;
import 'package:dear_day/food/rules/food.dart';
import 'package:dear_day/food/rules/needs.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/rules/targets.dart';
import 'package:dear_day/food/rules/weight.dart';
import 'package:dear_day/food/store.dart';
import 'package:dear_day/goals/rules/goal.dart';
import 'package:dear_day/goals/store.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart' as money;
import 'package:dear_day/money/store.dart';
import 'package:dear_day/reflect/rules/ink.dart';
import 'package:dear_day/reflect/rules/reflection.dart';
import 'package:dear_day/reflect/rules/span.dart';
import 'package:dear_day/reflect/store.dart';
import 'package:dear_day/time/rules/day_plan.dart' hide Entry;
import 'package:dear_day/time/rules/plan.dart';
import 'package:dear_day/time/store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final mon = Day.ymd(2027, 1, 4);

Details act(String name) => Details(name: name, emoji: '🌻', colour: 2, start: 600, length: 30, note: "It's ₹ and 😀");

class Device {
  Device() : dir = Directory.systemTemp.createTempSync("dear day's") {
    db = AppDatabase(NativeDatabase(File('${dir.path}/live.sqlite')));
    backup = BackupService(db, dir);
    store = ActivityStore(db);
    addTearDown(() async {
      await db.close();
      dir.deleteSync(recursive: true);
    });
  }
  final Directory dir;
  late final AppDatabase db;
  late final BackupService backup;
  late final ActivityStore store;

  Future<List<String>> names() async => [
    for (final o in Schedule(await store.read(mon, mon.add(7)), DayParts.standard).between(mon, mon.add(7)))
      '${o.anchor} ${o.details.name} ${o.mark.name} ${o.details.note}',
  ];

  /// Every row of every table except the last backup date.
  Future<String> everything() async => jsonEncode({
    for (final t in db.allTables)
      t.actualTableName: [
        for (final r in await db.customSelect('SELECT * FROM ${t.actualTableName} ORDER BY 1').get())
          if (r.data['key'] != SettingsStore.lastBackup) r.data,
      ],
  });
}

Future<void> fill(Device d, String name) async {
  await d.store.addOneOff(mon, act('$name one-off'));
  final id = await d.store.createRoutine(
    name: name,
    emoji: '🔁',
    repeat: Repeat(from: mon, until: mon.add(2), weekdays: 127),
    items: [act('$name daily')],
  );
  final day = Schedule(await d.store.read(mon, mon), DayParts.standard).on(mon);
  await d.store.mark(day.firstWhere((o) => o.repeats), Mark.done);
  final other = await d.store.createRoutine(
    name: '$name 2',
    emoji: '',
    repeat: Repeat(from: mon, weekdays: 1),
  );
  await d.store.setTakeover(winner: id, loser: other, on: true);
  final time = TimeStore(d.db);
  for (final n in ['one', 'two', 'three']) {
    await time.add(mon, (name: '$name $n', emoji: '📌', colour: 1, guess: const Guess(20, 30, 70)), start: 555);
  }
  await time.tick((await time.read(mon)).tasks.first, done: true, minute: 600);
  await time.setUp(mon, const PlanDay(start: 570, pause: 5, fill: true));
  // Two tasks of the next day, one of them with its own start.
  final tue = mon.add(1);
  await time.add(tue, (name: '$name four', emoji: '📌', colour: 1, guess: const Guess(20, 30, 70)), start: 540);
  final four = (await time.read(tue)).tasks.single;
  await time.arrange(DayPlan(day: tue, tasks: [four.startingAt(900)], setup: const PlanDay(start: 540), limit: 1740));
  final reflect = ReflectionStore(d.db);
  await reflect.save(
    Reflection(
      id: newId(),
      day: mon,
      span: const Span(840, 960),
      text: "$name wrote this.\n\nIt's ₹ and 😀",
      mood: '😊',
      reactions: const ['💪', '🌿'],
      paper: 990,
      strokes: [
        for (var i = 0; i < 3; i++)
          Stroke(
            id: newId(),
            z: i,
            colour: i,
            width: 3,
            spots: [for (var k = 0; k < 20; k++) (x: 100.0 + k * 3, y: 200.0 + i * 40 + k % 5, p: k / 255)],
          ),
      ],
    ),
  );
  await reflect.save(Reflection(id: newId(), day: mon, span: const Span(1380, 1500), text: '$name, late'));
  final book = MoneyStore(d.db);
  await book.saveAccounts(Accounts(from: mon, bank: 5000050, owed: 120000, limit: 10000000, dueDay: 31));
  await book.saveCategories([...standardCategories, const Category('own', '🐶', 'Dog')]);
  await book.save(
    Entry(id: newId(), day: mon, minute: 780, kind: Kind.spent, amount: 25050, side: Side.card, category: 'own', title: '$name food, ₹'),
  );
  final month = money.monthOf(mon);
  await book.saveRepeat(
    money.Repeat(
      id: newId(),
      title: '$name salary',
      category: 'salary',
      kind: Kind.income,
      amount: 8500000,
      dayOfMonth: 31,
      month: month,
      since: mon,
    ),
  );
  await book.enterDue(mon.add(30));
  await book.saveRepeat(
    money.Repeat(
      id: newId(),
      title: '$name electricity',
      category: 'bills',
      kind: Kind.spent,
      amount: 90000,
      dayOfMonth: 5,
      month: month,
      since: mon,
      varies: true,
    ),
  );
  final goals = GoalStore(d.db), loan = newId();
  final car = Saving(
    id: newId(),
    name: '$name car',
    emoji: '🚗',
    colour: 2,
    from: mon,
    start: 5000,
    target: 60000000,
    monthly: 1250000,
    elsewhere: true,
    rate: 6500,
  );
  await goals.setDay(2);
  await goals.save(car);
  await goals.save(
    Loan(
      id: newId(),
      name: '$name loan',
      emoji: '🏦',
      from: mon,
      start: 4000000,
      whole: 5000000,
      monthly: 1500000,
      extra: 10000,
      rate: 8500,
      dueDay: 5,
      repeat: loan,
    ),
    emi: money.Repeat(
      id: loan,
      title: '$name loan',
      category: 'loans',
      kind: Kind.spent,
      amount: 1500000,
      dayOfMonth: 5,
      month: month + 1,
      since: mon.add(20),
    ),
  );
  final trip = Saving(id: newId(), name: '$name trip', emoji: '🏖️', from: mon, target: 100000, monthly: 0, by: month + 5);
  await goals.save(trip);
  await goals.put(trip, 70000, mon);
  await goals.answer((goal: car, month: month + 1, amount: 1250000, free: 0), 1000000, askDay: 2);
  // An RD that goes to a goal by itself, and one that is saved for a loan.
  final rd = newId();
  await book.saveRepeat(
    money.Repeat(
      id: rd,
      title: '$name RD',
      category: 'bills',
      kind: Kind.spent,
      amount: 200000,
      dayOfMonth: 10,
      month: month + 1,
      since: mon.add(20),
    ),
  );
  await goals.save(
    Saving(id: newId(), name: '$name fund', emoji: '🪴', from: mon, target: 2400000, monthly: 0, elsewhere: true, repeat: rd),
  );
  final bike = Loan(
    id: newId(),
    name: '$name bike',
    emoji: '🏍️',
    from: mon,
    start: 6000000,
    whole: 6000000,
    monthly: 300000,
    extra: 200000,
    payBy: PayBy.year,
    potRate: 6500,
    by: month + 14,
    later: month + 13,
    dueDay: 7,
  );
  await goals.save(bike);
  await goals.answer((goal: bike, month: month + 1, amount: 200000, free: 0), 200000, askDay: 2);
  await goals.setEveryday(1800000);
  final food = FoodStore(d.db);
  meals.Entry ate(String what, int minute, {String? food}) => meals.Entry(
    id: newId(),
    day: mon.number,
    minute: minute,
    name: '$name $what, ₹',
    amount: const Amount(1.5, Measure('cup', 160)),
    per100: const Values({Nutrient.energy: 128.5, Nutrient.choline: 21.7, Nutrient.b12: 0}),
    food: food,
  );
  await food.add([
    ate('idli', 490, food: 'u2708346'),
    ate('sambar', 490),
  ], photo: Uint8List.fromList([for (var i = 0; i < 300; i++) i % 256]));
  await food.add([ate('milk', 1470)]);
  final biscuit = Food(
    key: 'o${newId()}',
    name: '$name biscuit',
    brand: 'Sample',
    per100: const Values({Nutrient.energy: 480}),
    measures: const [Measure('serving', 30)],
    barcode: '8901058000290',
  );
  await food.saveFood(biscuit);
  await food.importRecipes([
    Food(key: 'rXX001', name: '$name kanji', per100: const Values({Nutrient.energy: 50}), measures: const [Measure('bowl', 250)]),
  ]);
  await food.saveMeasure('u2708346', const Measure('plate', 120));
  await food.setTarget(Target(Nutrient.protein, mon, TargetKind.atLeast, 90));
  await food.weigh(mon, 72400);
  await food.measureWaist(mon, 845);
  await food.savePerson(
    Person(
      from: mon,
      sex: Sex.man,
      born: 1990,
      height: 1702,
      grams: 72400,
      life: Lifestyle.some,
      aim: Aim.muscleAndBelly,
      pace: Pace.gentle,
    ),
  );
}

Uint8List rezip(Uint8List bytes, {Map<String, Object?> manifest = const {}, List<int>? data}) {
  final old = ZipDecoder().decodeBytes(bytes);
  final m = jsonDecode(utf8.decode(old.findFile('manifest.json')!.content)) as Map<String, Object?>;
  return ZipEncoder().encodeBytes(
    Archive()
      ..addFile(ArchiveFile.bytes('manifest.json', utf8.encode(jsonEncode({...m, ...manifest}))))
      ..addFile(ArchiveFile.bytes('data.sqlite', data ?? old.findFile('data.sqlite')!.content)),
  );
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('B replaces A completely, and the safety copy brings A back', () async {
    final a = Device(), b = Device();
    await fill(a, 'A');
    await fill(b, 'B');
    const parts = DayParts(morning: 360, afternoon: 720, evening: 1080, night: 1300);
    await SettingsStore(b.db).saveParts(parts);
    final (wasA, wasB) = (await a.everything(), await b.everything());

    final checked = await a.backup.check(await b.backup.export());
    expect(
      (checked.activities, checked.routines, checked.tasks, checked.reflections, checked.money, checked.goals, checked.food),
      (1, 2, 4, 2, 4, 5, 3),
    );
    expect(await a.everything(), wasA, reason: 'checking, or cancelling after it, changes nothing');
    expect(a.backup.canUndo, isFalse);

    await a.backup.replaceWith(checked);
    expect(await a.everything(), wasB);
    expect((await a.names()).join(), isNot(contains('A ')));
    expect(SettingsStore.partsFrom(await SettingsStore(a.db).read()), parts);
    expect(await b.everything(), wasB, reason: 'the other device is untouched');

    expect(a.backup.canUndo, isTrue);
    await a.backup.undo();
    expect(await a.everything(), wasA);
    await a.backup.undo();
    expect(await a.everything(), wasB);
  });

  test('the app still works normally after an import, and screens are told', () async {
    final a = Device(), b = Device();
    await fill(b, 'B');
    var last = 0;
    final sub = a.store.watch(mon, mon).listen((d) => last = Schedule(d, DayParts.standard).on(mon).length);
    await pumpEventQueue();
    await a.backup.replaceWith(await a.backup.check(await b.backup.export()));
    await pumpEventQueue();
    expect(last, 2);
    await a.store.addOneOff(mon, act('New'));
    await pumpEventQueue();
    expect(last, 3);
    await sub.cancel();
  });

  test('damaged, foreign and newer files change nothing and say why', () async {
    final a = Device(), b = Device();
    await fill(a, 'A');
    await fill(b, 'B');
    final was = await a.everything();
    final good = await b.backup.export();
    Future<void> refused(List<int> bytes, String reason) async {
      await expectLater(
        a.backup.check(Uint8List.fromList(bytes)),
        throwsA(isA<BackupProblem>().having((e) => e.message, 'message', contains(reason))),
      );
      expect(await a.everything(), was);
      expect(a.backup.canUndo, isFalse);
    }

    await refused([], 'not a Dear Day backup');
    await refused(utf8.encode('hello'), 'not a Dear Day backup');
    await refused(good.sublist(0, good.length ~/ 2), 'Nothing was changed');
    await refused(rezip(good, manifest: {'app': 'other'}), 'not a Dear Day backup');
    await refused(rezip(good, manifest: {'schema': AppDatabase.version + 1}), 'newer version');
    await refused(rezip(good, manifest: {'format': 99}), 'newer version');
    await refused(rezip(good, data: List.filled(5000, 7)), 'damaged');
    final junk = List.filled(5000, 7);
    await refused(rezip(good, data: junk, manifest: {'crc32': getCrc32(junk)}), 'damaged');
  });

  test('an import that fails half way leaves everything as it was', () async {
    final a = Device(), b = Device();
    await fill(a, 'A');
    await fill(b, 'B');
    final was = await a.everything();
    final checked = await a.backup.check(await b.backup.export());
    await a.db.customStatement("CREATE TRIGGER stop BEFORE INSERT ON takeovers BEGIN SELECT RAISE(ABORT, 'power cut'); END");
    await expectLater(a.backup.replaceWith(checked), throwsA(anything));
    await a.db.customStatement('DROP TRIGGER stop');
    expect(await a.everything(), was);
    expect(a.backup.canUndo, isFalse);
    await a.backup.replaceWith(await a.backup.check(await b.backup.export()));
    expect(await a.names(), hasLength(4));
  });

  // Never change this file. Every future version must still open it.
  test('a backup made by version 1 still opens', () async {
    final fixture = File('test/fixtures/backup_v1.dearday');
    final a = Device();
    await fill(a, 'A');
    final checked = await a.backup.check(fixture.readAsBytesSync());
    expect(checked.tasks, 0);
    await a.backup.replaceWith(checked);
    expect(await a.names(), hasLength(4));
    expect((await a.names()).join(), contains("Sample daily done It's ₹ and 😀"));
    expect((await TimeStore(a.db).read(mon)).tasks, isEmpty, reason: 'an import replaces everything');
    await a.backup.undo();
    expect((await TimeStore(a.db).read(mon)).tasks, hasLength(3));
  });

  // Never change this file. Every future version must still open it.
  test('a backup made by version 2 still opens', () async {
    final fixture = File('test/fixtures/backup_v2.dearday');
    final a = Device();
    await a.backup.replaceWith(await a.backup.check(fixture.readAsBytesSync()));
    expect(await a.names(), hasLength(4));
    final day = await TimeStore(a.db).read(mon);
    expect(
      [for (final t in day.tasks) (t.name, t.done, t.length)],
      [('Sample one', true, 35), ('Sample two', false, 35), ('Sample three', false, 35)],
    );
    expect(day.setup, const PlanDay(start: 570, pause: 5, fill: true));
  });

  // Never change this file. Every future version must still open it.
  test('a backup made by version 3 still opens', () async {
    final fixture = File('test/fixtures/backup_v3.dearday');
    final a = Device();
    await fill(a, 'A');
    final checked = await a.backup.check(fixture.readAsBytesSync());
    expect((checked.tasks, checked.reflections), (4, 0));
    await a.backup.replaceWith(checked);
    expect(await ReflectionStore(a.db).read(mon), isEmpty, reason: 'an import replaces everything');
    expect(await a.names(), hasLength(4));
    expect((await TimeStore(a.db).read(mon)).tasks, hasLength(3));
    final four = (await TimeStore(a.db).read(mon.add(1))).tasks.single;
    expect((four.name, four.at, four.length), ('Sample four', 900, 35));
  });

  // Never change this file. Every future version must still open it.
  test('a backup made by version 4 still opens', () async {
    final fixture = File('test/fixtures/backup_v4.dearday');
    final a = Device();
    await a.backup.replaceWith(await a.backup.check(fixture.readAsBytesSync()));
    expect((await TimeStore(a.db).read(mon)).tasks, hasLength(3));
    final [r, late] = await ReflectionStore(a.db).read(mon);
    expect((r.span, r.text, r.mood, r.paper), (const Span(840, 960), "Sample wrote this.\n\nIt's ₹ and 😀", '😊', 990));
    expect(r.reactions, ['💪', '🌿']);
    expect([for (final s in r.strokes) (s.colour, s.width, s.spots.length)], [(0, 3, 20), (1, 3, 20), (2, 3, 20)]);
    expect(r.strokes[1].spots[7], (x: 121.0, y: 242.0, p: 7 / 255));
    expect((late.text, late.span.label), ('Sample, late', '11:00 pm to 1:00 am'));
  });

  // Never change this file. Every future version must still open it.
  test('a backup made by version 5 still opens', () async {
    final fixture = File('test/fixtures/backup_v5.dearday');
    final a = Device();
    await a.backup.replaceWith(await a.backup.check(fixture.readAsBytesSync()));
    expect(await ReflectionStore(a.db).read(mon), hasLength(2));
    final book = await MoneyStore(a.db).read(), end = mon.add(30);
    expect(
      [for (final e in book.entries) (e.title, e.day, e.minute, e.amount, e.side, book.category(e.category).name)],
      [('Sample salary', Day.ymd(2027, 1, 31), null, 8500000, Side.debit, 'Salary'), ('Sample food, ₹', mon, 780, 25050, Side.card, 'Dog')],
    );
    final now = balancesOn(book.accounts, book.entries, end);
    expect((now.available, now.owed, now.credit), (13500050, 145050, 9854950));
    expect(await MoneyStore(a.db).enterDue(end), isEmpty, reason: 'the salary was entered before');
    expect(book.waiting(end).single.repeat.title, 'Sample electricity');
    expect(money.billDue(book.accounts, book.entries, mon), Day.ymd(2027, 1, 31));
  });

  // Never change this file. Every future version must still open it.
  test('a backup made by version 6 still opens', () async {
    final fixture = File('test/fixtures/backup_v6.dearday');
    if (Platform.environment['MAKE_FIXTURE'] == '6') {
      final d = Device();
      await fill(d, 'Sample');
      fixture.writeAsBytesSync(await d.backup.export());
    }
    final a = Device();
    await a.backup.replaceWith(await a.backup.check(fixture.readAsBytesSync()));
    final book = await MoneyStore(a.db).read(), goals = await GoalStore(a.db).read();
    expect((book.entries.first.title, book.entries.first.amount, book.entries.first.kind), ('Saved for Sample car', 1000000, Kind.saved));
    expect([for (final g in goals.goals) g.name], ['Sample car', 'Sample loan', 'Sample trip']);
    final plan = goals.plan(book, Day.ymd(2027, 2, 4));
    expect(
      [for (final s in plan.all) (s.there, s.left)],
      [(1005027, 58994973), (971667, 4028333), (70000, 30000)],
      reason: 'the loan has one month of interest',
    );
    expect(plan.all.first.answered, {money.monthOf(mon) + 1});
    expect((plan.askDay, (plan.all.last.goal as Saving).by), (2, money.monthOf(mon) + 5));
  });

  // Never change this file. Every future version must still open it.
  test('a backup made by version 7 still opens', () async {
    final fixture = File('test/fixtures/backup_v7.dearday');
    if (Platform.environment['MAKE_FIXTURE'] == '7') {
      final d = Device();
      await fill(d, 'Sample');
      fixture.writeAsBytesSync(await d.backup.export());
    }
    final a = Device(), month = money.monthOf(mon);
    await a.backup.replaceWith(await a.backup.check(fixture.readAsBytesSync()));
    final book = await MoneyStore(a.db).read(), goals = await GoalStore(a.db).read(), plan = goals.plan(book, Day.ymd(2027, 3, 4));
    expect([for (final g in goals.goals) g.name], ['Sample car', 'Sample loan', 'Sample trip', 'Sample fund', 'Sample bike']);
    final fund = plan.all[3].goal as Saving, bike = plan.all.last, l = bike.goal as Loan;
    expect(fund.auto, (amount: 200000, day: 10, until: null));
    expect((l.payBy, l.potRate, l.by, l.later), (PayBy.year, 6500, month + 14, month + 13));
    // 2,000 since the 2nd of February, with half a percent and a bit on the 1st of March.
    expect((bike.pot, bike.potFrom, bike.amount), (201083, month + 1, 6000000));
    expect(goals.rough, 1800000);
    expect(plan.room!.known, isTrue);
  });

  // Never change this file. Every future version must still open it.
  test('a backup made by version 8 still opens', () async {
    final fixture = File('test/fixtures/backup_v8.dearday');
    if (Platform.environment['MAKE_FIXTURE'] == '8') {
      final d = Device();
      await fill(d, 'Sample');
      fixture.writeAsBytesSync(await d.backup.export());
    }
    final a = Device(), food = FoodStore(a.db);
    await a.backup.replaceWith(await a.backup.check(fixture.readAsBytesSync()));
    final day = await food.days(mon, mon), shelf = await food.shelf();
    expect(
      [for (final e in day) (e.name, e.minute, e.howMuch)],
      [('Sample idli, ₹', 490, '1½ cups, 240 g'), ('Sample sambar, ₹', 490, '1½ cups, 240 g'), ('Sample milk, ₹', 1470, '1½ cups, 240 g')],
    );
    expect(meals.DayOfFood(day).total(Nutrient.choline).amount, closeTo(3 * 2.4 * 21.7, 1e-6));
    expect((day[0].photo, day[2].photo), (day[1].photo, null));
    expect(await food.photo(day.first.photo!), hasLength(300));
    expect(
      [for (final f in shelf.foods) (f.name, f.source, f.measures.single.name)],
      [('Sample biscuit', FoodSource.own, 'serving'), ('Sample kanji', FoodSource.recipe, 'bowl')],
    );
    expect(shelf.measures['u2708346'], const [Measure('plate', 120)]);
    expect((await food.targets()).on(mon)[Nutrient.protein]!.amount, 90);
    expect((await food.weights()).single.grams, 72400);
  });

  // Never change this file. Every future version must still open it.
  test('a backup made by version 9 still opens', () async {
    final fixture = File('test/fixtures/backup_v9.dearday');
    if (Platform.environment['MAKE_FIXTURE'] == '9') {
      final d = Device();
      await fill(d, 'Sample');
      fixture.writeAsBytesSync(await d.backup.export());
    }
    final a = Device(), food = FoodStore(a.db);
    await a.backup.replaceWith(await a.backup.check(fixture.readAsBytesSync()));
    expect(await food.days(mon, mon), hasLength(3));
    expect((await food.waists()).single, Waisted(mon, 845));
    final own = await food.targets(), persons = await food.persons(), p = persons.on(mon)!;
    expect(
      (p.sex, p.born, p.height, p.grams, p.life, p.aim, p.pace),
      (Sex.man, 1990, 1702, 72400, Lifestyle.some, Aim.muscleAndBelly, Pace.gentle),
    );
    final there = targetsOn(mon, own, persons);
    expect((there[Nutrient.protein]!.amount, there[Nutrient.protein]!.why), (90, null));
    expect(there[Nutrient.selenium]!.amount, 55);
    expect(there[Nutrient.selenium]!.why, isNotNull);
  });

  test('the reminder comes after 7 days, and never for an empty app', () {
    final start = DateTime(2027, 1, 1, 9);
    bool due(int days, {DateTime? last, bool entries = true}) => backupDue(
      now: start.add(Duration(days: days)),
      firstOpened: start,
      lastBackup: last,
      hasEntries: entries,
    );
    expect([due(6), due(7), due(30, entries: false)], [false, true, false]);
    expect(due(9, last: start.add(const Duration(days: 3))), isFalse);
    expect(due(10, last: start.add(const Duration(days: 3))), isTrue);
  });
}

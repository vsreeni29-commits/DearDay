import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:dear_day/money/store.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final jan = Day.ymd(2027, 1, 1);

Entry lunch({String id = 'lunch', Day? day, int amount = 25000}) =>
    Entry(id: id, day: day ?? jan, minute: 780, kind: Kind.spent, amount: amount, side: Side.card, category: 'food', title: 'Lunch, ₹ 🍛');
Repeat salary({int day = 1, Day? since, Day? until}) => Repeat(
  id: 'salary',
  title: 'Salary',
  category: salaryCategory,
  kind: Kind.income,
  amount: 8500000,
  dayOfMonth: day,
  month: monthOf(jan),
  since: since ?? jan,
  until: until,
);
final power = Repeat(
  id: 'power',
  title: 'Electricity',
  category: 'bills',
  kind: Kind.spent,
  amount: 90000,
  dayOfMonth: 5,
  month: monthOf(jan),
  since: jan,
  varies: true,
);

void main() {
  late AppDatabase db;
  late MoneyStore store;
  setUp(() => store = MoneyStore(db = AppDatabase(NativeDatabase.memory())));
  tearDown(() => db.close());

  Future<List<String>> list() async => [
    for (final e in (await store.read()).entries) '${e.day.number - jan.number} ${e.title} ${e.amount}',
  ];
  Future<int?> balance(Day today) async {
    final b = await store.read();
    return balancesOn(b.accounts, b.entries, today).available;
  }

  test('an entry comes back as it was, and changing it keeps when it was made', () async {
    await store.save(lunch());
    final e = (await store.read()).entries.single;
    expect(
      (e.id, e.day, e.minute, e.kind, e.amount, e.side, e.category, e.title, e.repeat),
      ('lunch', jan, 780, Kind.spent, 25000, Side.card, 'food', 'Lunch, ₹ 🍛', null),
    );
    await db.customStatement('UPDATE money_entries SET created_at = 1000');
    await store.save(lunch(amount: 30000));
    final row = await db.select(db.moneyEntries).getSingle();
    expect((row.amount, row.createdAt.millisecondsSinceEpoch), (30000, 1000000));
  });

  test('the newest entries come first, and on one day by their time', () async {
    Entry at(String title, int day, int? minute) =>
        Entry(id: title, day: jan.add(day), minute: minute, kind: Kind.spent, amount: 1, title: title);
    for (final e in [at('a', 1, 600), at('b', 3, null), at('c', 3, 100), at('d', 3, 900), at('e', 2, 5)]) {
      await store.save(e);
    }
    expect([for (final e in (await store.read()).entries) e.title], ['d', 'c', 'b', 'e', 'a']);
  });

  test('entries of the same minute stay in the order they were entered, also within one second', () async {
    // Numbers in no order, so nothing comes right by chance.
    final ids = ['m', 'c', 'x', 'a', 'q', 'b', 'z', 'd'];
    for (final id in ids) {
      await store.save(lunch(id: id));
    }
    expect([for (final e in (await store.read()).entries) e.id], ids.reversed);
  });

  test('the first balances and the limit are kept, and can be left out', () async {
    expect((await store.read()).accounts.from, null);
    await store.saveAccounts(Accounts(from: jan, bank: -500, owed: 0, limit: 10000000, dueDay: 5));
    var a = (await store.read()).accounts;
    expect((a.from, a.bank, a.owed, a.limit, a.dueDay), (jan, -500, 0, 10000000, 5));
    await store.saveAccounts(Accounts(from: jan, bank: 1));
    a = (await store.read()).accounts;
    expect((a.from, a.bank, a.owed, a.limit, a.dueDay), (jan, 1, null, null, null));
  });

  group('What repeats', () {
    test('comes back as it was', () async {
      await store.saveRepeat(power);
      await store.saveRepeat(salary(until: jan.add(500)));
      final [a, b] = (await store.read()).repeats;
      expect(
        (a.id, a.title, a.category, a.kind, a.amount, a.side, a.dayOfMonth, a.every, a.month, a.since, a.until, a.varies),
        ('power', 'Electricity', 'bills', Kind.spent, 90000, Side.debit, 5, 1, monthOf(jan), jan, null, true),
      );
      expect((b.id, b.until), ('salary', jan.add(500)));
    });

    test('enters itself once, however often the app is opened', () async {
      await store.saveAccounts(Accounts(from: jan, bank: 0));
      await store.saveRepeat(salary());
      expect([for (final e in await store.enterDue(jan)) e.title], ['Salary']);
      for (var i = 0; i < 5; i++) {
        expect(await store.enterDue(jan.add(i)), isEmpty);
      }
      expect(await balance(jan.add(4)), 8500000);
    });

    test('enters itself once even when asked twice at the same moment', () async {
      await store.saveRepeat(salary());
      final both = await Future.wait([for (var i = 0; i < 4; i++) store.enterDue(jan.add(40))]);
      expect([for (final b in both) b.length].reduce((a, b) => a + b), 2);
      expect(await list(), ['31 Salary 8500000', '0 Salary 8500000']);
    });

    test('is caught up after months without the app, each on its own date', () async {
      await store.saveRepeat(salary(day: 31));
      await store.enterDue(Day.ymd(2027, 5, 1));
      expect([for (final e in (await store.read()).entries) e.day.shortLabel], ['Fri 30 Apr', 'Wed 31 Mar', 'Sun 28 Feb', 'Sun 31 Jan']);
    });

    test('does not come back after it was deleted, changed or moved to another month', () async {
      await store.saveRepeat(salary());
      final [e] = await store.enterDue(jan);
      await store.remove(e.id);
      expect(await store.enterDue(jan.add(3)), isEmpty);
      expect(await list(), isEmpty);
      await store.save(Entry(id: e.id, day: jan.add(-2), kind: e.kind, amount: 1, category: e.category, title: e.title, repeat: e.repeat));
      expect(await store.enterDue(jan.add(5)), isEmpty);
      expect(await list(), ['-2 Salary 1']);
    });

    test('a payday that moves to later in a month that was paid does not pay twice', () async {
      await store.saveRepeat(salary());
      await store.enterDue(jan.add(9));
      await store.saveRepeat(salary(day: 28, since: jan.add(9)));
      expect(await store.enterDue(jan.add(30)), isEmpty);
      expect(await store.enterDue(Day.ymd(2027, 2, 28)), hasLength(1));
    });

    test('an amount that changes waits, and is entered once the owner says how much', () async {
      await store.saveRepeat(power);
      expect(await store.enterDue(jan.add(10)), isEmpty);
      final [due] = (await store.read()).waiting(jan.add(10));
      expect((due.day, due.repeat.amount), (jan.add(4), 90000));
      expect(await store.settle(due, due.entry('p', on: jan.add(6), amount: 120000)), isTrue);
      expect(await store.settle(due, due.entry('q', amount: 120000)), isFalse, reason: 'pressed twice');
      final book = await store.read();
      expect(book.waiting(jan.add(10)), isEmpty);
      expect(await list(), ['6 Electricity 120000']);
      expect(book.repeats.single.amount, 120000, reason: 'next month it starts from this amount');
    });

    test('one can be left out, and that can be undone', () async {
      await store.saveRepeat(power);
      final [due] = (await store.read()).waiting(jan.add(10));
      await store.settle(due, null);
      expect((await store.read()).waiting(jan.add(10)), isEmpty);
      await store.unsettle(due);
      expect((await store.read()).waiting(jan.add(10)), hasLength(1));
    });

    test('one salary can come early without coming again', () async {
      await store.saveRepeat(salary(since: jan.add(1)));
      final next = (await store.read()).next(salary(since: jan.add(1)), jan.add(20))!;
      expect(next.day, Day.ymd(2027, 2, 1));
      await store.settle(next, next.entry('early', on: Day.ymd(2027, 1, 29)));
      expect(await store.enterDue(Day.ymd(2027, 2, 20)), isEmpty);
      expect((await store.read()).next(salary(), Day.ymd(2027, 1, 29))!.day, Day.ymd(2027, 3, 1));
    });

    test('what was made by hand before counts as its first', () async {
      await store.save(Entry(id: 'hand', day: jan, kind: Kind.income, amount: 8500000, category: salaryCategory, title: 'Salary'));
      final [due] = dueBy(salary(), const {}, jan);
      await store.saveRepeat(salary(), there: {due: 'hand'});
      expect(await store.enterDue(jan.add(9)), isEmpty);
      final book = await store.read();
      expect(book.entries.single.repeat, 'salary');
      expect(book.used, {
        'salary': {monthOf(jan)},
      });
    });

    test('ending it keeps what it entered', () async {
      await store.saveRepeat(salary());
      await store.enterDue(jan);
      await store.removeRepeat('salary');
      expect((await store.read()).repeats, isEmpty);
      expect(await list(), ['0 Salary 8500000']);
      expect(await store.enterDue(jan.add(60)), isEmpty);
    });
  });

  test("the owner's own categories are kept with the standard ones", () async {
    expect([for (final c in (await store.read()).categories) c.id], [for (final c in standardCategories) c.id]);
    final food = standardCategories.first;
    await store.saveCategories([food.copyWith(name: 'Eating'), ...standardCategories.skip(1), const Category('own', '🐶', 'Dog')]);
    final all = (await store.read()).categories;
    expect((all.first.name, all.first.words, all.last.name, all.length), ('Eating', food.words, 'Dog', standardCategories.length + 1));
    expect((await store.read()).category('own').emoji, '🐶');
    expect((await store.read()).category('gone').name, 'Other');
  });

  test('words that were used before keep their category', () async {
    Entry e(String id, String title, String category, int day) =>
        Entry(id: id, day: jan.add(day), kind: Kind.spent, amount: 1, category: category, title: title);
    await store.save(e('1', 'Dog food', 'food', 0));
    await store.save(e('2', 'Dog food', 'family', 5));
    expect((await store.read()).known, {'dog food': 'family'}, reason: 'the newest counts');
  });

  test('the page hears about every change', () async {
    var heard = 0;
    final sub = store.watch().listen((_) => heard++);
    await pumpEventQueue();
    expect(heard, 1);
    for (final change in <Future<void> Function()>[
      () => store.save(lunch()),
      () => store.saveRepeat(power),
      () async => store.settle((await store.read()).waiting(jan.add(10)).single, null),
      () => store.saveAccounts(Accounts(from: jan, bank: 1)),
      () => store.remove('lunch'),
    ]) {
      final was = heard;
      await change();
      await pumpEventQueue();
      expect(heard, greaterThan(was));
    }
    await sub.cancel();
  });

  test('says whether there is anything to back up', () async {
    expect(await store.watchAny().first, isFalse);
    await store.save(lunch());
    expect(await store.watchAny().first, isTrue);
  });

  test('ten years of entries are read quickly', () async {
    await db.batch((b) {
      for (var i = 0; i < 18000; i++) {
        b.insert(db.moneyEntries, MoneyStore.row(lunch(id: '$i', day: jan.add(i ~/ 5))));
      }
    });
    final watch = Stopwatch()..start();
    expect((await store.read()).entries, hasLength(18000));
    expect(watch.elapsedMilliseconds, lessThan(1500));
  });
}

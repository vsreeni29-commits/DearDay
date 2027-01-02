import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/goals/rules/forecast.dart';
import 'package:dear_day/goals/rules/goal.dart';
import 'package:dear_day/goals/rules/link.dart' show emiFor;
import 'package:dear_day/goals/store.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:dear_day/money/store.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

Day d(int y, int m, int day) => Day.ymd(y, m, day);
int m(int y, int month) => monthOf(d(y, month, 1));
final dec31 = d(2026, 12, 31);

Saving car({String id = 'car', bool elsewhere = false, int monthly = 1250000, int target = 60000000, int rate = 0}) => Saving(
  id: id,
  name: 'Car',
  emoji: '🚗',
  colour: 3,
  from: dec31,
  start: 100,
  monthly: monthly,
  target: target,
  elsewhere: elsewhere,
  rate: rate,
  by: m(2029, 5),
);
Loan home({int owed = 4000000}) => Loan(
  id: 'home',
  name: 'Home loan',
  emoji: '🏠',
  from: dec31,
  start: owed,
  whole: owed,
  monthly: 1500000,
  extra: 100000,
  rate: 0,
  dueDay: 5,
  repeat: 'emi',
);
final emi = Repeat(
  id: 'emi',
  title: 'Home loan',
  category: loanCategory,
  kind: Kind.spent,
  amount: 1500000,
  dayOfMonth: 5,
  month: m(2027, 1),
  since: d(2027, 1, 1),
);

void main() {
  late AppDatabase db;
  late GoalStore store;
  late MoneyStore money;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = GoalStore(db);
    money = MoneyStore(db);
    await store.setDay(2);
  });
  tearDown(() => db.close());

  Future<GoalPlan> plan(Day today) async {
    final g = await store.read(), b = await money.read();
    return g.plan(b, today);
  }

  Future<Standing> one(String id, Day today) async => (await plan(today)).all.firstWhere((s) => s.goal.id == id);

  test('a goal and a loan come back as they were, in the order they were added', () async {
    await store.save(car(rate: 6500));
    await store.save(home(), emi: emi);
    final book = await store.read(), c = book.goals.first as Saving, l = book.goals.last as Loan;
    expect(
      (c.id, c.name, c.emoji, c.colour, c.from, c.start, c.monthly, c.target, c.elsewhere, c.rate, c.by, c.closed),
      ('car', 'Car', '🚗', 3, dec31, 100, 1250000, 60000000, false, 6500, m(2029, 5), null),
    );
    expect(
      (l.id, l.start, l.whole, l.monthly, l.extra, l.rate, l.dueDay, l.repeat, l.closed),
      ('home', 4000000, 4000000, 1500000, 100000, 0, 5, 'emi', null),
    );
    expect((await money.read()).repeats.single.title, 'Home loan');
  });

  test('changing one keeps its place and what was saved for it', () async {
    await store.save(car());
    await store.save(car(id: 'b'));
    await store.put(car(), 5000, dec31);
    await store.save(car(monthly: 7));
    final book = await store.read();
    expect([for (final g in book.goals) (g.id, g.monthly)], [('car', 7), ('b', 1250000)]);
    expect(book.moves['car']!.single.amount, 5000);
  });

  test('the order is the owner\'s', () async {
    for (final id in ['a', 'b', 'c']) {
      await store.save(car(id: id));
    }
    await store.order(['c', 'a', 'b']);
    expect([for (final g in (await store.read()).goals) g.id], ['c', 'a', 'b']);
    await store.save(car(id: 'd'));
    expect((await store.read()).goals.last.id, 'd');
  });

  group('An answer', () {
    test('for a goal in the bank account changes nothing in Money', () async {
      await store.save(car());
      final ask = (await plan(d(2027, 1, 2))).asks.single;
      expect(ask.amount, 1250000);
      expect(await store.answer(ask, 1000000, askDay: 2), isNotNull);
      expect((await one('car', d(2027, 1, 2))).inside, 1000000);
      expect((await plan(d(2027, 1, 2))).asks, isEmpty);
      expect((await money.read()).entries, isEmpty);
    });
    test('for a goal kept elsewhere is an entry in Money, and deleting that entry takes it back', () async {
      await store.save(car(elsewhere: true));
      await store.answer((await plan(d(2027, 1, 9))).asks.single, 1250000, askDay: 2);
      final e = (await money.read()).entries.single;
      expect((e.day, e.kind, e.amount, e.goal), (d(2027, 1, 2), Kind.saved, 1250000, 'car'));
      expect((await one('car', d(2027, 1, 9))).amount, 1250100);
      await money.remove(e.id);
      expect((await one('car', d(2027, 1, 9))).amount, 100);
      expect((await plan(d(2027, 1, 9))).asks, isEmpty, reason: 'the question was answered');
    });
    test('twice at the same moment counts once', () async {
      await store.save(car());
      final ask = (await plan(d(2027, 1, 2))).asks.single;
      final all = await Future.wait([for (var i = 0; i < 5; i++) store.answer(ask, ask.amount, askDay: 2)]);
      expect(all.nonNulls, hasLength(1));
      expect((await one('car', d(2027, 1, 2))).inside, 1250000);
    });
    test('"not this month" settles the month without money', () async {
      await store.save(car());
      await store.answer((await plan(d(2027, 1, 2))).asks.single, 0, askDay: 2);
      expect((await plan(d(2027, 1, 20))).asks, isEmpty);
      expect((await one('car', d(2027, 1, 20))).there, 100);
      expect((await plan(d(2027, 2, 2))).asks.single.month, m(2027, 2));
    });
    test('can be taken back, wherever it was written', () async {
      await store.save(car());
      await store.save(car(id: 'fd', elsewhere: true));
      final before = (await plan(d(2027, 1, 2))).asks;
      final done = [for (final a in before) await store.answer(a, a.amount, askDay: 2)];
      expect((await plan(d(2027, 1, 2))).asks, isEmpty);
      for (final a in done) {
        await store.takeBack(a!);
      }
      expect([for (final a in (await plan(d(2027, 1, 2))).asks) (a.goal.id, a.amount)], [for (final a in before) (a.goal.id, a.amount)]);
      expect((await money.read()).entries, isEmpty);
    });
    test('gives free money once a month, whichever goal is answered first', () async {
      await store.save(home(owed: 0));
      await store.save(car(id: 'a', target: 2000000));
      await store.save(car(id: 'b'));
      final asks = (await plan(d(2027, 1, 2))).asks;
      expect([for (final a in asks) (a.goal.id, a.amount)], [('a', 1999900), ('b', 1250000 + 1600000 - 749900)]);
      await store.answer(asks.first, asks.first.amount, askDay: 2);
      expect((await plan(d(2027, 1, 2))).asks.single.amount, asks.last.amount);
      await store.answer((await plan(d(2027, 1, 2))).asks.single, 0, askDay: 2);
      expect((await plan(d(2027, 1, 31))).asks, isEmpty);
    });
  });

  test('money added and taken out by hand, and taken back', () async {
    await store.save(car());
    await store.save(car(id: 'fd', elsewhere: true));
    await store.save(home());
    final day = d(2027, 1, 3);
    await store.put(car(), 5000, day);
    final out = await store.put(car(), -2000, day);
    await store.put(car(id: 'fd', elsewhere: true), 7000, day);
    await store.put(car(id: 'fd', elsewhere: true), -1000, day);
    await store.put(home(), 900000, day);
    expect([(await one('car', day)).inside, (await one('fd', day)).amount, (await one('home', day)).amount], [3000, 6100, 3100000]);
    expect([for (final e in (await money.read()).entries) e.title], ['Extra for Home loan', 'Back from Car', 'Saved for Car']);
    await store.takeBack(out);
    expect((await one('car', day)).inside, 5000);
  });

  test('an old way of keeping it, moved to the new one, changes the balance once and the goal not at all', () async {
    await store.save(car());
    await store.put(car(), 500000, dec31);
    final day = d(2027, 1, 3);
    await store.save(car(elsewhere: true));
    await store.carry(car(elsewhere: true), 500000, day);
    var s = await one('car', day);
    expect((s.amount, s.inside), (500100, 0));
    final e = (await money.read()).entries.single;
    expect((e.kind, e.bankChange), (Kind.saved, -500000));
    await store.save(car());
    await store.carry(car(), 500000, day);
    s = await one('car', day);
    expect((s.amount, s.inside), (100, 500000));
    expect((await money.read()).entries.fold(0, (sum, e) => sum + e.bankChange), 0);
  });

  test('putting a goal away, with its money back in the bank, and taking it out again', () async {
    await store.save(car(elsewhere: true, target: 100));
    final day = d(2027, 1, 3);
    final done = await store.close(car(elsewhere: true, target: 100), day, back: 100);
    expect((await store.read()).goals.single.closed, day);
    expect((await money.read()).entries.single.title, 'Back from Car');
    await store.reopen(done);
    expect((await store.read()).goals.single.closed, isNull);
    expect((await money.read()).entries, isEmpty);
  });

  test('all questions at once, once, and taken back together', () async {
    await store.save(car());
    await store.save(car(id: 'fund', elsewhere: true, monthly: 5000));
    final today = d(2027, 3, 3), asks = (await store.plan(today)).asks;
    expect(asks, hasLength(6));
    final done = await store.answerAll(asks, askDay: 2);
    expect(done, hasLength(6));
    expect((await store.plan(today)).asks, isEmpty);
    expect([for (final s in (await store.plan(today)).all) s.there], [3 * 1250000 + 100, 3 * 5000 + 100]);
    expect(await store.answerAll(asks, askDay: 2), isEmpty, reason: 'they were answered already');
    await store.takeAllBack(done);
    expect((await store.plan(today)).asks, hasLength(6));
    expect((await money.read()).entries, isEmpty);
  });

  test('deleting a goal leaves the entries of Money alone', () async {
    await store.save(car(elsewhere: true));
    await store.put(car(elsewhere: true), 7000, dec31);
    await store.answer((await plan(d(2027, 1, 2))).asks.single, 5, askDay: 2);
    await store.remove('car');
    expect((await store.read()).goals, isEmpty);
    expect(await db.select(db.goalMonths).get(), isEmpty);
    expect((await money.read()).entries, hasLength(2));
  });

  group('A loan and its EMI in Money', () {
    /// What happens whenever the app is open.
    Future<void> open(Day today) async {
      for (var i = 0; i < 6; i++) {
        await money.enterDue(today);
        await store.keep(today);
      }
    }

    test('ends in Money after its last EMI, also when the app was closed for a year', () async {
      await store.save(home(), emi: emi);
      await open(d(2027, 1, 1));
      expect((await money.read()).repeats.single.until, d(2027, 3, 5));
      await open(d(2028, 1, 1));
      final entries = (await money.read()).entries;
      expect(
        [for (final e in entries.reversed) (e.day, e.amount)],
        [(d(2027, 1, 5), 1500000), (d(2027, 2, 5), 1500000), (d(2027, 3, 5), 1000000)],
      );
      expect((await one('home', d(2028, 1, 1))).reached, d(2027, 3, 5));
    });
    test('a failed EMI that is deleted comes at the end, and an extra payment takes one away', () async {
      await store.save(home(), emi: emi);
      await open(d(2027, 2, 6));
      await money.remove((await money.read()).entries.first.id);
      await open(d(2027, 2, 6));
      await open(d(2027, 12, 31));
      expect((await one('home', d(2027, 12, 31))).reached, d(2027, 4, 5));
      expect((await money.read()).entries, hasLength(3));
    });
    test('writes nothing when nothing is new', () async {
      await store.save(home(), emi: emi);
      await open(d(2027, 1, 6));
      final before = (await db.select(db.moneyRepeats).getSingle()).updatedAt;
      await db.customStatement('UPDATE money_repeats SET updated_at = 1000');
      await open(d(2027, 1, 7));
      expect((await db.select(db.moneyRepeats).getSingle()).updatedAt.millisecondsSinceEpoch, 1000000, reason: '$before');
    });
    test('what the owner changes at the same moment is not written over', () async {
      await store.save(home(), emi: emi);
      final changed = Loan(
        id: 'home',
        name: 'New name',
        emoji: '🏡',
        from: dec31,
        start: 5000000,
        whole: 5000000,
        monthly: 1500000,
        dueDay: 5,
        repeat: 'emi',
      );
      final other = Repeat(
        id: 'emi',
        title: 'Home loan',
        category: loanCategory,
        kind: Kind.spent,
        amount: 2000000,
        dayOfMonth: 5,
        month: m(2027, 1),
        since: d(2027, 1, 1),
      );
      await Future.wait([store.save(changed, emi: other), store.keep(d(2027, 1, 1)), store.keep(d(2027, 1, 1))]);
      final loan = (await store.read()).goals.single as Loan;
      expect((loan.name, loan.start, loan.monthly), ('New name', 5000000, 2000000));
      expect((await money.read()).repeats.single.until, d(2027, 3, 5));
    });
    test('another payment for a loan lets the old one go on, as long as Goals had ended it', () async {
      final other = Repeat(
        id: 'other',
        title: 'Other',
        category: 'bills',
        kind: Kind.spent,
        amount: 2000000,
        dayOfMonth: 5,
        month: m(2027, 1),
        since: d(2027, 1, 1),
      );
      await store.save(home(), emi: emi);
      await open(d(2027, 1, 1));
      await store.save(home().copyWith(repeat: 'other'), emi: other);
      await open(d(2027, 1, 1));
      expect(
        {for (final r in (await money.read()).repeats) r.id: (r.until, r.last)},
        {'emi': (null, null), 'other': (d(2027, 2, 5), 2000000)},
      );
    });
    test('an EMI put back into Money keeps what was paid', () async {
      await store.save(home(), emi: emi);
      await open(d(2027, 1, 6));
      await money.removeRepeat('emi');
      await open(d(2027, 1, 6));
      final s = await one('home', d(2027, 1, 6));
      expect((s.amount, s.pays), (2500000, m(2027, 2)));
      await money.saveRepeat(emiFor(s.goal as Loan, d(2027, 1, 6)));
      await open(d(2027, 2, 6));
      expect((await money.read()).entries, hasLength(2));
      expect((await one('home', d(2027, 2, 6))).amount, 1000000);
    });
  });

  group('An RD for a loan', () {
    final loan = home(owed: 30000000).copyWith(payBy: PayBy.year, potRate: 6500, by: () => m(2028, 6), later: () => m(2027, 1));

    /// Answers with yes until [today].
    Future<void> save(Day today) async {
      for (final a in (await plan(today)).asks) {
        await store.answer(a, a.amount, askDay: 2);
      }
    }

    test('comes back as it was', () async {
      await store.save(loan, emi: emi);
      final l = (await store.read()).goals.single as Loan;
      expect((l.payBy, l.potRate, l.by, l.later), (PayBy.year, 6500, m(2028, 6), m(2027, 1)));
      await store.save(home());
      final plain = (await store.read()).goals.single as Loan;
      expect((plain.payBy, plain.potRate, plain.by, plain.later), (PayBy.month, 0, null, null));
    });
    test('leaves the bank account, is no spending, and is not paid into the loan yet', () async {
      await store.save(loan);
      await save(d(2027, 1, 2));
      final e = (await money.read()).entries.single, s = await one('home', d(2027, 1, 2));
      expect((e.kind, e.title, e.amount, e.bankChange), (Kind.saved, 'RD for Home loan', 100000, -100000));
      expect((s.amount, s.pot), (30000000, 100000));
    });
    test('is paid in when it is due: it comes back and goes into the loan, and can be taken back', () async {
      await store.save(loan.copyWith(potRate: 0));
      await save(d(2027, 12, 2));
      final today = d(2028, 1, 2), due = (await plan(today)).payIns.single;
      expect((due.pot, due.amount), (1200000, 1200000));
      final done = await store.payIn(due, back: 1230000, amount: 1200000);
      final entries = (await money.read()).entries, s = await one('home', today);
      expect(
        [for (final e in entries.take(2)) (e.kind, e.title, e.amount)],
        [(Kind.spent, 'Extra for Home loan', 1200000), (Kind.taken, 'Back from the RD for Home loan', 1230000)],
      );
      expect((s.pot, s.amount), (0, 30000000 - 1200000));
      expect((await plan(today)).payIns, isEmpty);
      await save(today);
      expect((await one('home', today)).pot, 100000, reason: 'the next one has begun');
      await store.takeBack(done);
      expect((await one('home', today)).amount, 30000000);
      expect((await plan(today)).payIns.single.pot, 1300000, reason: 'the question is there again, and both RDs are one');
    });
    test('can wait, and nothing else changes', () async {
      await store.save(loan.copyWith(potRate: 0, later: () => null));
      await save(d(2027, 12, 2));
      await store.wait('home', m(2028, 2));
      expect((await plan(d(2028, 1, 2))).payIns, isEmpty);
      expect((await plan(d(2028, 2, 2))).payIns, isEmpty, reason: 'January is asked about first');
      await save(d(2028, 1, 31));
      expect((await plan(d(2028, 2, 2))).payIns.single.pot, 1300000);
      await store.wait('home', null);
      expect(
        (await store.read()).goals.single,
        isA<Loan>().having((l) => l.later, 'later', null).having((l) => l.name, 'name', 'Home loan'),
      );
    });
  });

  group('A recurring payment for a saving goal', () {
    final rd = Repeat(
      id: 'rd',
      title: 'RD',
      category: 'bills',
      kind: Kind.spent,
      amount: 500000,
      dayOfMonth: 10,
      month: m(2027, 1),
      since: d(2027, 1, 1),
    );
    test('counts when it enters itself, and asks nothing', () async {
      await money.saveRepeat(rd);
      await store.save(car(elsewhere: true, monthly: 0).copyWith(repeat: () => 'rd'));
      await money.enterDue(d(2027, 2, 15));
      final p = await plan(d(2027, 2, 15));
      expect((p.all.single.there, p.asks.length), (1000100, 0));
      expect(((await store.read()).goals.single as Saving).repeat, 'rd');
    });
    test('can be stopped once the goal is reached, and is then free for the next one', () async {
      await money.saveRepeat(rd);
      final goal = car(elsewhere: true, monthly: 200, target: 500000).copyWith(repeat: () => 'rd');
      await store.save(goal);
      await store.save(car(id: 'next', monthly: 0));
      await money.enterDue(d(2027, 1, 15));
      final today = d(2027, 2, 2), before = await plan(today);
      expect(before.all.first.reached, d(2027, 1, 10));
      expect(before.asks.single.amount, 200);
      await store.stopPayment(before.all.first.goal as Saving, today);
      final after = await plan(today);
      expect(after.asks.single.amount, 500200);
      expect(await money.enterDue(d(2027, 6, 1)), isEmpty);
    });
  });

  test('new amounts after another order, and the old ones again', () async {
    await store.save(car());
    await store.save(home());
    await store.setAmounts({'car': 5, 'home': 7});
    expect([for (final g in (await store.read()).goals) (g.asked, g.name)], [(5, 'Car'), (7, 'Home loan')]);
  });

  test('what is left is worked out from Money, with the owner\'s own guess at first', () async {
    await money.saveRepeat(
      Repeat(
        id: 'salary',
        title: 'Salary',
        category: salaryCategory,
        kind: Kind.income,
        amount: 5000000,
        dayOfMonth: 1,
        month: m(2027, 1),
        since: d(2027, 1, 1),
      ),
    );
    await store.setEveryday(1800000);
    expect((await store.read()).rough, 1800000);
    expect((await plan(d(2027, 1, 10))).room!.left(m(2027, 1)), 3200000);
    await money.save(Entry(id: 'e', day: d(2027, 1, 9), kind: Kind.spent, amount: 2000000, category: 'food'));
    expect((await plan(d(2027, 1, 10))).room!.left(m(2027, 1)), 3000000);
    await store.setEveryday(null);
    expect((await store.read()).rough, isNull);
  });

  test('the owner\'s day and the reminder', () async {
    await store.setDay(28);
    await store.setReminder(true);
    final b = await store.read();
    expect((b.askDay, b.reminds), (28, true));
  });

  test('listeners hear of every change', () async {
    final seen = <int>[], sub = store.watch().listen((b) => seen.add(b.goals.length));
    await store.save(car());
    await pumpEventQueue();
    await store.remove('car');
    await pumpEventQueue();
    await sub.cancel();
    expect(seen.last, 0);
    expect(seen, contains(1));
  });
}

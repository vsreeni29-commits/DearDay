import 'dart:math';

import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:flutter_test/flutter_test.dart';

final jan = Day.ymd(2027, 1, 1);
var _n = 0;
Entry entry(Day day, Kind kind, int rupees, {Side side = Side.debit, String category = 'food', String title = 'Lunch'}) =>
    Entry(id: '${_n++}', day: day, kind: kind, amount: rupees * 100, side: side, category: category, title: title);

void main() {
  final accounts = Accounts(from: jan, bank: 5000000, owed: 1000000, limit: 10000000);
  Balances after(List<Entry> entries, {Day? today}) => balancesOn(accounts, entries, today ?? jan.add(30));

  group('One entry', () {
    test('spent by debit lowers the balance once', () {
      final b = after([entry(jan, Kind.spent, 250)]);
      expect((b.available, b.owed, b.credit), (4975000, 1000000, 9000000));
    });
    test('spent by card raises what is owed and leaves the bank alone', () {
      final b = after([entry(jan, Kind.spent, 250, side: Side.card)]);
      expect((b.available, b.owed, b.credit), (5000000, 1025000, 8975000));
    });
    test('money in raises the balance', () => expect(after([entry(jan, Kind.income, 250)]).available, 5025000));
    test('money back goes to where it was spent', () {
      expect(after([entry(jan, Kind.refund, 250)]).available, 5025000);
      final b = after([entry(jan, Kind.refund, 250, side: Side.card)]);
      expect((b.available, b.owed), (5000000, 975000));
    });
    test('a card bill lowers both the balance and what is owed', () {
      final b = after([entry(jan, Kind.bill, 4000)]);
      expect((b.available, b.owed, b.credit), (4600000, 600000, 9400000));
    });
    test('money in and a card bill always belong to the bank', () {
      expect(entry(jan, Kind.income, 1, side: Side.card).side, Side.debit);
      expect(entry(jan, Kind.bill, 1, side: Side.card).side, Side.debit);
    });
  });

  group('Which entries count', () {
    test('one from before the first balance is already in it', () {
      expect(after([entry(jan.add(-1), Kind.spent, 250)]).available, 5000000);
      expect(after([entry(jan, Kind.spent, 250)]).available, 4975000);
    });
    test('one dated later waits for its day', () {
      final salary = [entry(jan.add(5), Kind.income, 1000)];
      expect(after(salary, today: jan.add(4)).available, 5000000);
      expect(after(salary, today: jan.add(5)).available, 5100000);
    });
    test('nothing is known before the first balance was given', () {
      final b = balancesOn(const Accounts(), [entry(jan, Kind.spent, 250)], jan);
      expect((b.available, b.owed, b.credit), (null, null, null));
    });
    test('without a limit there is no available credit to show', () {
      final b = balancesOn(Accounts(from: jan, bank: 0, owed: 500), const [], jan);
      expect((b.owed, b.credit), (500, null));
    });
    test('more than the limit can be owed, and the bank can be overdrawn', () {
      final b = after([entry(jan, Kind.spent, 95000, side: Side.card), entry(jan, Kind.spent, 60000)]);
      expect((b.available, b.credit), (-1000000, -500000));
    });
  });

  test('Correcting a balance changes what was there at the start, not the entries', () {
    final entries = [entry(jan, Kind.spent, 250), entry(jan, Kind.spent, 100, side: Side.card), entry(jan.add(-3), Kind.spent, 70)];
    final fixed = accounts.corrected(entries, jan, available: 4800000, owed: 900000);
    final b = balancesOn(fixed, entries, jan);
    expect((b.available, b.owed), (4800000, 900000));
    expect(fixed.from, jan);
  });

  group('How much was used', () {
    test("the owner's rule: a purchase by card, and its bill the month after", () {
      final january = Use.of([entry(jan, Kind.spent, 1000, side: Side.card), entry(jan, Kind.spent, 300)]);
      expect((january.debit, january.credit, january.all), (30000, 100000, 130000));
      final february = Use.of([entry(jan.add(35), Kind.bill, 1000), entry(jan.add(35), Kind.spent, 200)]);
      expect((february.debit, february.credit, february.all), (120000, 0, 20000));
    });
    test('in the same month the bill is debit use, and all spending counts the purchase once', () {
      final u = Use.of([entry(jan, Kind.spent, 1000, side: Side.card), entry(jan, Kind.bill, 1000), entry(jan, Kind.income, 9000)]);
      expect((u.debit, u.credit, u.all, u.income), (100000, 100000, 100000, 900000));
    });
    test('money back lowers it', () {
      final u = Use.of([
        entry(jan, Kind.spent, 1000, side: Side.card),
        entry(jan, Kind.refund, 400, side: Side.card),
        entry(jan, Kind.spent, 50),
        entry(jan, Kind.refund, 20),
      ]);
      expect((u.debit, u.credit, u.all), (3000, 60000, 63000));
    });
    test('by months, also for entries from before the first balance', () {
      final months = useByMonth([
        entry(jan.add(-1), Kind.spent, 5),
        entry(jan, Kind.spent, 7),
        entry(jan.add(30), Kind.spent, 1),
        entry(jan.add(31), Kind.spent, 9),
      ], jan.add(40));
      expect(
        {for (final m in months.entries) m.key: m.value.debit},
        {Day.ymd(2026, 12, 1): 500, Day.ymd(2027, 1, 1): 800, Day.ymd(2027, 2, 1): 900},
      );
    });
    test('what is dated later is not used yet', () {
      expect(useByMonth([entry(jan.add(3), Kind.spent, 5)], jan), isEmpty);
    });
  });

  test('20,000 random entries give what counting them one by one gives', () {
    final random = Random(7), entries = <Entry>[], today = jan.add(700);
    var bank = accounts.bank!, owed = accounts.owed!;
    var debit = 0, credit = 0, all = 0;
    for (var i = 0; i < 20000; i++) {
      final day = jan.add(random.nextInt(900) - 100), kind = Kind.values[random.nextInt(4)], card = random.nextBool();
      final amount = random.nextInt(500000) + 1;
      entries.add(Entry(id: '$i', day: day, kind: kind, amount: amount, side: card ? Side.card : Side.debit, category: 'food', title: ''));
      if (day > today) continue;
      final counts = day >= jan;
      switch (kind) {
        case Kind.spent when card:
          if (counts) owed += amount;
          credit += amount;
          all += amount;
        case Kind.spent:
          if (counts) bank -= amount;
          debit += amount;
          all += amount;
        case Kind.refund when card:
          if (counts) owed -= amount;
          credit -= amount;
          all -= amount;
        case Kind.refund:
          if (counts) bank += amount;
          debit -= amount;
          all -= amount;
        case Kind.income:
          if (counts) bank += amount;
        case Kind.bill:
          if (counts) bank -= amount;
          if (counts) owed -= amount;
          debit += amount;
      }
    }
    final b = balancesOn(accounts, entries, today), months = useByMonth(entries, today).values;
    expect((b.available, b.owed), (bank, owed));
    int sum(int Function(Use) of) => months.fold(0, (a, u) => a + of(u));
    expect((sum((u) => u.debit), sum((u) => u.credit), sum((u) => u.all)), (debit, credit, all));
  });
}

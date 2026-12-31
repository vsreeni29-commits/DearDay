import 'dart:math';

import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/money/rules/categories.dart';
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
    test('with only the limit given, nothing was owed at the start and every use of the card counts', () {
      final only = Accounts(from: jan, limit: 4000000), used = [entry(jan, Kind.spent, 30, side: Side.card), entry(jan, Kind.spent, 20)];
      final b = balancesOn(only, used, jan);
      expect((b.available, b.owed, b.credit), (null, 3000, 3997000));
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

  group('What the card shows', () {
    test('what is available and the limit give what is owed', () {
      expect(cardFrom(available: 8800000, limit: 10000000), (limit: 10000000, owed: 1200000));
      expect(cardFrom(available: 10000000, limit: 10000000), (limit: 10000000, owed: 0));
      expect(cardFrom(available: -50000, limit: 10000000), (limit: 10000000, owed: 10050000));
    });
    test('one number alone is enough: nothing was owed then', () {
      expect(cardFrom(available: null, limit: 4000000), (limit: 4000000, owed: 0));
      expect(cardFrom(available: 4000000, limit: null), (limit: 4000000, owed: 0));
    });
    test('without a number there is no card', () => expect(cardFrom(available: null, limit: null), (limit: null, owed: null)));
  });

  group('The balance before and after an entry', () {
    /// The newest first, as the book gives them.
    Map<String, Closing> closings(List<Entry> oldestFirst, {Accounts? of, Day? today}) =>
        closingsOf(of ?? accounts, oldestFirst.reversed.toList(), today ?? jan.add(30));

    test('by debit the bank goes down, by card what is available on it', () {
      final snack = entry(jan, Kind.spent, 20, side: Side.card), bus = entry(jan, Kind.spent, 30), tea = entry(jan, Kind.spent, 10);
      final c = closings([snack, bus, tea]);
      expect(c[snack.id], (bank: null, card: (before: 9000000, after: 8998000)));
      expect(c[bus.id], (bank: (before: 5000000, after: 4997000), card: null));
      expect(c[tea.id], (bank: (before: 4997000, after: 4996000), card: null));
    });
    test('money in raises the bank, and a card bill moves both', () {
      final salary = entry(jan, Kind.income, 1000), bill = entry(jan, Kind.bill, 4000);
      final c = closings([salary, bill]);
      expect(c[salary.id], (bank: (before: 5000000, after: 5100000), card: null));
      expect(c[bill.id], (bank: (before: 5100000, after: 4700000), card: (before: 9000000, after: 9400000)));
    });
    test('one from before the first balance, or for a later day, has none', () {
      final old = entry(jan.add(-1), Kind.spent, 5), now = entry(jan, Kind.spent, 7), later = entry(jan.add(3), Kind.spent, 9);
      expect(closings([old, now, later], today: jan).keys, [now.id]);
      expect(closings([now], of: const Accounts()), isEmpty);
    });
    test('without a bank balance only the card is told, and the other way round', () {
      final a = entry(jan, Kind.spent, 5), b = entry(jan, Kind.spent, 5, side: Side.card), bill = entry(jan, Kind.bill, 5);
      final card = closings([a, b, bill], of: Accounts(from: jan, limit: 100000));
      expect(card, {b.id: (bank: null, card: (before: 100000, after: 99500)), bill.id: (bank: null, card: (before: 99500, after: 100000))});
      final bank = closings([a, b, bill], of: Accounts(from: jan, bank: 100000));
      expect(bank.keys, [a.id, bill.id]);
      expect(bank[bill.id], (bank: (before: 99500, after: 99000), card: null));
    });
  });

  group('Which way it went', () {
    test('income and money back come in, purchases and card bills go out', () {
      expect(
        {for (final k in Kind.values) k: k.way},
        {Kind.spent: Way.out, Kind.bill: Way.out, Kind.income: Way.into, Kind.refund: Way.into, Kind.saved: null, Kind.taken: null},
      );
    });
    test('money that came back is money in, and does not hide what was bought', () {
      final u = Use.of([
        entry(jan, Kind.spent, 1000, side: Side.card),
        entry(jan, Kind.refund, 400, side: Side.card),
        entry(jan, Kind.spent, 50),
        entry(jan, Kind.income, 900),
        entry(jan, Kind.bill, 600),
      ]);
      expect((u.moneyIn, u.moneyOut), (130000, 105000));
      expect((u.debit, u.credit), (65000, 60000), reason: 'what was used stays without what came back');
    });
  });

  group('How much was used', () {
    test('what went out is made of debit and credit card, each purchase once and no bill', () {
      final u = Use.of([
        entry(jan, Kind.spent, 3000),
        entry(jan, Kind.spent, 1000, side: Side.card),
        entry(jan, Kind.bill, 900),
        entry(jan, Kind.refund, 200),
        entry(jan, Kind.refund, 100, side: Side.card),
        entry(jan, Kind.income, 9000),
      ]);
      expect((u.outByDebit, u.outByCard, u.moneyOut), (300000, 100000, 400000), reason: 'what came back is money in');
      expect(u.moneyIn - u.moneyOut, 930000 - 400000);
    });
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
      final day = jan.add(random.nextInt(900) - 100), kind = Kind.values[random.nextInt(Kind.values.length)], card = random.nextBool();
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
        case Kind.saved:
          if (counts) bank -= amount;
        case Kind.taken:
          if (counts) bank += amount;
      }
    }
    final b = balancesOn(accounts, entries, today), months = useByMonth(entries, today).values;
    expect((b.available, b.owed), (bank, owed));

    // The chain of closing balances begins with the first balance, has no gaps, and ends with the balance of now.
    final sorted = [...entries]..sort((a, b) => b.day.compareTo(a.day)), closings = closingsOf(accounts, sorted, today);
    var (atBank, onCard) = (accounts.bank!, accounts.limit! - accounts.owed!);
    for (final e in sorted.reversed) {
      final c = closings[e.id];
      if (e.day < jan || e.day > today) {
        expect(c, isNull);
        continue;
      }
      expect((c!.bank != null, c.card != null), (e.bankChange != 0, e.owedChange != 0));
      if (c.bank case final step?) {
        expect((step.before, step.after), (atBank, atBank += e.bankChange));
      }
      if (c.card case final step?) {
        expect((step.before, step.after), (onCard, onCard -= e.owedChange));
      }
    }
    expect((atBank, onCard), (b.available, b.credit));
    int sum(int Function(Use) of) => months.fold(0, (a, u) => a + of(u));
    expect((sum((u) => u.debit), sum((u) => u.credit), sum((u) => u.all)), (debit, credit, all));
  });

  group('Money for a goal that is kept elsewhere', () {
    Entry e(String id, Kind kind, int rupees) =>
        Entry(id: id, day: Day.ymd(2027, 1, 2), kind: kind, amount: rupees * 100, side: Side.card, category: goalCategory, goal: 'car');
    final all = [e('back', Kind.taken, 2000), e('put', Kind.saved, 12500)], today = Day.ymd(2027, 1, 3);
    final accounts = Accounts(from: Day.ymd(2027, 1, 1), bank: 5000000, owed: 100000, limit: 1000000);

    test('leaves the bank and comes back to it, never the card', () {
      final b = balancesOn(accounts, all, today);
      expect((b.available, b.owed), (5000000 - 1250000 + 200000, 100000));
      final steps = closingsOf(accounts, all, today);
      expect(steps['put'], (bank: (before: 5000000, after: 3750000), card: null));
      expect(steps['back'], (bank: (before: 3750000, after: 3950000), card: null));
    });
    test('is neither money in nor money out, and in no part of the chart', () {
      final use = Use.of(all);
      expect((use.moneyIn, use.moneyOut, use.debit, use.credit, use.all), (0, 0, 0, 0, 0));
      expect((Kind.saved.way, Kind.taken.way), (null, null));
    });
    test('has a category of its own that no other entry is offered', () {
      final own = standardCategories.firstWhere((c) => c.id == goalCategory);
      expect(
        [
          for (final k in Kind.values)
            if (fits(own, k)) k,
        ],
        [Kind.saved, Kind.taken],
      );
      expect(
        [
          for (final c in standardCategories)
            if (fits(c, Kind.saved)) c.id,
        ],
        [goalCategory],
      );
      expect(categoryFor('money for my goals', Kind.spent, standardCategories), isNot(goalCategory));
    });
  });
}

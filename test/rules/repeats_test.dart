import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:flutter_test/flutter_test.dart';

Day d(int y, int m, int day) => Day.ymd(y, m, day);
Repeat repeat({int day = 5, int every = 1, Day? since, Day? until, bool varies = false, int amount = 1500000}) {
  final from = since ?? d(2027, 1, 1);
  return Repeat(
    id: 'r',
    title: 'Home loan',
    category: 'loans',
    kind: Kind.spent,
    amount: amount,
    dayOfMonth: day,
    every: every,
    month: monthOf(from),
    since: from,
    until: until,
    varies: varies,
  );
}

void main() {
  List<Day> days(Repeat r, Day today, [Set<int> used = const {}]) => [for (final x in dueBy(r, used, today)) x.day];

  group('Due dates', () {
    test('come up to and including today', () {
      expect(days(repeat(), d(2027, 1, 4)), isEmpty);
      expect(days(repeat(), d(2027, 1, 5)), [d(2027, 1, 5)]);
      expect(days(repeat(), d(2027, 3, 5)), [d(2027, 1, 5), d(2027, 2, 5), d(2027, 3, 5)]);
    });
    test('the 31st is the last day of a shorter month, also in a leap year', () {
      expect(days(repeat(day: 31), d(2027, 4, 30)), [d(2027, 1, 31), d(2027, 2, 28), d(2027, 3, 31), d(2027, 4, 30)]);
      expect(days(repeat(day: 30, since: d(2028, 2, 1)), d(2028, 3, 1)), [d(2028, 2, 29)]);
    });
    test('nothing before the day it began', () {
      expect(days(repeat(since: d(2027, 1, 6)), d(2027, 2, 5)), [d(2027, 2, 5)]);
    });
    test('nothing after its last day', () {
      expect(days(repeat(until: d(2027, 2, 5)), d(2027, 9, 1)), [d(2027, 1, 5), d(2027, 2, 5)]);
      expect(days(repeat(until: d(2027, 2, 4)), d(2027, 9, 1)), [d(2027, 1, 5)]);
    });
    test('every 3 months and every year', () {
      expect(days(repeat(every: 3), d(2027, 12, 31)), [d(2027, 1, 5), d(2027, 4, 5), d(2027, 7, 5), d(2027, 10, 5)]);
      expect(days(repeat(every: 12), d(2029, 1, 5)), [d(2027, 1, 5), d(2028, 1, 5), d(2029, 1, 5)]);
    });
    test('a month that was entered, left out or moved is not due again', () {
      expect(days(repeat(), d(2027, 3, 31), {monthOf(d(2027, 2, 1))}), [d(2027, 1, 5), d(2027, 3, 5)]);
    });
    test('after ten years away every month is there once', () {
      final all = days(repeat(day: 31), d(2036, 12, 31));
      expect(all.length, 120);
      expect({for (final x in all) monthOf(x)}.length, 120);
    });
  });

  group('A payday that changes', () {
    test('to later in a month that was paid already does not pay twice', () {
      final r = repeat(day: 28, since: d(2027, 1, 10));
      expect(days(r, d(2027, 2, 28), {monthOf(d(2027, 1, 1))}), [d(2027, 2, 28)]);
    });
    test('to a day that has passed starts next month', () {
      expect(nextDue(repeat(day: 1, since: d(2027, 1, 15)), const {}, d(2027, 1, 15))!.day, d(2027, 2, 1));
    });
  });

  group('The next date', () {
    test('is today when today is still open', () => expect(nextDue(repeat(), const {}, d(2027, 1, 5))!.day, d(2027, 1, 5)));
    test('skips what was entered ahead', () {
      expect(nextDue(repeat(), {monthOf(d(2027, 1, 1))}, d(2027, 1, 2))!.day, d(2027, 2, 5));
    });
    test('is none when it has ended', () => expect(nextDue(repeat(until: d(2027, 1, 31)), const {}, d(2027, 2, 1)), null));
    test('waits for the right month when it comes every six months', () {
      expect(nextDue(repeat(every: 6), {monthOf(d(2027, 1, 1))}, d(2027, 1, 20))!.day, d(2027, 7, 5));
    });
  });

  group('What enters itself and what waits', () {
    test('a fixed amount enters itself', () {
      final x = dueBy(repeat(), const {}, d(2027, 1, 5)).single;
      final e = x.entry('new');
      expect(
        (e.id, e.day, e.kind, e.amount, e.side, e.title, e.repeat, e.minute),
        ('new', d(2027, 1, 5), Kind.spent, 1500000, Side.debit, 'Home loan', 'r', null),
      );
    });
  });

  group('The card bill', () {
    final accounts = Accounts(from: d(2027, 1, 1), bank: 0, owed: 100, limit: 1000, dueDay: 5);
    Entry paid(Day day) => Entry(id: '$day', day: day, kind: Kind.bill, amount: 100);
    test('is due on the next such date', () {
      expect(billDue(accounts, const [], d(2027, 1, 1)), d(2027, 1, 5));
      expect(billDue(accounts, const [], d(2027, 1, 5)), d(2027, 1, 5));
    });
    test('stays due for a while when it was not paid', () => expect(billDue(accounts, const [], d(2027, 1, 9)), d(2027, 1, 5)));
    test('then the next one is', () => expect(billDue(accounts, const [], d(2027, 1, 20)), d(2027, 2, 5)));
    test('once paid, early, on time, late or in two parts, the next one is due', () {
      for (final days in [
        [d(2027, 1, 2)],
        [d(2027, 1, 5)],
        [d(2027, 1, 9)],
        [d(2027, 1, 2), d(2027, 1, 4)],
      ]) {
        expect(billDue(accounts, [for (final x in days) paid(x)], d(2027, 1, 10)), d(2027, 2, 5), reason: '$days');
      }
    });
    test('a payment does not cover the month after', () {
      expect(billDue(accounts, [paid(d(2027, 1, 9))], d(2027, 2, 1)), d(2027, 2, 5));
      expect(billDue(accounts, [paid(d(2027, 1, 9))], d(2027, 2, 5)), d(2027, 2, 5));
    });
    test('one from before the first balance is not asked about', () {
      final late = Accounts(from: d(2027, 1, 7), bank: 0, owed: 100, limit: 1000, dueDay: 5);
      expect(billDue(late, const [], d(2027, 1, 8)), d(2027, 2, 5));
    });
    test('without a due day there is none', () => expect(billDue(Accounts(from: d(2027, 1, 1)), const [], d(2027, 1, 1)), null));
    test('on the last day of short months', () {
      final end = Accounts(from: d(2027, 1, 1), bank: 0, owed: 100, limit: 1000, dueDay: 31);
      expect(billDue(end, [paid(d(2027, 1, 30))], d(2027, 2, 27)), d(2027, 2, 28));
    });

    group('has a reminder', () {
      DateTime? at(DateTime now, {List<Entry> entries = const [], Accounts? a}) => billReminder(a ?? accounts, entries, now)?.at;
      test('three days before at nine in the morning', () {
        expect(at(DateTime(2027, 1, 1, 12)), DateTime(2027, 1, 2, 9));
        final r = billReminder(accounts, const [], DateTime(2027, 1, 1, 12))!;
        expect(r.title, '💳 Credit card bill due on 5 January');
        expect(r.body, '₹1 is owed. After paying it, press "I paid the bill" in Dear Day.');
      });
      test('for the next bill once that moment has passed', () => expect(at(DateTime(2027, 1, 2, 9)), DateTime(2027, 2, 2, 9)));
      test('for the next bill once this one is paid', () {
        expect(at(DateTime(2027, 1, 1, 12), entries: [paid(d(2027, 1, 1)), _bought(d(2027, 1, 1))]), DateTime(2027, 2, 2, 9));
      });
      test('none when nothing is owed', () => expect(at(DateTime(2027, 1, 1, 12), entries: [paid(d(2027, 1, 1))]), null));
      test('with another number when the amount changes, so the old one is replaced', () {
        final now = DateTime(2027, 1, 1, 12);
        expect(billReminder(accounts, [_bought(d(2027, 1, 1))], now)!.id, isNot(billReminder(accounts, const [], now)!.id));
        expect(billReminder(accounts, const [], now)!.id, billReminder(accounts, const [], now)!.id);
      });
    });
  });

  group('The same thing twice', () {
    final salary = Repeat(
      id: 's',
      title: 'Salary',
      category: 'salary',
      kind: Kind.income,
      amount: 8500000,
      dayOfMonth: 1,
      month: monthOf(d(2027, 1, 1)),
      since: d(2027, 1, 1),
    );
    Entry come(Day day, {String id = 'x', int amount = 8500000, String? repeat}) =>
        Entry(id: id, day: day, kind: Kind.income, amount: amount, category: 'salary', title: 'Salary', repeat: repeat);
    Twin? twin(Entry e, {List<Entry> entries = const [], Set<int> used = const {}}) =>
        twinOf(e, entries, [(repeat: salary, used: used)], e.day);

    test('salary spoken shortly before it enters itself', () {
      expect(twin(come(d(2027, 1, 30)))?.due?.day, d(2027, 2, 1));
      expect(twin(come(d(2027, 1, 20))), null, reason: 'too long before');
      expect(twin(come(d(2027, 1, 30), amount: 500000)), null, reason: 'another amount');
      expect(twin(come(d(2027, 1, 30), amount: 8420000))?.due?.day, d(2027, 2, 1), reason: 'nearly the same amount');
    });
    test('and shortly after it entered itself', () {
      final own = come(d(2027, 1, 1), id: 'own', repeat: 's');
      expect(twin(come(d(2027, 1, 2)), entries: [own], used: {monthOf(d(2027, 1, 1))})?.entry?.id, 'own');
    });
    test('a bill whose amount changes, by its name', () {
      final power = repeat(varies: true, amount: 90000);
      Entry spent(String title) => Entry(id: 'x', day: d(2027, 1, 7), kind: Kind.spent, amount: 240000, category: 'loans', title: title);
      expect(twinOf(spent('home things'), const [], [(repeat: power, used: const {})], d(2027, 1, 7))?.due?.day, d(2027, 1, 5));
      expect(twinOf(spent('Phone'), const [], [(repeat: power, used: const {})], d(2027, 1, 7)), null);
      expect(
        twinOf(spent('Home loan'), const [], [
          (repeat: power, used: {monthOf(d(2027, 1, 1))}),
        ], d(2027, 1, 7)),
        null,
      );
    });
    test('two purchases of the same amount are two purchases, unless everything is the same', () {
      Entry lunch(String id, int minute) => Entry(
        id: id,
        day: d(2027, 1, 1),
        minute: minute,
        kind: Kind.spent,
        amount: 25000,
        side: Side.card,
        category: 'food',
        title: 'Lunch',
      );
      expect(twinOf(lunch('b', 780), [lunch('a', 780)], const [], d(2027, 1, 1))?.entry?.id, 'a');
      expect(twinOf(lunch('b', 900), [lunch('a', 780)], const [], d(2027, 1, 1)), null);
      expect(twinOf(lunch('a', 780), [lunch('a', 780)], const [], d(2027, 1, 1)), null, reason: 'being changed');
    });
  });

  group('An entry made by hand before the repeat was set up', () {
    final day = d(2027, 1, 5);
    Repeat rent({int amount = 2000000, bool varies = false}) => Repeat(
      id: 'rent',
      title: 'Rent',
      category: 'rent',
      kind: Kind.spent,
      amount: amount,
      dayOfMonth: 5,
      month: monthOf(day),
      since: day,
      varies: varies,
    );
    Entry by({int amount = 2000000, Day? on, String category = 'rent', String title = 'Rent', Side side = Side.debit, String? repeat}) =>
        Entry(
          id: 'e',
          day: on ?? day,
          minute: 600,
          kind: Kind.spent,
          amount: amount,
          side: side,
          category: category,
          title: title,
          repeat: repeat,
        );
    Entry? found(Entry e, [Repeat? r]) => madeByHand(dueBy(r ?? rent(), const {}, day).single, [e]);

    test('is found, so it is not entered again', () {
      expect(found(by())?.id, 'e');
      expect(found(by(on: day.add(-3), amount: 2050000))?.id, 'e');
      expect(found(by(amount: 90000), rent(amount: 50000, varies: true))?.id, 'e', reason: 'the amount changes and the name is the same');
    });
    test('something else is left alone', () {
      for (final other in [by(on: day.add(-9)), by(amount: 3000000), by(category: 'food'), by(side: Side.card), by(repeat: 'other')]) {
        expect(found(other), isNull);
      }
      expect(found(by(title: 'Maid', amount: 90000), rent(amount: 50000, varies: true)), isNull);
    });
  });

  test('a last amount belongs to the last one only', () {
    final r = Repeat(
      id: 'r',
      title: 'Home loan',
      category: 'loans',
      kind: Kind.spent,
      amount: 1000000,
      dayOfMonth: 31,
      month: monthOf(d(2027, 1, 1)),
      since: d(2027, 1, 1),
      until: d(2027, 2, 28),
      last: 421050,
    );
    final all = dueBy(r, const {}, d(2027, 9, 1));
    expect([for (final x in all) (x.day, x.entry('').amount)], [(d(2027, 1, 31), 1000000), (d(2027, 2, 28), 421050)]);
    expect(all.last.entry('', amount: 5).amount, 5);
  });
}

Entry _bought(Day day) => Entry(id: 'b$day', day: day, kind: Kind.spent, amount: 700, side: Side.card);

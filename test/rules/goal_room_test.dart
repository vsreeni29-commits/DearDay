import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/goals/rules/room.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:flutter_test/flutter_test.dart';

Day d(int y, int m, int day) => Day.ymd(y, m, day);
int m(int y, int month) => monthOf(d(y, month, 1));

Repeat repeat(
  String id,
  int rupees, {
  int day = 5,
  String category = 'bills',
  Kind kind = Kind.spent,
  int every = 1,
  Day? since,
  Day? until,
}) => Repeat(
  id: id,
  title: id,
  category: category,
  kind: kind,
  amount: rupees * 100,
  dayOfMonth: day,
  every: every,
  month: monthOf(since ?? d(2027, 1, 1)),
  since: since ?? d(2027, 1, 1),
  until: until,
);
Entry entry(
  Day day,
  int rupees, {
  Kind kind = Kind.spent,
  Side side = Side.debit,
  String category = 'food',
  String title = '',
  String? repeat,
  String? goal,
}) => Entry(
  id: '$day$rupees$kind$category$title',
  day: day,
  kind: kind,
  side: side,
  amount: rupees * 100,
  category: category,
  title: title,
  repeat: repeat,
  goal: goal,
);

void main() {
  group('Everyday spending', () {
    Everyday of(List<Entry> entries, Day today, {List<Repeat> repeats = const [], Day? from, int? rough}) =>
        everydayOf(entries, repeats, today: today, from: from, rough: rough == null ? null : rough * 100);
    final months = [entry(d(2027, 1, 9), 9000), entry(d(2027, 2, 9), 10000), entry(d(2027, 3, 9), 15000), entry(d(2027, 4, 9), 35000)];

    test('is the average of the last three full months', () {
      final e = of(months, d(2027, 5, 10), from: d(2027, 1, 1));
      expect((e.each, e.basis), (2000000, Basis.average));
      expect(e.months, [m(2027, 2), m(2027, 3), m(2027, 4)]);
    });
    test('is the running month as soon as that is higher', () {
      final e = of([...months, entry(d(2027, 5, 2), 20000)], d(2027, 5, 10), from: d(2027, 1, 1));
      expect((e.each, e.basis), (2000000, Basis.average), reason: 'not higher yet');
      final more = of([...months, entry(d(2027, 5, 2), 20001)], d(2027, 5, 10), from: d(2027, 1, 1));
      expect((more.each, more.basis, more.average), (2000100, Basis.running, 2000000));
    });
    test('is what the owner says until the first full month is over, or more when more is spent', () {
      final little = [entry(d(2027, 1, 20), 4000)];
      expect(of(little, d(2027, 1, 25), from: d(2027, 1, 15), rough: 18000).basis, Basis.rough);
      expect(of(little, d(2027, 1, 25), from: d(2027, 1, 15), rough: 18000).each, 1800000);
      expect(of(little, d(2027, 1, 25), from: d(2027, 1, 15), rough: 3000).each, 400000);
      expect(of(little, d(2027, 1, 25), from: d(2027, 1, 15), rough: 3000).basis, Basis.running);
      final after = of([...little, entry(d(2027, 2, 3), 12000)], d(2027, 3, 1), from: d(2027, 1, 15), rough: 18000);
      expect((after.each, after.basis), (1200000, Basis.average));
      expect(after.months, [m(2027, 2)]);
    });
    test('is not known when nothing was spent and nothing said', () {
      expect(of(const [], d(2027, 1, 25)).basis, Basis.none);
      expect(of(const [], d(2027, 1, 25)).each, 0);
      expect(of([entry(d(2027, 1, 20), 50)], d(2027, 1, 25)).basis, Basis.running);
    });
    test('leaves out a month in which nothing was logged, because that would make life look cheap', () {
      final e = of([entry(d(2027, 2, 9), 10000), entry(d(2027, 4, 9), 20000)], d(2027, 5, 1), from: d(2027, 2, 1));
      expect(e.each, 1500000);
      expect(e.months, [m(2027, 2), m(2027, 4)]);
    });
    test('counts debit and credit card once, less what came back, and no bill, no goal and no recurring payment', () {
      final e = of(
        [
          entry(d(2027, 2, 3), 1000),
          entry(d(2027, 2, 4), 2000, side: Side.card),
          entry(d(2027, 2, 9), 2000, kind: Kind.bill),
          entry(d(2027, 2, 10), 500, kind: Kind.refund),
          entry(d(2027, 2, 5), 15000, category: loanCategory, repeat: 'emi'),
          entry(d(2027, 2, 6), 700, category: 'bills', repeat: 'gone'),
          entry(d(2027, 2, 7), 50000, category: loanCategory, goal: 'home'),
          entry(d(2027, 2, 8), 12500, kind: Kind.saved, goal: 'car'),
          entry(d(2027, 2, 1), 85000, kind: Kind.income),
        ],
        d(2027, 3, 10),
        from: d(2027, 2, 1),
      );
      expect(e.each, 250000);
    });
    test('does not count a payment again that was made by hand before it became recurring', () {
      final rent = repeat('Rent', 22000, category: 'rent', since: d(2027, 3, 5));
      final entries = [
        entry(d(2027, 2, 6), 22000, category: 'rent'),
        entry(d(2027, 2, 9), 3000),
        entry(d(2027, 2, 20), 21500, category: 'rent', title: 'Deposit'),
      ];
      expect(
        of(entries, d(2027, 3, 10), repeats: [rent], from: d(2027, 2, 1)).each,
        2450000,
        reason: 'the deposit is another payment',
      );
      expect(of(entries, d(2027, 3, 10), from: d(2027, 2, 1)).each, 4650000);
    });
    test('counts an entry like a recurring one when that month has the recurring one too', () {
      final milk = repeat('Milk', 1500, category: 'food', since: d(2027, 2, 5));
      final entries = [entry(d(2027, 2, 5), 1500, repeat: 'Milk'), entry(d(2027, 2, 6), 1450, title: 'Supermarket')];
      expect(of(entries, d(2027, 3, 10), repeats: [milk], from: d(2027, 2, 1)).each, 145000);
    });
    test('is never below zero, when more came back than was spent', () {
      final e = of([entry(d(2027, 2, 9), 100), entry(d(2027, 2, 10), 900, kind: Kind.refund)], d(2027, 3, 1), from: d(2027, 2, 1));
      expect((e.each, e.basis), (0, Basis.average));
    });
  });

  group('What is left each month', () {
    final salary = repeat('salary', 85000, category: salaryCategory, kind: Kind.income, day: 1);
    Room room(List<Repeat> repeats, {int everyday = 0, Day? today}) =>
        Room(repeats, everyday: everyday * 100, today: today ?? d(2027, 1, 10));
    int? left(Room r, int month, [Set<String> without = const {}]) => switch (r.left(month, without: without)) {
      final paise? => paise ~/ 100,
      null => null,
    };

    test('is what comes in, less every recurring payment and everyday spending', () {
      final r = room([salary, repeat('rent', 22000), repeat('emi', 15000, category: loanCategory)], everyday: 20000);
      expect(left(r, m(2027, 2)), 28000);
      expect(left(r, m(2027, 2), {'emi'}), 43000, reason: 'a goal takes care of it');
    });
    test('is not known without anything that comes in every month', () {
      expect(left(room([repeat('rent', 22000)]), m(2027, 2)), isNull);
      expect(left(room([repeat('bonus', 90000, kind: Kind.income, every: 12)]), m(2027, 2)), isNull);
    });
    test('spreads what comes less often, also before its first date', () {
      final r = room([salary, repeat('insurance', 12000, every: 12, since: d(2027, 11, 5))]);
      expect([left(r, m(2027, 2)), left(r, m(2027, 12))], [84000, 84000]);
    });
    test('grows when a payment ends, and shrinks when one begins', () {
      final r = room([salary, repeat('phone', 5000, until: d(2027, 4, 5)), repeat('school', 8000, since: d(2027, 6, 5))]);
      expect(
        [
          for (final k in [3, 4, 5, 6]) left(r, m(2027, k)),
        ],
        [80000, 80000, 85000, 77000],
      );
    });
    test('counts the running month as a whole, whatever day it is and whatever was entered already', () {
      final late_ = d(2027, 1, 28);
      final r = room([
        repeat('salary', 85000, kind: Kind.income, day: 1, since: d(2027, 1, 28)),
        repeat('rent', 22000, since: d(2027, 1, 28)),
      ], today: late_);
      expect([left(r, m(2027, 1)), left(r, m(2027, 2))], [63000, 63000]);
    });
    test('can be below zero, when more goes out than comes in', () {
      expect(left(room([salary], everyday: 90000), m(2027, 2)), -5000);
    });
    test('knows a salary that ends', () {
      final r = room([repeat('salary', 85000, kind: Kind.income, day: 1, until: d(2027, 3, 1))]);
      expect([left(r, m(2027, 3)), left(r, m(2027, 4))], [85000, 0]);
      expect(left(room([repeat('salary', 85000, kind: Kind.income, day: 1, until: d(2027, 1, 1))]), m(2027, 2)), isNull);
    });
  });
}

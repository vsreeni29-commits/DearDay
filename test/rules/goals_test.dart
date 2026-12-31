import 'dart:math';

import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/goals/rules/forecast.dart';
import 'package:dear_day/goals/rules/goal.dart';
import 'package:flutter_test/flutter_test.dart';

Day d(int y, int m, int day) => Day.ymd(y, m, day);
int m(int y, int month) => monthOf(d(y, month, 1));
int r(num rupees) => (rupees * 100).round();
final dec31 = d(2026, 12, 31);

Saving saving(
  String id,
  num target,
  num monthly, {
  Day? from,
  num start = 0,
  bool elsewhere = false,
  double rate = 0,
  int? by,
  Day? closed,
}) => Saving(
  id: id,
  name: id,
  emoji: '⭐',
  from: from ?? dec31,
  start: r(start),
  target: r(target),
  monthly: r(monthly),
  elsewhere: elsewhere,
  rate: (rate * 1000).round(),
  by: by,
  closed: closed,
);

Loan loan(String id, num owed, num emi, {Day? from, double rate = 0, int dueDay = 5, num extra = 0}) => Loan(
  id: id,
  name: id,
  emoji: '🏦',
  from: from ?? dec31,
  start: r(owed),
  whole: r(owed),
  monthly: r(emi),
  extra: r(extra),
  rate: (rate * 1000).round(),
  dueDay: dueDay,
);

/// Nothing has happened yet.
List<Standing> fresh(List<Goal> goals, [Day? today]) => [for (final g in goals) standingOf(g, today: today ?? dec31)];

GoalPlan plan(List<Standing> all, [Day? today, int askDay = 2]) => GoalPlan(all, today: today ?? dec31, askDay: askDay);

/// "2029-11" for every goal, "never" where there is no end.
Map<String, String> dates(List<Standing> all, {Day? today, int askDay = 2, bool share = true}) => {
  for (final MapEntry(:key, :value) in plan(all, today, askDay).forecast(share: share).tracks.entries)
    key: value.reached == null ? 'never' : '${value.reached! ~/ 12}-${'${value.reached! % 12 + 1}'.padLeft(2, '0')}',
};

void main() {
  group('The example of the specification', () {
    final goals = [loan('loan', 360000, 15000), saving('car', 600000, 12500)];
    test('the car is reached in November 2029, and in December 2030 without the freed EMI', () {
      expect(dates(fresh(goals)), {'loan': '2028-12', 'car': '2029-11'});
      expect(dates(fresh(goals), share: false), {'loan': '2028-12', 'car': '2030-12'});
    });
    test('it is the same when the car stands first', () {
      expect(dates(fresh([goals[1], goals[0]])), {'loan': '2028-12', 'car': '2029-11'});
    });
    test('what the car gets each month is seen month by month', () {
      final f = plan(fresh(goals)).forecast(), car = f.of('car').given;
      expect(f.now, m(2026, 12));
      expect(car[0], 0, reason: 'December is over');
      expect({for (var i = 1; i <= 24; i++) car[i]}, {r(12500)});
      expect(car[25], r(27500));
      expect(car[35], r(25000), reason: 'the last month needs less');
      expect(f.of('loan').next, 'car');
      expect(f.of('car').next, isNull);
    });
  });

  group('A loan', () {
    test('is paid on a reducing balance, rounded once a month to the nearest paisa', () {
      // 1,00,000 at 12 percent: 1,000 interest in the first month, then 1 percent of what is left.
      final l = loan('l', 100000, 10000, rate: 12);
      expect(interestOf(r(100000), 12000), r(1000));
      expect(interestOf(1, 12000), 0);
      expect(interestOf(50, 12000), 1, reason: 'half a paisa is rounded up');
      Standing on(Day today, List<Paid> paid) => standingOf(l, paid: paid, today: today);
      expect(on(d(2027, 1, 4), []).amount, r(100000));
      expect(on(d(2027, 1, 5), []).amount, r(101000));
      expect(on(d(2027, 1, 5), [(day: d(2027, 1, 5), amount: r(10000))]).amount, r(91000));
      final feb = on(d(2027, 2, 5), [
        for (final month in [1, 2]) (day: d(2027, month, 5), amount: r(10000)),
      ]);
      expect(feb.amount, r(81910));
      expect(feb.reached, isNull);
      expect(feb.pays, m(2027, 3));
    });
    test('ends when nothing is owed, with a smaller last EMI', () {
      final s = standingOf(loan('l', 25000, 10000), today: dec31);
      expect(lastEmi(s, today: dec31), (day: d(2027, 3, 5), amount: r(5000)));
      expect(dates([s]), {'l': '2027-03'});
      final twelve = standingOf(loan('l', 100000, 10000, rate: 12), today: dec31), last = lastEmi(twelve, today: dec31)!;
      expect(last.day, d(2027, 11, 5));
      // 1,00,000 grown by 1 percent eleven times, minus each EMI grown as long as it was paid earlier.
      expect(last.amount / 100, closeTo(100000 * pow(1.01, 11) - 10000 * (pow(1.01, 11) - 1.01) / .01, .1));
      expect(plan([twelve]).forecast().of('l').interest, 10 * r(10000) + last.amount - r(100000));
    });
    test('never ends when the EMI does not cover the interest', () {
      for (final emi in [999, 1000]) {
        final s = standingOf(loan('l', 100000, emi, rate: 12), today: dec31);
        expect(dates([s]), {'l': 'never'});
        expect(lastEmi(s, today: dec31), isNull);
      }
      expect(dates(fresh([loan('l', 100000, 1010, rate: 12)])), isNot({'l': 'never'}));
    });
    test('an extra payment keeps the EMI and ends it sooner', () {
      final l = loan('l', 300000, 10000, rate: 9), before = dates(fresh([l]));
      final paid = standingOf(l, paid: [(day: d(2027, 1, 2), amount: r(100000))], today: d(2027, 1, 3));
      expect(paid.amount, r(200000));
      expect(before, {'l': '2029-11'});
      expect(dates([paid], today: d(2027, 1, 3)), {'l': '2028-10'});
    });
    test('a planned extra every month is counted', () {
      expect(dates(fresh([loan('l', 120000, 10000)])), {'l': '2027-12'});
      expect(dates(fresh([loan('l', 120000, 10000, extra: 5000)])), {'l': '2027-08'});
      expect(
        lastEmi(standingOf(loan('l', 120000, 10000, extra: 5000), today: dec31), today: dec31)!.day,
        d(2027, 12, 5),
        reason: 'not paid yet',
      );
    });
    test('a failed EMI makes it end later', () {
      final l = loan('l', 60000, 10000), today = d(2027, 2, 10);
      expect(
        dates([
          standingOf(l, paid: [(day: d(2027, 1, 5), amount: r(10000)), (day: d(2027, 2, 5), amount: r(10000))], today: today),
        ], today: today),
        {'l': '2027-06'},
      );
      expect(
        dates([
          standingOf(l, emis: [(day: d(2027, 1, 5), amount: r(10000))], today: today),
        ], today: today),
        {'l': '2027-07'},
      );
    });
    test('payments of the day it was written down count, earlier ones are in the balance', () {
      final l = loan('l', 60000, 10000, from: d(2027, 1, 10));
      expect(
        standingOf(l, paid: [(day: d(2027, 1, 5), amount: r(10000)), (day: d(2027, 1, 10), amount: r(500))], today: d(2027, 1, 10)).amount,
        r(59500),
      );
    });
    test('interest goes on while the first EMI is still months away', () {
      final l = loan('l', 100000, 60000, rate: 12), s = standingOf(l, today: dec31, nextEmi: m(2027, 3));
      expect(lastEmi(s, today: dec31), (
        day: d(2027, 4, 5),
        amount: r(100000 * 1.01 * 1.01 * 1.01) - r(60000) + interestOf(r(100000 * 1.01 * 1.01 * 1.01) - r(60000), 12000),
      ));
    });
    test('due on the 31st, it is due on the last day of a shorter month', () {
      final s = standingOf(loan('l', 100000, 10000, rate: 12, dueDay: 31, from: d(2027, 1, 31)), today: d(2027, 2, 28));
      expect(s.amount, r(101000));
      expect(s.pays, m(2027, 3));
    });
    test('knows when it was over', () {
      final l = loan('l', 15000, 10000);
      final s = standingOf(
        l,
        paid: [
          for (final k in [1, 2, 3]) (day: d(2027, k, 5), amount: r(10000)),
        ],
        today: d(2027, 6, 1),
      );
      expect((s.amount, s.reached), (0, d(2027, 2, 5)));
    });
  });

  group('A saving goal', () {
    test('counts from the next of the owner\'s days, whatever day it is made', () {
      final g = saving('trip', 30000, 10000, from: d(2027, 1, 10));
      expect(dates(fresh([g], d(2027, 1, 10)), today: d(2027, 1, 10), askDay: 2), {'trip': '2027-04'});
      expect(dates(fresh([g], d(2027, 1, 10)), today: d(2027, 1, 10), askDay: 20), {'trip': '2027-03'});
      expect(dates(fresh([g], d(2027, 1, 10)), today: d(2027, 1, 10), askDay: 10), {'trip': '2027-04'}, reason: 'made on that very day');
    });
    test('a month that was answered does not come again, and one that was not is still to come', () {
      final g = saving('trip', 30000, 10000, elsewhere: true), today = d(2027, 1, 15);
      final paid = [(day: d(2027, 1, 2), amount: r(10000))];
      expect(
        dates([
          standingOf(g, paid: paid, answered: {m(2027, 1)}, today: today),
        ], today: today),
        {'trip': '2027-03'},
      );
      expect(dates([standingOf(g, today: today)], today: today), {'trip': '2027-03'});
      expect(
        dates([
          standingOf(g, answered: {m(2027, 1)}, today: today),
        ], today: today),
        {'trip': '2027-04'},
        reason: 'not this month',
      );
    });
    test('money can be taken out, and it is not reached any more', () {
      final g = saving('trip', 30000, 10000, start: 25000);
      final s = standingOf(g, inside: [(day: d(2027, 1, 2), amount: r(5000))], today: d(2027, 1, 3));
      expect((s.there, s.reached), (r(30000), d(2027, 1, 2)));
      final out = standingOf(
        g,
        inside: [(day: d(2027, 1, 2), amount: r(5000)), (day: d(2027, 1, 4), amount: -r(1000))],
        today: d(2027, 1, 5),
      );
      expect((out.there, out.reached, out.left), (r(29000), null, r(1000)));
    });
    test('earns nothing, unless a rate is entered', () {
      final g = saving('fd', 200000, 0, start: 100000, elsewhere: true);
      expect(dates(fresh([g])), {'fd': 'never'});
      final s = standingOf(saving('fd', 200000, 0, start: 100000, elsewhere: true, rate: 6), today: d(2027, 2, 1));
      expect(s.there, r(100000 * 1.005 * 1.005));
      expect(dates([s], today: d(2027, 2, 1)), {'fd': '2038-07'});
    });
    test('only what is kept elsewhere earns', () {
      final s = standingOf(
        saving('fd', 200000, 0, start: 100000, elsewhere: true, rate: 6),
        inside: [(day: dec31, amount: r(50000))],
        today: d(2027, 1, 1),
      );
      expect((s.amount, s.inside), (r(100500), r(50000)));
    });
    test('that was reached from the start is reached', () {
      expect(dates(fresh([saving('a', 1000, 100, start: 1000)])), {'a': '2026-12'});
    });
    test('put away before it was full, its monthly amount is free', () {
      final all = fresh([saving('a', 10000, 500, closed: dec31), saving('b', 6000, 500)]);
      expect(all.first.reached, dec31);
      expect(dates(all)['b'], '2027-06');
    });
  });

  group('Free money', () {
    test('goes to the highest goal that is not reached, not to the next one below', () {
      final all = fresh([saving('top', 120000, 1000), loan('loan', 20000, 10000), saving('below', 120000, 1000)]);
      final f = plan(all).forecast();
      expect(f.of('loan').next, 'top');
      expect(f.of('top').given[3], r(11000));
      expect(f.of('below').given[3], r(1000));
    });
    test('what a goal does not need goes to the next one in the same month', () {
      final f = plan(fresh([saving('a', 2000, 5000), saving('b', 100000, 1000), saving('c', 9000, 1000)])).forecast();
      expect((f.of('a').given[1], f.of('b').given[1], f.of('c').given[1]), (r(2000), r(4000), r(1000)));
      expect((f.of('b').given[2], f.of('c').given[2]), (r(6000), r(1000)));
    });
    test('the rest of a last EMI goes on the same month when the owner\'s day is still to come', () {
      List<Goal> goals(int dueDay) => [loan('loan', 4000, 10000, dueDay: dueDay), saving('car', 100000, 1000)];
      expect(plan(fresh(goals(1))).forecast().of('car').given.sublist(1, 3), [r(7000), r(11000)]);
      expect(plan(fresh(goals(3))).forecast().of('car').given.sublist(1, 3), [r(1000), r(11000)]);
    });
    test('on a loan it is an extra payment', () {
      final all = fresh([loan('home', 200000, 10000), saving('phone', 20000, 10000)]);
      expect(dates(all), {'home': '2027-11', 'phone': '2027-02'});
      expect(dates(all, share: false), {'home': '2028-08', 'phone': '2027-02'});
    });
    test('a goal with no amount of its own waits for it', () {
      final all = fresh([loan('loan', 20000, 10000), saving('trip', 30000, 0)]);
      expect(dates(all), {'loan': '2027-02', 'trip': '2027-05'});
      expect(dates(all, share: false)['trip'], 'never');
    });
    test('the order decides', () {
      final a = saving('a', 60000, 5000), b = saving('b', 60000, 5000), l = loan('l', 10000, 10000);
      expect(dates(fresh([l, a, b])), {'l': '2027-01', 'a': '2027-05', 'b': '2027-07'});
      expect(dates(fresh([l, b, a])), {'l': '2027-01', 'a': '2027-07', 'b': '2027-05'});
    });
    test('a goal that was reached this month passes on only what it did not take', () {
      final a = saving('a', 12000, 10000), b = saving('b', 100000, 1000), today = d(2027, 2, 3);
      final done = standingOf(
        a,
        inside: [(day: d(2027, 1, 2), amount: r(10000)), (day: d(2027, 2, 2), amount: r(2000))],
        answered: {m(2027, 1), m(2027, 2)},
        today: today,
      );
      final next = standingOf(b, inside: [(day: d(2027, 1, 2), amount: r(1000))], answered: {m(2027, 1)}, today: today);
      expect(
        [
          for (final q in GoalPlan([done, next], today: today, askDay: 2, promised: {m(2027, 2): -r(8000)}).asks)
            (q.goal.id, q.month, q.amount),
        ],
        [('b', m(2027, 2), r(9000))],
      );
    });
  });

  group('The question', () {
    final goals = [saving('car', 600000, 12500), loan('home', 100000, 10000), loan('bike', 50000, 5000, extra: 1000)];
    List<(String, String, int)> asks(List<Standing> all, Day today, {int askDay = 2, Map<int, int> promised = const {}}) => [
      for (final q in GoalPlan(all, today: today, askDay: askDay, promised: promised).asks)
        (q.goal.id, '${q.month % 12 + 1}', q.amount ~/ 100),
    ];
    test('comes on the owner\'s day, for what is to be done by hand', () {
      expect(asks(fresh(goals, d(2027, 1, 1)), d(2027, 1, 1)), isEmpty);
      expect(asks(fresh(goals, d(2027, 1, 2)), d(2027, 1, 2)), [('car', '1', 12500), ('bike', '1', 1000)]);
    });
    test('is not asked again once it is answered', () {
      final s = standingOf(goals.first, answered: {m(2027, 1)}, today: d(2027, 1, 9));
      expect(asks([s], d(2027, 1, 9)), isEmpty);
      expect(asks([s], d(2027, 2, 2)), [('car', '2', 12500)]);
    });
    test('waits for each month that passed, the oldest first', () {
      expect(asks(fresh([goals.first], d(2027, 3, 1)), d(2027, 3, 1)), [('car', '1', 12500), ('car', '2', 12500)]);
    });
    test('does not ask for more than is needed', () {
      final trip = saving('trip', 15000, 10000);
      expect(asks(fresh([trip], d(2027, 4, 1)), d(2027, 4, 1)), [('trip', '1', 10000), ('trip', '2', 5000)]);
    });
    test('includes the money that is free by then', () {
      final l = loan('l', 10000, 10000), car = goals.first, today = d(2027, 2, 2);
      final paid = standingOf(l, emis: [(day: d(2027, 1, 5), amount: r(10000))], today: today);
      expect(
        asks([
          paid,
          standingOf(car, answered: {m(2027, 1)}, today: today),
        ], today),
        [('car', '2', 22500)],
      );
    });
    test('leaves out goals that were reached, and money already promised to an answered one', () {
      final l = standingOf(loan('l', 10000, 10000), paid: [(day: d(2027, 1, 5), amount: r(10000))], today: d(2027, 2, 2));
      final first = standingOf(saving('first', 90000, 1000), answered: {m(2027, 1), m(2027, 2)}, today: d(2027, 2, 2));
      final second = standingOf(saving('second', 90000, 1000), answered: {m(2027, 1)}, today: d(2027, 2, 2));
      expect(asks([l, first, second], d(2027, 2, 2), promised: {m(2027, 2): r(10000)}), [('second', '2', 1000)]);
    });
    test('a day of 31 comes in every month', () {
      final all = fresh([goals.first], d(2027, 2, 28));
      expect(asks(all, d(2027, 2, 28), askDay: 31), [('car', '1', 12500), ('car', '2', 12500)]);
    });
  });

  group('A wished date', () {
    test('needs the smallest whole amount of rupees that is enough', () {
      final g = saving('trip', 100000, 0), all = fresh([g]);
      final needed = plan(all).amountFor(g, m(2027, 12))!;
      expect(needed, r(8334));
      expect(dates(fresh([saving('trip', 100000, 8334)])), {'trip': '2027-12'});
      expect(dates(fresh([saving('trip', 100000, 8333)])), {'trip': '2028-01'});
    });
    test('counts on the money that gets free, and says what it is without it', () {
      final car = saving('car', 600000, 0), all = plan(fresh([loan('loan', 360000, 15000), car]));
      expect(all.amountFor(car, m(2029, 11)), r(12429), reason: '4,35,000 over 35 months');
      expect(all.amountFor(car, m(2029, 11), share: false), r(17143));
      expect(all.amountFor(car, m(2033, 1)), 0);
    });
    test('that is too close cannot be reached', () {
      final a = saving('a', 1000, 0), all = plan(fresh([a]));
      expect(all.amountFor(a, m(2026, 12)), isNull);
      expect(all.amountFor(a, m(2027, 1)), r(1000));
    });
  });

  group('Trying something out', () {
    int? reached(GoalPlan p, String id) => p.forecast().of(id).reached;
    test('with a higher target a goal that was reached is open again, and with a lower one it is reached', () {
      final done = plan(fresh([saving('car', 5000, 1000, start: 5000)]));
      expect(reached(done, 'car'), m(2026, 12));
      expect(reached(done.trying(saving('car', 7000, 1000, start: 5000)), 'car'), m(2027, 2));
      final open = plan(fresh([saving('car', 9000, 1000, start: 5000)]));
      expect(reached(open, 'car'), m(2027, 4));
      expect(reached(open.trying(saving('car', 5000, 1000, start: 5000)), 'car'), lessThanOrEqualTo(m(2027, 1)));
    });
    test('more or less money than there is can be tried too', () {
      final s = fresh([saving('car', 5000, 1000)]).single;
      expect(s.as(s.goal, amount: r(3000), inside: r(1000)).left, r(1000));
      expect(s.as(s.goal, inside: r(6000)).left, 0);
    });
    test('a goal that was put away stays put away', () {
      final all = [standingOf(saving('car', 5000, 1000, closed: dec31), today: dec31)];
      expect(all.single.as(saving('car', 7000, 2000, closed: dec31)).reached, dec31);
    });
    test('a goal that is not saved yet stands at the end, and the others stay as they were', () {
      final before = plan(fresh([saving('car', 5000, 1000)]));
      final after = before.having(standingOf(saving('trip', 3000, 500), today: dec31));
      expect((reached(after, 'car'), reached(after, 'trip')), (m(2027, 5), m(2027, 6)));
      expect(reached(after.having(standingOf(saving('trip', 500, 500), today: dec31)), 'trip'), m(2027, 1), reason: 'only once');
    });
  });

  group('What goes on to the next goal', () {
    List<(int, String, int, String?)> handed(List<Standing> all) {
      final p = plan(all);
      return [for (final h in p.handovers(p.forecast())) (h.month, h.goal.id, h.amount, h.to?.id)];
    }

    test('everything that got free so far moves on together', () {
      expect(handed(fresh([loan('laptop', 360000, 15000), saving('car', 600000, 12500), saving('trip', 200000, 1000)])), [
        (m(2028, 12), 'laptop', r(15000), 'car'),
        (m(2029, 11), 'car', r(27500), 'trip'),
        (m(2030, 5), 'trip', r(28500), null),
      ]);
    });
    test('a goal that never had the free money gives only its own', () {
      expect(handed(fresh([saving('car', 100000, 5000), saving('phone', 20000, 2000), saving('trip', 58000, 1000)])), [
        (m(2027, 10), 'phone', r(2000), 'car'),
        // Ten months of 5,000, then eight of 7,000. By then the trip has 18,000 and what the car did not need.
        (m(2028, 6), 'car', r(7000), 'trip'),
        (m(2028, 11), 'trip', r(8000), null),
      ]);
    });
    test('two at once, and what was reached before', () {
      final done = standingOf(saving('old', 1000, 700, start: 1000), today: dec31);
      expect(done.reached, isNotNull);
      expect(
        handed([
          done,
          ...fresh([saving('a', 10700, 1000), saving('b', 10000, 1000), saving('c', 90000, 100)]),
        ]).take(2),
        [(m(2027, 7), 'a', r(1700), 'b'), (m(2027, 8), 'b', r(2700), 'c')],
      );
      expect(handed(fresh([saving('a', 10000, 1000), saving('b', 10000, 1000), saving('c', 90000, 100)])).take(2), [
        (m(2027, 10), 'a', r(1000), 'c'),
        (m(2027, 10), 'b', r(1000), 'c'),
      ]);
    });
    test('nothing to say about what is never reached or gives nothing', () {
      expect(handed(fresh([loan('forever', 100000, 100, rate: 24), saving('later', 5000, 0)])), isEmpty);
    });
  });

  group('What the owner writes anew', () {
    test('the amount owed is right at once and payments of today are not taken off twice', () {
      final l = loan('l', 100000, 10000, rate: 12), today = d(2027, 2, 5);
      final paid = [(day: d(2027, 1, 5), amount: r(10000)), (day: today, amount: r(10000))];
      final now = corrected(l, r(81900), paid: paid, today: today);
      expect(standingOf(now, paid: paid, today: today).amount, r(81900));
      expect(standingOf(now, paid: paid, today: d(2027, 3, 4)).amount, r(81900));
      expect(standingOf(now, paid: paid, today: d(2027, 3, 5)).amount, r(82719));
    });
    test('the amount kept elsewhere too', () {
      final g = saving('fd', 200000, 1000, start: 100000, elsewhere: true, rate: 6), today = d(2027, 2, 2);
      final paid = [(day: d(2027, 1, 2), amount: r(1000)), (day: today, amount: r(1000))];
      final now = corrected(g, r(103000), paid: paid, today: today);
      expect(standingOf(now, paid: paid, today: today).there, r(103000));
      expect(standingOf(now, paid: paid, today: d(2027, 3, 1)).there, r(103000 * 1.005));
    });
  });

  test('random goals end as a slow day by day count says', () {
    final random = Random(5);
    for (var n = 0; n < 400; n++) {
      final today = d(2027, 1 + random.nextInt(12), 1 + random.nextInt(28)), askDay = 1 + random.nextInt(31);
      final goals = _randomGoals(random, today);
      final f = plan(fresh(goals, today), today, askDay).forecast(), slow = _slow(goals, today, askDay);
      for (final g in goals) {
        expect(f.of(g.id).reached, slow[g.id], reason: 'round $n, ${g.id}, asked on $askDay, today $today');
      }
    }
  });

  test('a plan that is followed never moves, whatever day the app is opened', () {
    final random = Random(9);
    var checked = 0;
    for (var n = 0; n < 120; n++) {
      var today = d(2027, 1 + random.nextInt(12), 1 + random.nextInt(28));
      final askDay = 1 + random.nextInt(31), goals = _randomGoals(random, today, short: true);
      final emis = {for (final g in goals) g.id: <Paid>[]}, promised = <int, int>{};
      final paid = {for (final g in goals) g.id: <Paid>[]}, inside = {for (final g in goals) g.id: <Paid>[]};
      final answered = {for (final g in goals) g.id: <int>{}};
      List<Standing> now() => [
        for (final g in goals)
          standingOf(g, emis: emis[g.id]!, paid: paid[g.id]!, inside: inside[g.id]!, answered: answered[g.id]!, today: today),
      ];
      GoalPlan all() => GoalPlan(now(), today: today, askDay: askDay, promised: promised);
      Map<String, int?> ends() => {for (final MapEntry(:key, :value) in all().forecast().tracks.entries) key: value.reached};
      final first = ends();
      for (var k = 0; k < 400 && now().any((s) => s.reached == null); k++) {
        // The EMIs enter themselves, the last one with what is left.
        for (final s in now()) {
          final g = s.goal;
          if (g is! Loan || s.reached != null) continue;
          final last = lastEmi(s, today: today);
          final tomorrow = today.add(1);
          if (dayIn(monthOf(tomorrow), g.dueDay) != tomorrow) continue;
          emis[g.id]!.add((day: tomorrow, amount: last?.day == tomorrow ? last!.amount : g.monthly));
        }
        today = today.add(1);
        // Answered in any order. Each answer leaves the other questions as they were.
        for (var asks = all().asks; asks.isNotEmpty; asks = all().asks) {
          final q = asks[random.nextInt(asks.length)];
          final g = q.goal, at = (day: dayIn(q.month, askDay), amount: q.amount);
          (g is Saving && !g.elsewhere ? inside : paid)[g.id]!.add(at);
          answered[g.id]!.add(q.month);
          promised[q.month] = (promised[q.month] ?? 0) + q.free;
        }
        expect(ends(), first, reason: 'round $n on $today, asked on $askDay');
        checked++;
      }
    }
    expect(checked, greaterThan(10000));
  });
}

List<Goal> _randomGoals(Random random, Day today, {bool short = false}) => [
  for (var i = 0; i < 1 + random.nextInt(5); i++)
    if (random.nextBool())
      loan(
        'l$i',
        1000 + random.nextInt(short ? 50000 : 900000) + random.nextInt(100) / 100,
        4000 + random.nextInt(20000),
        from: today,
        rate: random.nextBool() ? 0 : random.nextInt(1800) / 100,
        dueDay: 1 + random.nextInt(31),
        extra: random.nextInt(3) == 0 ? random.nextInt(3000) : 0,
      )
    else
      () {
        final elsewhere = random.nextBool();
        return saving(
          's$i',
          1000 + random.nextInt(short ? 50000 : 900000),
          random.nextInt(4) == 0 ? 0 : random.nextInt(15000),
          from: today,
          start: elsewhere ? random.nextInt(20000) : 0,
          elsewhere: elsewhere,
          rate: elsewhere && random.nextBool() ? random.nextInt(800) / 100 : 0,
        );
      }(),
];

/// Lives through every single day, which is slow and leaves nothing to think about.
Map<String, int?> _slow(List<Goal> goals, Day today, int askDay) {
  final has = {for (final g in goals) g.id: g.start}, end = <String, Day>{}, took = <String, int>{};
  bool full(Goal g) => switch (g) {
    Saving() => has[g.id]! >= g.target,
    Loan() => has[g.id]! <= 0,
  };
  void look(Day day) {
    for (final g in goals) {
      if (full(g)) end.putIfAbsent(g.id, () => day);
    }
  }

  int cent(int amount, int rate) => (amount * rate / 1200000 + 1e-9).round();
  look(today);
  for (var day = today.add(1); end.length < goals.length && monthOf(day) < monthOf(today) + mostMonths; day = day.add(1)) {
    if (day.dayOfMonth == 1) {
      took.clear();
      for (final g in goals) {
        if (g is Saving && g.elsewhere && !end.containsKey(g.id)) has[g.id] = has[g.id]! + cent(has[g.id]!, g.rate);
      }
      look(day);
    }
    for (final g in goals) {
      if (g is! Loan || end.containsKey(g.id) || dayIn(monthOf(day), g.dueDay) != day) continue;
      final owed = has[g.id]! + cent(has[g.id]!, g.rate), pay = min(owed, g.monthly);
      has[g.id] = owed - pay;
      took[g.id] = pay;
    }
    look(day);
    if (dayIn(monthOf(day), askDay) != day) continue;
    // What is reached gives its amount, this month without what it took itself.
    var free = 0;
    for (final g in goals) {
      if (end[g.id] case final on?) free += g.each - (monthOf(on) == monthOf(day) ? took[g.id] ?? 0 : 0);
    }
    void give(Goal g, int amount) => has[g.id] = has[g.id]! + (g is Loan ? -amount : amount);
    int need(Goal g) => g is Saving ? g.target - has[g.id]! : has[g.id]!;
    final open = [
      for (final g in goals)
        if (!end.containsKey(g.id)) g,
    ];
    for (final g in open) {
      final own = min(need(g), g.asked);
      give(g, own);
      free += g.asked - own;
    }
    for (final g in open) {
      final more = min(need(g), free);
      give(g, more);
      free -= more;
    }
    look(day);
  }
  return {for (final g in goals) g.id: end[g.id] == null ? null : monthOf(end[g.id]!)};
}

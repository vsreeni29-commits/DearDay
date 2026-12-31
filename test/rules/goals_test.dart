import 'dart:math';

import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/goals/rules/forecast.dart';
import 'package:dear_day/goals/rules/goal.dart';
import 'package:dear_day/goals/rules/room.dart';
import 'package:dear_day/money/rules/ledger.dart' show Kind;
import 'package:dear_day/money/rules/repeats.dart' show Repeat;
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

Loan loan(
  String id,
  num owed,
  num emi, {
  Day? from,
  double rate = 0,
  int dueDay = 5,
  num extra = 0,
  PayBy payBy = PayBy.month,
  double potRate = 0,
  int? by,
  int? later,
}) => Loan(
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
  payBy: payBy,
  potRate: (potRate * 1000).round(),
  by: by,
  later: later,
);

/// A salary of [rupees] and nothing else.
Room salary(num rupees, [Day? today]) => Room(
  [
    Repeat(
      id: 'salary',
      title: 'Salary',
      category: 'salary',
      kind: Kind.income,
      amount: r(rupees),
      dayOfMonth: 1,
      month: 0,
      since: d(2020, 1, 1),
    ),
  ],
  everyday: 0,
  today: today ?? dec31,
);

/// Nothing has happened yet.
List<Standing> fresh(List<Goal> goals, [Day? today]) => [for (final g in goals) standingOf(g, today: today ?? dec31)];

GoalPlan plan(List<Standing> all, [Day? today, int askDay = 2, Room? room]) =>
    GoalPlan(all, today: today ?? dec31, askDay: askDay, room: room);

/// "2029-11" for every goal, "never" where there is no end.
Map<String, String> dates(List<Standing> all, {Day? today, int askDay = 2, bool share = true, Room? room}) => {
  for (final MapEntry(:key, :value) in plan(all, today, askDay, room).forecast(share: share).tracks.entries)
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
    test('only as much as is really left', () {
      List<int> amounts(num money) {
        final p = plan(fresh([loan('emi', 30000, 10000), saving('car', 90000, 5000)]), null, 2, salary(money));
        return [for (final h in p.handovers(p.forecast()).take(1)) h.amount];
      }

      expect(
        [amounts(20000), amounts(12000), amounts(4000)],
        [
          [r(10000)],
          [r(7000)],
          [0],
        ],
      );
    });
    test('a payment that ended before the goal was reached is not free', () {
      final rd = saving('rd', 20000, 1000, elsewhere: true).copyWith(auto: () => (amount: r(5000), day: 1, until: m(2027, 3)));
      expect(handed(fresh([rd, saving('b', 90000, 100)])).first, (m(2027, 5), 'rd', r(1000), 'b'));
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

  group('Only what is left can be saved', () {
    test('a goal gets no more than that, and is reached later', () {
      final trip = fresh([saving('trip', 60000, 10000)]);
      expect(dates(trip), {'trip': '2027-06'});
      expect(dates(trip, room: salary(10000)), {'trip': '2027-06'});
      expect(dates(trip, room: salary(6000)), {'trip': '2027-10'});
      expect(dates(trip, room: salary(0)), {'trip': 'never'});
    });
    test('EMIs come first, then the goals in the order of the list', () {
      final emi = loan('emi', 100000, 10000), a = saving('a', 60000, 5000), b = saving('b', 60000, 5000), eighteen = salary(18000);
      final f = plan(fresh([a, b, emi]), null, 2, eighteen).forecast();
      expect((f.of('emi').given[1], f.of('a').given[1], f.of('b').given[1]), (r(10000), r(5000), r(3000)));
      expect(dates(fresh([a, b, emi]), room: eighteen), {'a': '2027-11', 'b': '2028-01', 'emi': '2027-10'});
      expect(dates(fresh([b, a, emi]), room: eighteen), {'a': '2028-01', 'b': '2027-11', 'emi': '2027-10'});
    });
    test('an EMI that ends leaves more, also without any freed money', () {
      final goals = fresh([loan('emi', 30000, 10000), saving('a', 100000, 10000)]);
      final f = plan(goals, null, 2, salary(12000)).forecast();
      expect(f.of('a').given.sublist(1, 5), [r(2000), r(2000), r(2000), r(12000)]);
    });
    test('freed money goes on only as far as something is left', () {
      final goals = fresh([loan('emi', 10000, 10000), saving('a', 100000, 1000), saving('b', 100000, 2000)]);
      final f = plan(goals, null, 2, salary(9000)).forecast();
      expect((f.of('a').given[2], f.of('b').given[2]), (r(7000), r(2000)));
    });
    test('an EMI is taken off once, whether it is due before or after the owner is asked', () {
      for (final due in [1, 2, 3, 28]) {
        final f = plan(fresh([loan('emi', 90000, 10000, dueDay: due), saving('a', 100000, 9000)]), null, 2, salary(15000)).forecast();
        expect(f.of('a').given.sublist(1, 4), [r(5000), r(5000), r(5000)], reason: 'due on $due');
      }
    });
    test('an EMI that was paid this month before the loan was entered is gone too', () {
      final today = d(2027, 1, 10), home = loan('emi', 100000, 10000, from: today), a = saving('a', 100000, 9000, from: today);
      expect(plan(fresh([home, a], today), today, 20, salary(15000, today)).forecast().of('a').given.take(2), [r(5000), r(5000)]);
    });
    test('a month without an answer counts as one like the running month', () {
      final today = d(2027, 3, 2), a = saving('a', 100000, 9000);
      final done = standingOf(loan('emi', 10000, 10000), emis: [(day: d(2027, 1, 5), amount: r(10000))], today: today);
      final late_ = plan(
        [
          done,
          standingOf(a, answered: {m(2027, 1)}, today: today),
        ],
        today,
        2,
        salary(12000, today),
      );
      expect([for (final q in late_.asks) q.amount], [r(12000), r(12000)]);
    });
    test('an EMI is paid even when that is more than there is', () {
      expect(dates(fresh([loan('emi', 30000, 10000), saving('a', 5000, 1000)]), room: salary(8000)), {'emi': '2027-03', 'a': '2027-04'});
    });
    test('what was paid in the running month is gone', () {
      final today = d(2027, 1, 6), home = loan('emi', 100000, 10000), a = saving('a', 100000, 9000), b = saving('b', 90000, 9000);
      final paid = standingOf(home, emis: [(day: d(2027, 1, 5), amount: r(10000))], today: today);
      final f = plan(
        [
          paid,
          ...fresh([a, b], today),
        ],
        today,
        20,
        salary(15000),
      ).forecast();
      expect(f.of('a').given.take(2), [r(5000), r(5000)]);
      final answered = standingOf(a, answered: {m(2027, 1)}, inside: [(day: today, amount: r(9000))], today: today);
      final g = plan(
        [
          paid,
          answered,
          ...fresh([b], today),
        ],
        today,
        20,
        salary(23000),
      ).forecast();
      expect(g.of('b').given.take(2), [r(4000), r(4000)]);
    });
    test('the question asks for the agreed amount, and for freed money only as far as it is there', () {
      final today = d(2027, 2, 2), a = saving('a', 100000, 9000);
      final done = standingOf(loan('emi', 10000, 10000), emis: [(day: d(2027, 1, 5), amount: r(10000))], today: today);
      List<int> asks(num room) => [
        for (final q in plan(
          [
            done,
            standingOf(a, answered: {m(2027, 1)}, today: today),
          ],
          today,
          2,
          salary(room, today),
        ).asks)
          q.amount ~/ 100,
      ];
      expect(
        [asks(50000), asks(12000), asks(3000)],
        [
          [19000],
          [12000],
          [9000],
        ],
      );
    });
  });

  test('a goal knows when next month has less for it than it asks for', () {
    int? tight(String id, Room? room) =>
        plan(fresh([loan('emi', 90000, 10000), saving('a', 100000, 6000), saving('b', 1000, 4000)]), null, 2, room).forecast().of(id).tight;
    expect([tight('a', null), tight('b', null)], [null, null], reason: 'nothing is known about what is left');
    expect([tight('a', salary(18000)), tight('b', salary(18000))], [null, null], reason: 'the second one needs only 1,000');
    expect([tight('a', salary(14000)), tight('b', salary(14000))], [r(4000), 0]);
  });

  group('The amount for a wished month', () {
    test('is not possible when less is left, and the earliest month is known', () {
      final car = saving('car', 120000, 0), all = plan(fresh([car]), null, 2, salary(10000));
      expect(all.amountFor(car, m(2027, 12)), r(10000));
      expect(all.amountFor(car, m(2027, 11)), isNull);
      expect(all.earliest(car), m(2027, 12));
      expect(plan(fresh([car]), null, 2, salary(0)).earliest(car), isNull);
      expect(plan(fresh([car])).earliest(car), m(2027, 1), reason: 'nothing is known about what is left');
    });
    test('leaves to the goals above it what they need', () {
      final car = saving('car', 60000, 0), all = plan(fresh([saving('first', 60000, 6000), car]), null, 2, salary(10000));
      expect(all.earliest(car), m(2027, 12), reason: '40,000 beside the first one, then 10,000 a month');
      expect(all.amountFor(car, m(2027, 12)), r(4000));
    });
    test('for a loan is what has to be paid on top of the EMI', () {
      final l = loan('l', 120000, 10000), all = plan(fresh([l]));
      expect(all.amountFor(l, m(2027, 8)), r(5000));
      expect(all.amountFor(l, m(2027, 12)), 0);
      expect(plan(fresh([l]), null, 2, salary(14000)).amountFor(l, m(2027, 8)), isNull);
      expect(plan(fresh([l]), null, 2, salary(14000)).earliest(l), m(2027, 9));
    });
    test('for a loan with interest is the smallest that is enough', () {
      for (final way in PayBy.values) {
        final l = loan('l', 500000, 12000, rate: 9.5, payBy: way, potRate: 6.5),
            all = plan(fresh([l])),
            need = all.amountFor(l, m(2028, 12))!;
        int end(int extra) => all.trying(l.copyWith(extra: extra)).forecast().of('l').reached!;
        expect(end(need), lessThanOrEqualTo(m(2028, 12)), reason: '$way');
        expect(end(need - 100), greaterThan(m(2028, 12)), reason: '$way');
      }
    });
  });

  group('Money put aside for a loan', () {
    test('in an RD is paid in after twelve months, and the next RD begins', () {
      final l = loan('l', 300000, 5000, extra: 5000, payBy: PayBy.year), f = plan(fresh([l])).forecast().of('l');
      // January to December: 60,000 by EMI and 60,000 in the RD, and the same again.
      expect(f.lumps, [
        (month: m(2028, 1), amount: r(60000)),
        (month: m(2029, 1), amount: r(60000)),
        (month: m(2029, 6), amount: r(30000)),
      ]);
      expect(f.reached, m(2029, 6));
      expect(f.given[1], r(10000));
    });
    test('until it covers the loan closes it in one go', () {
      final l = loan('l', 300000, 5000, extra: 5000, payBy: PayBy.end), f = plan(fresh([l])).forecast().of('l');
      expect(f.lumps, [(month: m(2029, 6), amount: r(150000))]);
      expect(f.reached, m(2029, 6));
    });
    test('earns on the 1st, and saves less interest than paying at once', () {
      int interest(PayBy way) {
        final t = plan(fresh([loan('l', 500000, 10000, rate: 9, extra: 5000, payBy: way, potRate: 6)])).forecast().of('l');
        return t.interest - t.earned;
      }

      final [month, year, end] = [for (final way in PayBy.values) interest(way)];
      expect(month, lessThan(year));
      expect(year, lessThan(end));
      final t = plan(fresh([loan('l', 100000, 1000, extra: 1000, payBy: PayBy.year, potRate: 12)])).forecast().of('l');
      // Twelve times 1,000, each growing by one percent a month until January.
      final sum = [for (var k = 1; k <= 12; k++) 1000 * pow(1.01, k)].reduce((a, b) => a + b);
      expect(t.lumps.first.amount / 100, closeTo(sum, .1));
    });
    test('stands apart from what is owed, and is empty after it came back', () {
      final l = loan('l', 100000, 5000, extra: 2000, payBy: PayBy.year, potRate: 12);
      Standing on(Day today, List<Paid> pot) => standingOf(l, pot: pot, today: today);
      final two = [(day: d(2027, 1, 2), amount: r(2000)), (day: d(2027, 2, 2), amount: r(2000))];
      final s = on(d(2027, 2, 3), two);
      expect((s.pot, s.potFrom, s.amount), (r(4020), m(2027, 1), r(100000)));
      final back = on(d(2027, 2, 3), [...two, (day: d(2027, 2, 3), amount: -r(3990))]);
      expect((back.pot, back.potFrom), (0, null));
      final next = on(d(2027, 2, 3), [...two, (day: d(2027, 2, 3), amount: -r(4020)), (day: d(2027, 2, 3), amount: r(500))]);
      expect((next.pot, next.potFrom), (r(500), m(2027, 2)));
    });

    group('the question whether it was paid in', () {
      final l = loan('l', 300000, 5000, extra: 5000, payBy: PayBy.year);
      List<Paid> saved(int months) => [for (var k = 0; k < months; k++) (day: dayIn(m(2027, 1) + k, 2), amount: r(5000))];
      Set<int> until(int months) => {for (var k = 0; k < months; k++) m(2027, 1) + k};
      GoalPlan on(Day today, int months, {Loan? as, List<Paid> emis = const []}) =>
          plan([standingOf(as ?? l, pot: saved(months), answered: until(months), emis: emis, today: today)], today);

      test('comes when the RD is due, before the next one is asked about', () {
        expect(on(d(2027, 12, 31), 12).payIns, isEmpty);
        expect(on(d(2028, 1, 1), 12).payIns, isEmpty);
        final due = on(d(2028, 1, 2), 12);
        expect(due.payIns, [(goal: l, day: d(2028, 1, 2), pot: r(60000), amount: r(60000))]);
        expect(due.asks, isEmpty);
      });
      test('waits for the months before it that have no answer yet', () {
        final late_ = on(d(2028, 2, 10), 11);
        expect(late_.payIns, isEmpty);
        expect([for (final q in late_.asks) q.month], [m(2027, 12)]);
      });
      test('can wait for another month', () {
        final later = on(d(2028, 1, 2), 12, as: l.copyWith(later: () => m(2028, 2)));
        expect(later.payIns, isEmpty);
        expect([for (final q in later.asks) q.month], [m(2028, 1)]);
        expect(later.forecast().of('l').lumps.first.month, m(2028, 2));
      });
      test('comes at once when the RD covers what is owed, and never asks for more than that', () {
        final small = loan('l', 40000, 5000, extra: 5000, payBy: PayBy.end);
        final p = on(
          d(2027, 5, 1),
          4,
          as: small,
          emis: [
            for (final k in [1, 2, 3, 4]) (day: d(2027, k, 5), amount: r(5000)),
          ],
        );
        expect(p.payIns, [(goal: small, day: d(2027, 5, 1), pot: r(20000), amount: r(20000))]);
        expect(p.forecast().of('l').reached, m(2027, 5));
      });
      test('asks for what is left in it when the loan is over', () {
        final small = loan('l', 5000, 5000, extra: 1000, payBy: PayBy.year);
        final p = on(d(2027, 2, 1), 1, as: small, emis: [(day: d(2027, 1, 5), amount: r(5000))]);
        expect([for (final x in p.payIns) (x.pot, x.amount)], [(r(5000), 0)]);
      });
    });
  });

  group('A recurring payment that goes to a goal by itself', () {
    Saving rd({int? until, int day = 10, num own = 0, num target = 60000}) =>
        saving('rd', target, own, elsewhere: true).copyWith(auto: () => (amount: r(5000), day: day, until: until));
    test('counts like an EMI, without a question', () {
      expect(dates(fresh([rd()])), {'rd': '2027-12'});
      expect(plan(fresh([rd()], d(2027, 1, 20)), d(2027, 1, 20)).asks, isEmpty);
      expect(dates(fresh([rd(own: 5000)])), {'rd': '2027-06'});
    });
    test('ends when it ends in Money', () {
      expect(dates(fresh([rd(until: m(2027, 6))])), {'rd': 'never'});
      expect(dates(fresh([rd(until: m(2027, 12))])), {'rd': '2027-12'});
    });
    test('comes before everything that is asked about', () {
      final f = plan(fresh([saving('a', 90000, 5000), rd()]), null, 2, salary(8000)).forecast();
      expect((f.of('a').given[1], f.of('rd').given[1]), (r(3000), r(5000)));
    });
    test('is free once the goal is reached, as long as it would have gone on', () {
      final after = saving('after', 90000, 0);
      expect(plan(fresh([rd(target: 10000), after])).forecast().of('after').given.sublist(1, 5), [0, 0, r(5000), r(5000)]);
      expect(plan(fresh([rd(target: 10000, until: m(2027, 3)), after])).forecast().of('after').given.sublist(1, 5), [0, 0, r(5000), 0]);
    });
    test('is not free while it still goes out for a goal that was reached', () {
      final today = d(2027, 3, 1), done = standingOf(rd(target: 100), paid: [(day: d(2027, 1, 10), amount: r(5000))], today: today);
      expect(done.reached, isNotNull);
      expect(
        plan([
          done,
          ...fresh([saving('after', 9000, 0)], today),
        ], today).forecast().of('after').given.take(3),
        [0, 0, 0],
      );
    });
  });

  group('A new order', () {
    final a = saving('a', 60000, 0, by: m(2027, 12)), b = saving('b', 60000, 0, by: m(2027, 12));
    test('gives the goals with a wished month the amounts that reach it, the first one first', () {
      final p = plan(fresh([a, b]), null, 2, salary(8000)), next = p.mended();
      expect([for (final g in next) (g.id, g.asked)], [('a', r(5000))], reason: 'b cannot be reached by then');
      expect(
        [
          for (final g in plan(fresh([b, a]), null, 2, salary(8000)).mended()) (g.id, g.asked),
        ],
        [('b', r(5000))],
      );
      expect(
        [
          for (final g in plan(fresh([a, b]), null, 2, salary(10000)).mended()) (g.id, g.asked),
        ],
        [('a', r(5000)), ('b', r(5000))],
      );
    });
    test('changes nothing that is in time, and nothing without a wish', () {
      expect(plan(fresh([a.asking(r(7000)), saving('c', 60000, 10)])).mended(), isEmpty);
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

  test('random goals inside a random salary, with RDs and payments that go out by themselves, end as a slow count says', () {
    final random = Random(17);
    var short = 0, closed = 0;
    for (var n = 0; n < 500; n++) {
      final today = d(2027, 1 + random.nextInt(12), 1 + random.nextInt(28)), askDay = 1 + random.nextInt(31);
      final goals = [
        for (final g in _randomGoals(random, today))
          switch (g) {
            Loan() => g.copyWith(
              payBy: PayBy.values[random.nextInt(3)],
              potRate: random.nextBool() ? 0 : random.nextInt(800) * 10,
              extra: random.nextInt(4) == 0 ? 0 : r(random.nextInt(9000)),
            ),
            Saving(elsewhere: true) when random.nextBool() => g.copyWith(
              auto: () => (
                amount: r(500 + random.nextInt(4000)),
                day: 1 + random.nextInt(31),
                until: random.nextBool() ? null : monthOf(today) + random.nextInt(40),
              ),
            ),
            _ => g,
          },
      ];
      final money = random.nextInt(70000);
      final f = GoalPlan(fresh(goals, today), today: today, askDay: askDay, room: salary(money, today)).forecast();
      final slow = _slow(goals, today, askDay, salary: r(money));
      for (final g in goals) {
        expect(f.of(g.id).reached, slow[g.id], reason: 'round $n, ${g.id}, ₹$money, asked on $askDay, today $today');
        if (f.of(g.id).reached == null) short++;
        closed += f.of(g.id).lumps.length;
      }
    }
    expect(short, greaterThan(20));
    expect(closed, greaterThan(300));
  });

  test('a plan that is followed never moves, whatever day the app is opened', () {
    final random = Random(9);
    var checked = 0, paidIn = 0;
    for (var n = 0; n < 120; n++) {
      var today = d(2027, 1 + random.nextInt(12), 1 + random.nextInt(28));
      final askDay = 1 + random.nextInt(31);
      final goals = [
        for (final g in _randomGoals(random, today, short: true))
          g is Loan && random.nextBool() ? g.copyWith(payBy: PayBy.values[random.nextInt(3)], potRate: random.nextInt(8000)) : g,
      ];
      final emis = {for (final g in goals) g.id: <Paid>[]}, promised = <int, int>{};
      final paid = {for (final g in goals) g.id: <Paid>[]}, inside = {for (final g in goals) g.id: <Paid>[]};
      final pot = {for (final g in goals) g.id: <Paid>[]};
      final answered = {for (final g in goals) g.id: <int>{}};
      List<Standing> now() => [
        for (final g in goals)
          standingOf(
            g,
            emis: emis[g.id]!,
            paid: paid[g.id]!,
            inside: inside[g.id]!,
            pot: pot[g.id]!,
            answered: answered[g.id]!,
            today: today,
          ),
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
        for (var p = all(); p.asks.isNotEmpty || p.payIns.isNotEmpty; p = all()) {
          final asks = p.asks, dues = p.payIns, k = random.nextInt(asks.length + dues.length);
          if (k >= asks.length) {
            final x = dues[k - asks.length];
            pot[x.goal.id]!.add((day: x.day, amount: -x.pot));
            if (x.amount > 0) paid[x.goal.id]!.add((day: x.day, amount: x.amount));
            paidIn++;
            continue;
          }
          final q = asks[k], g = q.goal, at = (day: dayIn(q.month, askDay), amount: q.amount);
          (g is Loan && g.payBy != PayBy.month ? pot : (g is Saving && !g.elsewhere ? inside : paid))[g.id]!.add(at);
          answered[g.id]!.add(q.month);
          promised[q.month] = (promised[q.month] ?? 0) + q.free;
        }
        expect(ends(), first, reason: 'round $n on $today, asked on $askDay');
        checked++;
      }
    }
    expect(checked, greaterThan(10000));
    expect(paidIn, greaterThan(20));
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
Map<String, int?> _slow(List<Goal> goals, Day today, int askDay, {int? salary}) {
  final has = {for (final g in goals) g.id: g.start}, end = <String, Day>{}, took = <String, int>{};
  final pot = {for (final g in goals) g.id: 0}, began = <String, int>{};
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
  bool runs(Auto a, Day day) => a.until == null || monthOf(day) <= a.until!;
  void payIn(Loan g) {
    has[g.id] = max(0, has[g.id]! - pot[g.id]!);
    pot[g.id] = 0;
    began.remove(g.id);
  }

  look(today);
  // A payment that still goes out for a goal that is reached already is not free.
  final done = {...end.keys};
  for (var day = today.add(1); end.length < goals.length && monthOf(day) < monthOf(today) + mostMonths; day = day.add(1)) {
    if (day.dayOfMonth == 1) {
      took.clear();
      for (final g in goals) {
        if (g is Saving && g.elsewhere && !end.containsKey(g.id)) has[g.id] = has[g.id]! + cent(has[g.id]!, g.rate);
        if (g is Loan) pot[g.id] = pot[g.id]! + cent(pot[g.id]!, g.potRate);
      }
      look(day);
    }
    for (final g in goals) {
      if (end.containsKey(g.id)) continue;
      if (g is Loan && dayIn(monthOf(day), g.dueDay) == day) {
        final owed = has[g.id]! + cent(has[g.id]!, g.rate), pay = min(owed, g.monthly);
        has[g.id] = owed - pay;
        took[g.id] = pay;
      }
      if (g case Saving(:final auto?) when dayIn(monthOf(day), auto.day) == day && runs(auto, day)) {
        final pay = min(g.target - has[g.id]!, auto.amount);
        has[g.id] = has[g.id]! + pay;
        took[g.id] = pay;
      }
    }
    look(day);
    if (dayIn(monthOf(day), askDay) == day) {
      for (final g in goals) {
        if (g is! Loan || end.containsKey(g.id) || pot[g.id] == 0) continue;
        if (g.payBy == PayBy.year && monthOf(day) >= began[g.id]! + 12 || pot[g.id]! >= has[g.id]!) payIn(g);
      }
      look(day);
      // What is reached gives its amount, this month without what it took itself.
      var free = 0;
      for (final g in goals) {
        if (end[g.id] case final on?) {
          final own = g is Saving && g.auto != null && (done.contains(g.id) || !runs(g.auto!, day)) ? g.asked : g.each;
          free += own - (monthOf(on) == monthOf(day) ? took[g.id] ?? 0 : 0);
        }
      }
      // What was paid this month, and what will be until its last day.
      var left = salary ?? 1 << 50;
      for (final g in goals) {
        left -= took[g.id] ?? 0;
        if (end.containsKey(g.id) || took.containsKey(g.id)) continue;
        if (g is Loan) left -= min(has[g.id]! + cent(has[g.id]!, g.rate), g.monthly);
        if (g case Saving(:final auto?) when runs(auto, dayIn(monthOf(day), auto.day) > day ? day : dayIn(monthOf(day) + 1, 1))) {
          left -= min(g.target - has[g.id]! + cent(g.target - has[g.id]!, g.rate), auto.amount);
        }
      }
      left = max(0, left);
      void give(Goal g, int amount) {
        left -= amount;
        if (g is Loan && g.payBy != PayBy.month) {
          if (amount > 0) began.putIfAbsent(g.id, () => monthOf(day));
          pot[g.id] = pot[g.id]! + amount;
        } else {
          has[g.id] = has[g.id]! + (g is Loan ? -amount : amount);
        }
      }

      int need(Goal g) => g is Saving ? g.target - has[g.id]! : max(0, has[g.id]! - pot[g.id]!);
      final open = [
        for (final g in goals)
          if (!end.containsKey(g.id)) g,
      ];
      for (final g in open) {
        final own = [need(g), g.asked, left].reduce(min);
        give(g, own);
        free += g.asked - own;
      }
      for (final g in open) {
        final more = max(0, [need(g), free, left].reduce(min));
        give(g, more);
        free -= more;
      }
    }
    for (final g in goals) {
      if (g is Loan && !end.containsKey(g.id) && pot[g.id]! > 0 && pot[g.id]! >= has[g.id]!) {
        if (day >= dayIn(monthOf(day), askDay)) payIn(g);
      }
    }
    look(day);
  }
  return {for (final g in goals) g.id: end[g.id] == null ? null : monthOf(end[g.id]!)};
}

import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/goals/rules/forecast.dart';
import 'package:dear_day/goals/rules/goal.dart';
import 'package:dear_day/goals/rules/link.dart';
import 'package:dear_day/goals/rules/room.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:flutter_test/flutter_test.dart';

Day d(int y, int m, int day) => Day.ymd(y, m, day);
int m(int y, int month) => monthOf(d(y, month, 1));

Saving car({bool elsewhere = false, int monthly = 1250000, Day? closed, int target = 60000000, String? repeat}) => Saving(
  id: 'car',
  name: 'Car',
  emoji: '🚗',
  from: d(2026, 12, 31),
  monthly: monthly,
  target: target,
  elsewhere: elsewhere,
  closed: closed,
  repeat: repeat,
);
Loan home({
  int owed = 36000000,
  int emi = 1500000,
  int extra = 0,
  int dueDay = 5,
  int rate = 0,
  Day? from,
  PayBy payBy = PayBy.month,
  String repeat = 'emi',
}) => Loan(
  id: 'home',
  name: 'Home loan',
  emoji: '🏠',
  from: from ?? d(2026, 12, 31),
  start: owed,
  whole: owed,
  monthly: emi,
  extra: extra,
  rate: rate,
  dueDay: dueDay,
  payBy: payBy,
  repeat: repeat,
);
Repeat repeat(
  String id,
  int amount, {
  int day = 5,
  String category = loanCategory,
  Kind kind = Kind.spent,
  int every = 1,
  Day? until,
  int? last,
}) => Repeat(
  id: id,
  title: id,
  category: category,
  kind: kind,
  amount: amount,
  dayOfMonth: day,
  every: every,
  month: m(2027, 1),
  since: d(2027, 1, 1),
  until: until,
  last: last,
);
Entry entry(Day day, Kind kind, int amount, {String? repeat, String? goal}) =>
    Entry(id: '$day$kind$amount', day: day, kind: kind, amount: amount, repeat: repeat, goal: goal);

GoalPlan plan(
  List<Goal> goals, {
  Map<String, List<Paid>> moves = const {},
  List<Entry> entries = const [],
  List<Repeat> repeats = const [],
  Map<String, Set<int>> used = const {},
  int everyday = 0,
  required Day today,
}) => planOf(
  goals: goals,
  moves: moves,
  answered: const {},
  promised: const {},
  askDay: 2,
  entries: entries,
  repeats: repeats,
  used: used,
  room: Room(repeats, everyday: everyday, today: today),
  today: today,
);

void main() {
  group('Money counts for a goal', () {
    test('an EMI that entered itself, an extra payment, and nothing else', () {
      final today = d(2027, 2, 6);
      final s = plan(
        [home()],
        repeats: [repeat('emi', 1500000)],
        used: {
          'emi': {m(2027, 1), m(2027, 2)},
        },
        entries: [
          entry(d(2027, 2, 5), Kind.spent, 1500000, repeat: 'emi'),
          entry(d(2027, 1, 5), Kind.spent, 1500000, repeat: 'emi'),
          entry(d(2027, 1, 20), Kind.spent, 500000, goal: 'home'),
          entry(d(2027, 1, 21), Kind.spent, 500000),
          entry(d(2027, 1, 22), Kind.spent, 500000, repeat: 'other'),
        ],
        today: today,
      ).all.single;
      expect(s.amount, 36000000 - 3500000);
    });
    test('what was saved elsewhere, minus what came back, and what is set aside in the bank', () {
      final s = plan(
        [car(elsewhere: true)],
        moves: {
          'car': [(day: d(2027, 1, 1), amount: 700000)],
        },
        entries: [
          entry(d(2027, 1, 2), Kind.saved, 1250000, goal: 'car'),
          entry(d(2027, 1, 3), Kind.taken, 50000, goal: 'car'),
        ],
        today: d(2027, 1, 4),
      ).all.single;
      expect((s.amount, s.inside, s.there), (1200000, 700000, 1900000));
    });
    test('what is saved in an RD for a loan is not paid into it, until it is', () {
      final entries = [
        entry(d(2027, 1, 4), Kind.spent, 900000, goal: 'home'),
        entry(d(2027, 1, 4), Kind.taken, 1000000, goal: 'home'),
        entry(d(2027, 1, 2), Kind.saved, 500000, goal: 'home'),
        entry(d(2027, 1, 1), Kind.saved, 500000, goal: 'home'),
      ];
      final after = plan(
        [home(payBy: PayBy.year)],
        entries: entries,
        today: d(2027, 1, 4),
      ).all.single;
      expect((after.amount, after.pot), (36000000 - 900000, 0));
      final before = plan(
        [home(payBy: PayBy.year)],
        entries: entries.sublist(2),
        today: d(2027, 1, 4),
      ).all.single;
      expect((before.amount, before.pot, before.potFrom), (36000000, 1000000, m(2027, 1)));
      expect(paidTo(home(), entries), [(day: d(2027, 1, 4), amount: 900000)]);
    });
    test('an RD that begins again on the day the last one was paid in is not lost', () {
      final entries = [
        entry(d(2027, 1, 4), Kind.saved, 500000, goal: 'home'),
        entry(d(2027, 1, 4), Kind.taken, 1000000, goal: 'home'),
        entry(d(2027, 1, 2), Kind.saved, 1000000, goal: 'home'),
      ];
      expect(
        plan(
          [home(payBy: PayBy.year)],
          entries: entries,
          today: d(2027, 1, 4),
        ).all.single.pot,
        500000,
      );
    });
    test('a recurring payment that belongs to a saving goal, for as long as it goes out', () {
      final goal = car(elsewhere: true, repeat: 'rd');
      GoalPlan on(Day today, {Day? until}) => plan(
        [goal],
        repeats: [repeat('rd', 500000, category: 'bills', day: 10, until: until)],
        used: {
          'rd': {m(2027, 1)},
        },
        entries: [entry(d(2027, 1, 10), Kind.spent, 500000, repeat: 'rd')],
        today: today,
      );
      final s = on(d(2027, 1, 12)).all.single;
      expect((s.amount, s.gone, s.pays), (500000, 500000, m(2027, 2)));
      expect((s.goal as Saving).auto, (amount: 500000, day: 10, until: null));
      expect((on(d(2027, 1, 12), until: d(2027, 9, 10)).all.single.goal as Saving).auto!.until, m(2027, 9));
      expect((on(d(2027, 1, 12), until: d(2027, 1, 10)).all.single.goal as Saving).auto, isNull);
    });
    test('the EMI is what Money says', () {
      final s = plan([home()], repeats: [repeat('emi', 1600000)], today: d(2027, 1, 1)).all.single;
      expect(s.goal.monthly, 1600000);
      expect(plan([home()], today: d(2027, 1, 1)).all.single.goal.monthly, 1500000, reason: 'gone from Money');
    });
    test('an EMI left out this month is next month, also when Money thought it had ended', () {
      final s = plan(
        [home()],
        repeats: [repeat('emi', 1500000, until: d(2027, 1, 5))],
        used: {
          'emi': {m(2027, 1)},
        },
        today: d(2027, 1, 2),
      ).all.single;
      expect((s.grows, s.pays), (m(2027, 1), m(2027, 2)));
    });
  });

  group('What Money is told', () {
    ({List<Loan> loans, List<Repeat> repeats}) told(
      Loan loan,
      Repeat r, {
      List<Entry> entries = const [],
      Set<int> used = const {},
      required Day today,
    }) => upkeep(
      [loan],
      plan([loan], repeats: [r], entries: entries, used: {'emi': used}, today: today),
      entries: entries,
      repeats: [r],
      used: {'emi': used},
    );

    test('the day and the amount of the last EMI, once', () {
      final loan = home(owed: 4000000), r = told(loan, repeat('emi', 1500000), today: d(2027, 1, 1)).repeats.single;
      expect((r.id, r.until, r.last, r.amount, r.since), ('emi', d(2027, 3, 5), 1000000, 1500000, d(2027, 1, 1)));
      final again = told(loan, r, today: d(2027, 1, 1));
      expect([...again.loans, ...again.repeats], isEmpty);
    });
    test('no end for a loan that never ends, or an end that was wrong', () {
      final loan = home(rate: 90000),
          r = told(loan, repeat('emi', 1500000, until: d(2030, 1, 1), last: 5), today: d(2027, 1, 1)).repeats.single;
      expect((r.until, r.last), (null, null));
    });
    test('that nothing is owed any more, so no EMI follows', () {
      final loan = home(owed: 4000000), entries = [entry(d(2027, 1, 3), Kind.spent, 4000000, goal: 'home')];
      final r = told(loan, repeat('emi', 1500000), entries: entries, today: d(2027, 1, 4)).repeats.single;
      expect(nextDue(r, const {}, d(2027, 1, 4)), isNull);
      expect(told(loan, r, entries: entries, today: d(2027, 1, 4)).repeats, isEmpty);
    });
    test('an EMI that failed and was deleted is made up for at the end', () {
      final loan = home(owed: 3000000), used = {m(2027, 1), m(2027, 2)}, today = d(2027, 2, 6);
      final paid = [
        for (final k in [1, 2]) entry(d(2027, k, 5), Kind.spent, 1500000, repeat: 'emi'),
      ];
      expect(
        told(
          loan,
          repeat('emi', 1500000, until: d(2027, 2, 5), last: 1500000),
          entries: paid,
          used: used,
          today: today,
        ).repeats,
        isEmpty,
      );
      final r = told(
        loan,
        repeat('emi', 1500000, until: d(2027, 2, 5), last: 1500000),
        entries: [paid.first],
        used: used,
        today: today,
      ).repeats.single;
      expect((r.until, r.last), (d(2027, 3, 5), 1500000));
    });
    test('Goals learns of another amount or another day, and what is owed stays', () {
      final loan = home(owed: 10000000, rate: 12000), today = d(2027, 2, 10);
      final paid = [entry(d(2027, 2, 5), Kind.spent, 1500000, repeat: 'emi')], used = {m(2027, 1), m(2027, 2)};
      final before = plan([loan], repeats: [repeat('emi', 1500000)], entries: paid, used: {'emi': used}, today: today).all.single.amount;
      final now = told(loan, repeat('emi', 1700000, day: 20), entries: paid, used: used, today: today).loans.single;
      expect((now.monthly, now.dueDay), (1700000, 20));
      expect(
        plan([now], repeats: [repeat('emi', 1700000, day: 20)], entries: paid, used: {'emi': used}, today: today).all.single.amount,
        before,
      );
    });
    test('a loan whose EMI is gone from Money is left alone', () {
      final loan = home(),
          all = upkeep(
            [loan],
            plan([loan], today: d(2027, 1, 1)),
            entries: const [],
            repeats: const [],
            used: const {},
          );
      expect([...all.loans, ...all.repeats], isEmpty);
    });
  });

  group('Each month', () {
    final salary = repeat('salary', 8500000, category: salaryCategory, kind: Kind.income, day: 1);
    EachMonth of(List<Goal> goals, List<Repeat> repeats, Day today, {int everyday = 0}) =>
        eachMonth(plan(goals, repeats: repeats, everyday: everyday, today: today));

    test('is what comes in, less EMIs, other recurring payments and everyday spending, and what the goals need of the rest', () {
      final repeats = [
        salary,
        repeat('emi', 1500000),
        repeat('laptop', 420000),
        repeat('rent', 2200000, category: 'rent'),
        repeat('insurance', 1200000, category: 'bills', every: 12),
        repeat('bonus', 9900000, category: salaryCategory, kind: Kind.income, every: 12),
        repeat('old', 77700, until: d(2027, 1, 5)),
      ];
      final e = of([home(extra: 100000), car()], repeats, d(2027, 2, 1), everyday: 2000000);
      expect((e.income, e.emis, e.others, e.everyday), (8500000, 1920000, 2300000, 2000000));
      expect((e.left, e.goals, e.free), (2280000, 1350000, 930000));
    });
    test('counts a payment that belongs to a goal with the goals', () {
      final e = of([car(elsewhere: true, monthly: 100000, repeat: 'rd')], [salary, repeat('rd', 500000, category: 'bills')], d(2027, 2, 1));
      expect((e.others, e.left, e.goals), (0, 8500000, 600000));
    });
    test('counts the EMI of a loan that is not in Money any more', () {
      expect(of([home(repeat: 'gone')], [salary], d(2027, 2, 1)).emis, 1500000);
    });
    test('what a finished loan frees goes to the goals, until nothing is left to save for', () {
      final done = home(owed: 0), today = d(2027, 2, 1);
      expect(of([done, car()], [salary], today).goals, 2750000);
      expect(of([done, car(closed: today)], [salary], today).goals, 0);
    });
    test('the last EMI is not taken off once more on the day it pays the loan back', () {
      final today = d(2027, 2, 5), done = home(owed: 0);
      final e = of([done, car()], [salary, repeat('emi', 1500000, day: 5, until: today)], today);
      expect((e.emis, e.left, e.goals, e.free), (0, 8500000, 2750000, 5750000));
    });
  });

  group('The recurring payments to choose from', () {
    List<String> offered(List<Repeat> repeats, {List<Goal> goals = const [], bool loan = true, String? mine}) => [
      for (final r in toChoose(repeats, const {}, goals, loan: loan, mine: mine, today: d(2027, 1, 2))) r.id,
    ];
    test('are all that go out every month, whatever they are called and however they are paid', () {
      final all = [
        repeat('rent', 2200000, category: 'rent'),
        repeat('bike', 300000, category: 'other'),
        repeat('emi', 100000),
        Repeat(
          id: 'by card',
          title: 'Phone',
          category: loanCategory,
          kind: Kind.spent,
          side: Side.card,
          varies: true,
          amount: 250000,
          dayOfMonth: 3,
          month: m(2027, 1),
          since: d(2027, 1, 1),
        ),
        repeat('salary', 8500000, kind: Kind.income),
        repeat('insurance', 1200000, every: 12),
        repeat('over', 500000, until: d(2027, 1, 1)),
      ];
      expect(offered(all), ['by card', 'emi', 'rent', 'bike'], reason: 'loans first, then the largest');
      expect(offered(all, loan: false), ['rent', 'bike', 'by card', 'emi']);
    });
    test('leave out those of other goals, but not the own one', () {
      final all = [repeat('emi', 100000), repeat('rd', 500000)];
      expect(offered(all, goals: [home()]), ['rd']);
      expect(offered(all, goals: [home()], mine: 'emi'), ['rd', 'emi']);
    });
  });

  group('What is written into Money', () {
    test('for a goal kept elsewhere and for an extra payment', () {
      final day = d(2027, 1, 2);
      final put = entryFor(car(elsewhere: true), 1250000, day)!, back = entryFor(car(elsewhere: true), -50000, day)!;
      expect((put.kind, put.title, put.amount, put.goal, put.category), (Kind.saved, 'Saved for Car', 1250000, 'car', goalCategory));
      expect((back.kind, back.title, back.amount, back.goal), (Kind.taken, 'Back from Car', 50000, 'car'));
      final extra = entryFor(home(), 500000, day)!;
      expect(
        (extra.kind, extra.side, extra.title, extra.category, extra.goal),
        (Kind.spent, Side.debit, 'Extra for Home loan', loanCategory, 'home'),
      );
      expect(entryFor(car(), 1250000, day), isNull, reason: 'it stays in the bank account');
      final rd = potEntry(home(), 500000, day), out = potEntry(home(), -510000, day);
      expect((rd.kind, rd.title, rd.amount, rd.goal, rd.category), (Kind.saved, 'RD for Home loan', 500000, 'home', goalCategory));
      expect((out.kind, out.title, out.amount, out.goal), (Kind.taken, 'Back from the RD for Home loan', 510000, 'home'));
    });
  });

  group('The reminder', () {
    DateTime at(int y, int mo, int day, int hour) => DateTime(y, mo, day, hour);
    test('comes at nine on the owner\'s day, when there is something to ask', () {
      final r = goalReminder(plan([car()], today: d(2027, 1, 1)), at(2027, 1, 1, 8))!;
      expect((r.at, r.title, r.body), (at(2027, 1, 2, 9), '🎯 Your day for goals', 'Did you save for Car this month? Say so in Dear Day.'));
      expect(goalReminder(plan([car()], today: d(2027, 1, 2)), at(2027, 1, 2, 9))!.at, at(2027, 2, 2, 9));
    });
    test('does not come when nothing is asked', () {
      expect(goalReminder(plan([home()], today: d(2027, 1, 1)), at(2027, 1, 1, 8)), isNull);
      expect(goalReminder(plan([car(closed: d(2027, 1, 1))], today: d(2027, 1, 1)), at(2027, 1, 1, 8)), isNull);
    });
    test('names everything that will be asked about, also what gets free money', () {
      final trip = Saving(id: 'trip', name: 'Trip', emoji: '🏖️', from: d(2026, 12, 31), monthly: 0, target: 100000);
      final all = plan([trip, home(owed: 0), car()], today: d(2027, 1, 1));
      expect(goalReminder(all, at(2027, 1, 1, 8))!.body, 'Did you save for Trip and Car this month? Say so in Dear Day.');
    });
  });
}

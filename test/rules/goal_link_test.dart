import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/goals/rules/forecast.dart';
import 'package:dear_day/goals/rules/goal.dart';
import 'package:dear_day/goals/rules/link.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:flutter_test/flutter_test.dart';

Day d(int y, int m, int day) => Day.ymd(y, m, day);
int m(int y, int month) => monthOf(d(y, month, 1));

Saving car({bool elsewhere = false, int monthly = 1250000, Day? closed, int target = 60000000}) => Saving(
  id: 'car',
  name: 'Car',
  emoji: '🚗',
  from: d(2026, 12, 31),
  monthly: monthly,
  target: target,
  elsewhere: elsewhere,
  closed: closed,
);
Loan home({int owed = 36000000, int emi = 1500000, int extra = 0, int dueDay = 5, int rate = 0, Day? from}) => Loan(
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
  repeat: 'emi',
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
    test('is the salary, minus every EMI, minus what is saved', () {
      final repeats = [
        salary,
        repeat('emi', 1500000),
        repeat('laptop', 420000),
        repeat('rent', 2200000, category: 'rent'),
        repeat('insurance', 1200000, category: 'bills', every: 12),
        repeat('bonus', 9900000, category: salaryCategory, kind: Kind.income, every: 12),
        repeat('old', 77700, until: d(2027, 1, 5)),
      ];
      final e = eachMonth(plan([home(extra: 100000), car()], repeats: repeats, today: d(2027, 2, 1)), repeats, const {});
      expect((e.income, e.emis, e.savings, e.others), (8500000, 1920000, 1350000, 2300000));
      expect((e.left, e.free), (5230000, 2930000));
    });
    test('what a finished loan frees is saved, until nothing is left to save for', () {
      final done = home(owed: 0), today = d(2027, 2, 1);
      expect(eachMonth(plan([done, car()], repeats: [salary], today: today), [salary], const {}).savings, 2750000);
      expect(
        eachMonth(
          plan(
            [done, car(closed: today)],
            repeats: [salary],
            today: today,
          ),
          [salary],
          const {},
        ).savings,
        0,
      );
    });
  });

  group('What was really spent', () {
    Entry spent(Day day, int amount, {String? category, Kind kind = Kind.spent, Side side = Side.debit, String? repeat, String? goal}) =>
        Entry(
          id: '$day$amount$kind',
          day: day,
          kind: kind,
          side: side,
          amount: amount,
          category: category ?? '',
          repeat: repeat,
          goal: goal,
        );
    ({int each, int months, int last})? real(List<Entry> entries, Day today, {Day? from}) =>
        reallySpent(plan([home(), car()], today: today), entries, from: from);

    test('is the average of the last three whole months', () {
      final entries = [
        spent(d(2027, 1, 9), 900000),
        spent(d(2027, 2, 9), 1000000),
        spent(d(2027, 3, 9), 1500000),
        spent(d(2027, 4, 9), 3500000),
        spent(d(2027, 5, 2), 7000000),
      ];
      expect(real(entries, d(2027, 5, 10), from: d(2027, 1, 1)), (each: 2000000, months: 3, last: m(2027, 4)));
    });
    test('counts debit and credit card, but no card bill, no EMI, no extra payment and nothing that went to a goal', () {
      final entries = [
        spent(d(2027, 2, 3), 100000),
        spent(d(2027, 2, 4), 200000, side: Side.card),
        spent(d(2027, 2, 5), 1500000, category: loanCategory),
        spent(d(2027, 2, 6), 400000, category: 'other', repeat: 'emi'),
        spent(d(2027, 2, 7), 5000000, category: loanCategory, goal: 'home'),
        spent(d(2027, 2, 8), 1250000, kind: Kind.saved, goal: 'car'),
        spent(d(2027, 2, 9), 200000, kind: Kind.bill),
        spent(d(2027, 2, 10), 50000, kind: Kind.refund),
        spent(d(2027, 2, 1), 8500000, kind: Kind.income),
      ];
      expect(real(entries, d(2027, 3, 10), from: d(2027, 2, 1)), (each: 250000, months: 1, last: m(2027, 2)));
    });
    test('leaves out a month that Money knows only a part of', () {
      final entries = [spent(d(2027, 1, 20), 900000), spent(d(2027, 2, 9), 1000000)];
      expect(real(entries, d(2027, 3, 1), from: d(2027, 1, 15))!.months, 1);
      expect(real(entries, d(2027, 3, 1))!.months, 1); // without a first balance, the first entry says when it began
      expect(real(entries, d(2027, 2, 20), from: d(2027, 1, 15)), isNull);
      expect(real(const [], d(2027, 2, 20)), isNull);
    });
    test('counts a month without spending, and gives whole rupees', () {
      expect(real([spent(d(2027, 2, 9), 10000)], d(2027, 5, 1), from: d(2027, 2, 1)), (each: 3300, months: 3, last: m(2027, 4)));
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

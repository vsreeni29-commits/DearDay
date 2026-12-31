import 'dart:math' as math;

import '../../core/day_time.dart';
import '../../core/reminders.dart';
import '../../money/rules/categories.dart';
import '../../money/rules/ledger.dart';
import '../../money/rules/repeats.dart';
import 'forecast.dart';
import 'goal.dart';

/// Everything as it stands on [today], put together from what Goals keeps itself and from the entries of Money.
/// [used] are the settled months of each repeat.
GoalPlan planOf({
  required List<Goal> goals,
  required Map<String, List<Paid>> moves,
  required Map<String, Set<int>> answered,
  required Map<int, int> promised,
  required int askDay,
  required Iterable<Entry> entries,
  required Iterable<Repeat> repeats,
  required Map<String, Set<int>> used,
  required Day today,
}) {
  final paid = _paid(goals, entries);
  return GoalPlan(
    [
      for (final g in goals)
        if (g is Loan)
          () {
            final emi = emiOf(g, repeats), next = emi == null ? null : nextDue(_ending(emi, null, null), used[emi.id] ?? const {}, today);
            return standingOf(
              emi == null ? g : g.copyWith(monthly: emi.amount),
              emis: paid.emis[g.id] ?? const [],
              paid: paid.others[g.id] ?? const [],
              answered: answered[g.id] ?? const {},
              nextEmi: next == null ? null : monthOf(next.day),
              today: today,
            );
          }()
        else
          standingOf(
            g,
            paid: paid.others[g.id] ?? const [],
            inside: moves[g.id] ?? const [],
            answered: answered[g.id] ?? const {},
            today: today,
          ),
    ],
    today: today,
    askDay: askDay,
    promised: promised,
  );
}

/// What Money knows about each goal: its EMIs, and everything else that went to it or came back.
({Map<String, List<Paid>> emis, Map<String, List<Paid>> others}) _paid(Iterable<Goal> goals, Iterable<Entry> entries) {
  final loans = {
    for (final g in goals)
      if (g is Loan && g.repeat != null) g.repeat!: g.id,
  };
  final emis = <String, List<Paid>>{}, others = <String, List<Paid>>{};
  for (final e in entries) {
    if (e.goal case final id?) (others[id] ??= []).add((day: e.day, amount: e.kind == Kind.taken ? -e.amount : e.amount));
    if (loans[e.repeat] case final id? when e.kind == Kind.spent) (emis[id] ??= []).add((day: e.day, amount: e.amount));
  }
  return (emis: emis, others: others);
}

/// Everything in Money that went to [goal], also its EMIs.
List<Paid> paidTo(Goal goal, Iterable<Entry> entries) {
  final paid = _paid([goal], entries);
  return [...?paid.emis[goal.id], ...?paid.others[goal.id]];
}

/// The EMI of [loan] in Money. Null when it is not there any more.
Repeat? emiOf(Loan loan, Iterable<Repeat> repeats) => repeats.where((r) => r.id == loan.repeat).firstOrNull;

/// The EMI of [loan], to put it into Money again from its next date on. What was paid keeps belonging to it.
Repeat emiFor(Loan loan, Day today) {
  final month = monthOf(today), next = dayIn(month, loan.dueDay) > today ? month : month + 1;
  return Repeat(
    id: loan.repeat!,
    title: loan.name,
    category: loanCategory,
    kind: Kind.spent,
    amount: loan.monthly,
    dayOfMonth: loan.dueDay,
    month: next,
    since: dayIn(next, loan.dueDay),
  );
}

Repeat _ending(Repeat r, Day? until, int? last) => Repeat(
  id: r.id,
  title: r.title,
  category: r.category,
  kind: r.kind,
  amount: r.amount,
  side: r.side,
  dayOfMonth: r.dayOfMonth,
  every: r.every,
  month: r.month,
  since: r.since,
  until: until,
  last: last,
  varies: r.varies,
);

/// What has to be written so that Goals and Money agree. Money learns when the last EMI is and how much it is, so nothing enters
/// itself after a loan has ended, even if the app stays closed for months. Goals learns of another amount or day that was chosen
/// in Money. Empty when nothing is new.
({List<Loan> loans, List<Repeat> repeats}) upkeep(
  List<Goal> goals,
  GoalPlan plan, {
  required Iterable<Entry> entries,
  required Iterable<Repeat> repeats,
  required Map<String, Set<int>> used,
}) {
  final loans = <Loan>[], ends = <Repeat>[], today = plan.today;
  for (final s in plan.all) {
    final goal = s.goal;
    if (goal is! Loan) continue;
    final emi = emiOf(goal, repeats), stored = goals.firstWhere((g) => g.id == goal.id) as Loan;
    if (emi == null) continue;
    if (stored.dueDay != emi.dayOfMonth) {
      // The interest of the past was added on the old day. From here on it is the new one.
      loans.add(
        corrected(stored, s.amount, paid: paidTo(goal, entries), today: today).copyWith(monthly: emi.amount, dueDay: emi.dayOfMonth),
      );
      continue;
    }
    if (stored.monthly != emi.amount) loans.add(stored.copyWith(monthly: emi.amount));
    if (s.reached case final day?) {
      if (nextDue(emi, used[emi.id] ?? const {}, today) != null) ends.add(_ending(emi, day, emi.last));
      continue;
    }
    final end = lastEmi(s, today: today);
    if (emi.until != end?.day || emi.last != end?.amount) ends.add(_ending(emi, end?.day, end?.amount));
  }
  return (loans: loans, repeats: ends);
}

/// The entry in Money for [amount] that went to [goal], or came back from it when it is below zero. Null when the money stays in
/// the bank account.
Entry? entryFor(Goal goal, int amount, Day day, {String id = '', int? minute}) => switch (goal) {
  Loan() => Entry(
    id: id,
    day: day,
    minute: minute,
    kind: Kind.spent,
    amount: amount,
    category: loanCategory,
    title: 'Extra for ${goal.name}',
    goal: goal.id,
  ),
  Saving(elsewhere: true) => Entry(
    id: id,
    day: day,
    minute: minute,
    kind: amount < 0 ? Kind.taken : Kind.saved,
    amount: amount.abs(),
    category: goalCategory,
    title: '${amount < 0 ? 'Back from' : 'Saved for'} ${goal.name}',
    goal: goal.id,
  ),
  Saving() => null,
};

/// Where the money of a month goes, in paise.
class EachMonth {
  const EachMonth({this.income = 0, this.emis = 0, this.savings = 0, this.others = 0});

  /// What comes in every month, what EMIs take, and what goes to goals besides.
  final int income, emis, savings;

  /// Everything else that repeats, such as rent. What comes less often is spread over its months.
  final int others;

  int get left => income - emis - savings;
  int get free => left - others;
}

EachMonth eachMonth(GoalPlan plan, Iterable<Repeat> repeats, Map<String, Set<int>> used) {
  var income = 0, emis = 0, others = 0, savings = 0;
  final ours = _emisOf(plan);
  for (final r in repeats) {
    if (nextDue(r, used[r.id] ?? const {}, plan.today) == null) continue;
    if (r.kind == Kind.income) {
      if (r.every == 1) income += r.amount;
    } else if (ours.contains(r.id) || r.category == loanCategory && r.every == 1) {
      emis += r.amount;
    } else {
      others += (r.amount / r.every).round();
    }
  }
  final open = plan.all.any((s) => s.reached == null);
  for (final s in plan.all) {
    if (s.reached == null) savings += s.goal.asked;
    if (s.reached != null && open) savings += s.goal.each;
  }
  return EachMonth(income: income, emis: emis, savings: savings, others: others);
}

/// What was really spent in a month besides EMIs and goals: the average of the last three whole months, in whole rupees. [last] is
/// the latest of them. A month is whole when Money knows it from its first day on, by the first balance [from] or else by the first
/// entry. Null as long as there is none.
({int each, int months, int last})? reallySpent(GoalPlan plan, Iterable<Entry> entries, {Day? from}) {
  final begin = from ?? entries.map((e) => e.day).fold<Day?>(null, (a, b) => a == null || b < a ? b : a);
  if (begin == null) return null;
  final first = begin == begin.firstOfMonth ? monthOf(begin) : monthOf(begin) + 1, last = monthOf(plan.today) - 1;
  final months = math.min(3, last - first + 1);
  if (months < 1) return null;
  final emis = _emisOf(plan);
  final sum = entries
      .where((e) => monthOf(e.day) > last - months && monthOf(e.day) <= last)
      .where((e) => e.category != loanCategory && !emis.contains(e.repeat))
      .fold(0, (sum, e) => sum + (e.kind == Kind.spent ? e.amount : (e.kind == Kind.refund ? -e.amount : 0)));
  return (each: (sum / months / 100).round() * 100, months: months, last: last);
}

/// The EMIs of loans, by their numbers in Money.
Set<String> _emisOf(GoalPlan plan) => {
  for (final s in plan.all)
    if (s.goal case Loan(:final repeat?)) repeat,
};

/// "Car", "Car and Trip", "Car, Trip and Phone".
String namesOf(Iterable<String> names) {
  final all = names.toList();
  return all.length < 2 ? all.join() : '${all.sublist(0, all.length - 1).join(', ')} and ${all.last}';
}

/// At nine on the owner's day, while there is something to ask.
Reminder? goalReminder(GoalPlan plan, DateTime now) {
  var month = monthOf(plan.today);
  DateTime at() => dayIn(month, plan.askDay).at(9 * 60);
  if (!at().isAfter(now)) month++;
  final given = plan.forecast();
  final names = [
    for (final s in plan.all)
      if (s.reached == null && !s.answered.contains(month) && dayIn(month, plan.askDay) > s.goal.from)
        if (s.goal.asked > 0 || s.goal is Saving && _gets(given.of(s.goal.id), month - given.now)) s.goal.name,
  ];
  if (names.isEmpty) return null;
  final body = 'Did you save for ${namesOf(names)} this month? Say so in Dear Day.';
  return Reminder(id: reminderId('goals|$month|$body'), at: at(), title: '🎯 Your day for goals', body: body);
}

bool _gets(Track track, int month) => month < track.given.length && track.given[month] > 0;

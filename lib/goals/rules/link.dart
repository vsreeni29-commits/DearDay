import '../../core/day_time.dart';
import '../../core/reminders.dart';
import '../../money/rules/categories.dart';
import '../../money/rules/ledger.dart';
import '../../money/rules/repeats.dart';
import 'forecast.dart';
import 'goal.dart';
import 'room.dart';

/// Everything as it stands on [today], put together from what Goals keeps itself and from the entries of Money, the newest first.
/// [used] are the settled months of each repeat, and [room] is what Money leaves for goals.
GoalPlan planOf({
  required List<Goal> goals,
  required Map<String, List<Paid>> moves,
  required Map<String, Set<int>> answered,
  required Map<int, int> promised,
  required int askDay,
  required Iterable<Entry> entries,
  required Iterable<Repeat> repeats,
  required Map<String, Set<int>> used,
  Room? room,
  required Day today,
}) {
  final paid = _paid(goals, entries);
  Standing standing(Goal g) {
    final payment = paymentOf(g, repeats), done = used[payment?.id] ?? const <int>{};
    final next = payment == null ? null : nextDue(g is Loan ? _ending(payment, null, null) : payment, done, today);
    return standingOf(
      switch (g) {
        Loan() => payment == null ? g : g.copyWith(monthly: payment.amount),
        Saving() => g.copyWith(
          auto: () => payment == null || next == null
              ? null
              : (amount: payment.amount, day: payment.dayOfMonth, until: payment.until == null ? null : monthOf(payment.until!)),
        ),
      },
      emis: paid.own[g.id] ?? const [],
      paid: paid.others[g.id] ?? const [],
      inside: moves[g.id] ?? const [],
      pot: paid.pots[g.id] ?? const [],
      answered: answered[g.id] ?? const {},
      nextEmi: next == null ? null : monthOf(next.day),
      today: today,
    );
  }

  return GoalPlan([for (final g in goals) standing(g)], today: today, askDay: askDay, promised: promised, room: room);
}

/// What Money knows about each goal: its own recurring payment, everything else that went to it or came back, and what was saved for a
/// loan, the oldest first.
({Map<String, List<Paid>> own, Map<String, List<Paid>> others, Map<String, List<Paid>> pots}) _paid(
  Iterable<Goal> goals,
  Iterable<Entry> entries,
) {
  final tagged = {for (final g in goals) ?repeatOf(g): g.id};
  final loans = {
    for (final g in goals)
      if (g is Loan) g.id,
  };
  final own = <String, List<Paid>>{}, others = <String, List<Paid>>{}, pots = <String, List<Paid>>{};
  for (final e in entries.toList().reversed) {
    if (e.goal case final id?) {
      final pot = loans.contains(id) && e.kind != Kind.spent;
      ((pot ? pots : others)[id] ??= []).add((day: e.day, amount: e.kind == Kind.taken ? -e.amount : e.amount));
    }
    if (tagged[e.repeat] case final id? when e.kind == Kind.spent) (own[id] ??= []).add((day: e.day, amount: e.amount));
  }
  return (own: own, others: others, pots: pots);
}

/// Everything in Money that went to [goal], also by itself.
List<Paid> paidTo(Goal goal, Iterable<Entry> entries) {
  final paid = _paid([goal], entries);
  return [...?paid.own[goal.id], ...?paid.others[goal.id]];
}

/// The recurring payment of Money that belongs to [goal].
String? repeatOf(Goal goal) => switch (goal) {
  Loan(:final repeat) || Saving(:final repeat) => repeat,
};

/// The same payment itself. Null when it is not in Money any more.
Repeat? paymentOf(Goal goal, Iterable<Repeat> repeats) {
  final id = repeatOf(goal);
  return id == null ? null : repeats.where((r) => r.id == id).firstOrNull;
}

/// The recurring payments that can belong to a goal: all that still go out every month, but not those of other [goals]. [mine] is the
/// one this goal has. EMIs come first for a loan and last for a saving goal, and the largest one before the others.
List<Repeat> toChoose(
  Iterable<Repeat> repeats,
  Map<String, Set<int>> used,
  Iterable<Goal> goals, {
  required bool loan,
  String? mine,
  required Day today,
}) {
  final taken = {for (final g in goals) repeatOf(g)};
  bool first(Repeat r) => (r.category == loanCategory) == loan;
  return [
    for (final r in repeats)
      if (r.kind == Kind.spent && r.every == 1 && (r.id == mine || !taken.contains(r.id)))
        if (nextDue(r, used[r.id] ?? const {}, today) != null) r,
  ]..sort((a, b) => first(a) == first(b) ? b.amount.compareTo(a.amount) : (first(a) ? -1 : 1));
}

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

/// The same payment, with [today] as the last day it can come.
Repeat endedOn(Repeat r, Day today) => _ending(r, today, null);

/// The same payment, without the end that its loan gave it.
Repeat goingOn(Repeat r) => _ending(r, null, null);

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
    final emi = paymentOf(goal, repeats), stored = goals.firstWhere((g) => g.id == goal.id) as Loan;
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

/// The entry in Money for [amount] that was saved for [loan] in an RD, or came back from it when it is below zero.
Entry potEntry(Loan loan, int amount, Day day, {String id = ''}) => Entry(
  id: id,
  day: day,
  kind: amount < 0 ? Kind.taken : Kind.saved,
  amount: amount.abs(),
  category: goalCategory,
  title: '${amount < 0 ? 'Back from the RD' : 'RD'} for ${loan.name}',
  goal: loan.id,
);

/// Where the money of a month goes, in paise.
class EachMonth {
  const EachMonth({this.income = 0, this.emis = 0, this.others = 0, this.everyday = 0, this.goals = 0});

  /// What comes in every month, and what EMIs take.
  final int income, emis;

  /// Everything else that repeats, such as rent. What comes less often is spread over its months.
  final int others;

  /// What life costs besides.
  final int everyday;

  /// What the goals need: their monthly amounts, the payments that go to them by themselves, and the money that got free for them.
  final int goals;

  /// What can be saved, and what is still free after the goals. Both can be below zero.
  int get left => income - emis - others - everyday;
  int get free => left - goals;
}

EachMonth eachMonth(GoalPlan plan) {
  final room = plan.room, now = monthOf(plan.today);
  // Those that are counted with the goals, or not at all: the EMI of a loan that was just paid back goes to the goals from now on.
  final loans = <String>{}, others = <String>{};
  var emis = 0, goals = 0;
  final open = plan.all.where((s) => s.reached == null);
  for (final s in plan.all) {
    final id = repeatOf(s.goal);
    if (s.goal is Loan) {
      if (id != null && (room?.has(id) ?? false)) {
        (s.reached == null ? loans : others).add(id);
      } else if (s.reached == null) {
        emis += s.goal.monthly;
      }
      if (s.reached == null) goals += s.goal.asked;
    } else if (s.reached == null) {
      if (id != null) others.add(id);
      goals += s.goal.each;
    }
    if (s.reached != null && open.isNotEmpty) goals += s.goal is Loan ? s.goal.each : s.goal.asked;
  }
  if (room == null) return EachMonth(emis: emis, goals: goals);
  bool emi(Repeat r) => loans.contains(r.id) || r.category == loanCategory && r.every == 1 && !others.contains(r.id);
  return EachMonth(
    income: room.income(now),
    emis: emis + room.payments(now, emi),
    others: room.payments(now, (r) => !emi(r) && !others.contains(r.id)),
    everyday: room.everyday,
    goals: goals,
  );
}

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

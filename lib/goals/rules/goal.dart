import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/day_time.dart';

/// Something to reach, in its place on the owner's list. Amounts are in paise, months as [monthOf] counts them.
@immutable
sealed class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.emoji,
    this.colour = 0,
    required this.from,
    required this.start,
    required this.monthly,
    this.rate = 0,
    this.by,
    this.closed,
  });
  final String id, name, emoji;
  final int colour;

  /// The day [start] was true. What happened from that day on is added to it.
  final Day from;

  /// What was saved elsewhere, or what was owed.
  final int start;

  /// Interest a year, in thousandths of a percent.
  final int rate;

  /// The amount that is saved each month, or the EMI.
  final int monthly;

  /// The month it is wished for.
  final int? by;

  /// The day it was put away, reached or not.
  final Day? closed;

  /// What goes to it each month as long as it is not reached, and is free afterwards.
  int get each;

  /// The part of [each] that the owner is asked about. An EMI pays itself.
  int get asked;

  /// The same with another amount to be asked about.
  Goal asking(int amount);
}

/// A recurring payment of Money that goes to a saving goal by itself, on [day] of each month. [until] is its last month.
typedef Auto = ({int amount, int day, int? until});

final class Saving extends Goal {
  const Saving({
    required super.id,
    required super.name,
    required super.emoji,
    super.colour,
    required super.from,
    super.start = 0,
    required super.monthly,
    super.rate,
    super.by,
    super.closed,
    required this.target,
    this.elsewhere = false,
    this.repeat,
    this.auto,
  });
  final int target;

  /// Whether the money leaves the bank account, for example for a fixed deposit.
  final bool elsewhere;

  /// The payment in Money that belongs to it, and what Money says about that. It is null when it does not go out any more.
  final String? repeat;
  final Auto? auto;

  @override
  int get each => monthly + (auto?.amount ?? 0);
  @override
  int get asked => monthly;
  @override
  Saving asking(int amount) => copyWith(monthly: amount);

  Saving copyWith({
    Day? from,
    int? start,
    int? monthly,
    Day? closed,
    int? Function()? by,
    String? Function()? repeat,
    Auto? Function()? auto,
  }) => Saving(
    id: id,
    name: name,
    emoji: emoji,
    colour: colour,
    from: from ?? this.from,
    start: start ?? this.start,
    monthly: monthly ?? this.monthly,
    rate: rate,
    closed: closed ?? this.closed,
    target: target,
    elsewhere: elsewhere,
    by: by == null ? this.by : by(),
    repeat: repeat == null ? this.repeat : repeat(),
    auto: auto == null ? this.auto : auto(),
  );
}

/// How the money on top of the EMI gets to a loan.
enum PayBy {
  /// Every month at once.
  month,

  /// It is saved in an RD for a year. Then all of it is paid in, and the next RD begins.
  year,

  /// It is saved until it covers what is owed. Then it closes the loan.
  end,
}

final class Loan extends Goal {
  const Loan({
    required super.id,
    required super.name,
    required super.emoji,
    super.colour,
    required super.from,
    required super.start,
    required super.monthly,
    super.rate,
    super.by,
    super.closed,
    required this.whole,
    this.extra = 0,
    this.payBy = PayBy.month,
    this.potRate = 0,
    this.later,
    required this.dueDay,
    this.repeat,
  });

  /// What was owed when it was entered, to show how far it is.
  final int whole;

  /// Paid or saved each month on top of the EMI.
  final int extra;
  final PayBy payBy;

  /// The interest a year on what is saved for it, in thousandths of a percent.
  final int potRate;

  /// What is saved is not to be paid in before this month, because the owner wants to wait.
  final int? later;

  /// The day of the month the EMI is due and the interest is added.
  final int dueDay;

  /// The EMI in Money.
  final String? repeat;

  @override
  int get each => monthly + extra;
  @override
  int get asked => extra;
  @override
  Loan asking(int amount) => copyWith(extra: amount);

  Loan copyWith({
    Day? from,
    int? start,
    int? monthly,
    int? extra,
    PayBy? payBy,
    int? potRate,
    int? Function()? later,
    int? Function()? by,
    int? dueDay,
    String? repeat,
  }) => Loan(
    id: id,
    name: name,
    emoji: emoji,
    colour: colour,
    from: from ?? this.from,
    start: start ?? this.start,
    monthly: monthly ?? this.monthly,
    rate: rate,
    closed: closed,
    whole: whole,
    extra: extra ?? this.extra,
    payBy: payBy ?? this.payBy,
    potRate: potRate ?? this.potRate,
    later: later == null ? this.later : later(),
    by: by == null ? this.by : by(),
    dueDay: dueDay ?? this.dueDay,
    repeat: repeat ?? this.repeat,
  );
}

/// The interest of one month on [amount], rounded to the nearest paisa.
int interestOf(int amount, int rate) => (amount * rate + 600000) ~/ 1200000;

enum _Step { interest, paid, inside }

int _sum(Iterable<Paid> all) => all.fold(0, (sum, p) => sum + p.amount);

/// Money that went to a goal, or came back from it when it is below zero.
typedef Paid = ({Day day, int amount});

/// How far a goal is on one day.
@immutable
class Standing {
  const Standing(
    this.goal, {
    required this.amount,
    this.inside = 0,
    this.pot = 0,
    this.potFrom,
    this.reached,
    this.took = 0,
    this.gone = 0,
    required this.grows,
    required this.pays,
    this.answered = const {},
  });
  final Goal goal;

  /// What is kept elsewhere, or what is owed.
  final int amount;

  /// What is set aside inside the bank account.
  final int inside;

  /// What is saved for a loan and not paid in yet, and the month that began.
  final int pot;
  final int? potFrom;

  /// The day nothing was left to do.
  final Day? reached;

  /// The EMIs that were paid in the month it was reached, and in the running one.
  final int took, gone;

  /// The next month that adds interest, and the next one with an EMI, or with the payment that goes to a saving goal by itself.
  final int grows, pays;

  /// The months whose question was answered.
  final Set<int> answered;

  /// The same with other numbers for the goal. With more to do than before it is open again.
  Standing as(Goal goal, {int? amount, int? inside, int? pot, int? pays}) {
    Standing at(Day? reached, int took) => Standing(
      goal,
      amount: amount ?? this.amount,
      inside: inside ?? this.inside,
      pot: pot ?? this.pot,
      potFrom: pot == 0 ? null : potFrom,
      reached: reached,
      took: took,
      gone: gone,
      grows: grows,
      pays: pays ?? this.pays,
      answered: answered,
    );
    final open = at(null, 0);
    return goal.closed == null && open.left > 0 ? open : at(reached, took);
  }

  /// What is saved altogether, or was paid back.
  int get there => switch (goal) {
    Saving() => amount + inside,
    final Loan l => max(0, l.whole - amount),
  };

  /// What is still to be saved, or paid back.
  int get left => switch (goal) {
    final Saving s => max(0, s.target - there),
    Loan() => amount,
  };

  /// From 0 to 1.
  double get share => switch (goal) {
    final Saving s => s.target <= 0 ? 1 : (there / s.target).clamp(0, 1).toDouble(),
    final Loan l => l.whole <= 0 ? 1 : (there / l.whole).clamp(0, 1).toDouble(),
  };
}

/// Works out how far [goal] is on [today]: what it started with, then every payment and all interest in the order of their days.
/// [emis] went to it by themselves, [paid] went to it from the bank account, and [inside] is set aside in it. [pot] is what was saved for
/// a loan, in the order it was written. When some of it comes back, that is all of it. [nextEmi] is the month of the next EMI, when it is
/// known to be another one than the next due day says.
Standing standingOf(
  Goal goal, {
  Iterable<Paid> emis = const [],
  Iterable<Paid> paid = const [],
  Iterable<Paid> inside = const [],
  Iterable<Paid> pot = const [],
  Set<int> answered = const {},
  int? nextEmi,
  required Day today,
}) {
  final last = monthOf(today), dueDay = goal is Loan ? goal.dueDay : 1;
  bool counts(Paid p) => p.day >= goal.from && p.day <= today;
  // Interest first, then the payments of the same day.
  final steps = <({Day day, int amount, _Step what})>[
    if (goal is Loan || goal.rate > 0)
      for (var m = monthOf(goal.from); m <= last; m++)
        if (dayIn(m, dueDay) case final day when day > goal.from && day <= today) (day: day, amount: 0, what: _Step.interest),
    for (final p in emis.followedBy(paid).where(counts)) (day: p.day, amount: p.amount, what: _Step.paid),
    for (final p in inside)
      if (p.day <= today) (day: p.day, amount: p.amount, what: _Step.inside),
  ]..sort((a, b) => a.day == b.day ? a.what.index.compareTo(b.what.index) : a.day.compareTo(b.day));

  var amount = goal.start, set = 0;
  Day? reached;
  void look(Day day) {
    final there = switch (goal) {
      Saving() => amount + set >= goal.target,
      Loan() => amount <= 0,
    };
    reached = there ? reached ?? day : null;
  }

  look(goal.from);
  for (final step in steps) {
    if (goal is Loan && amount <= 0) break;
    switch (step.what) {
      case _Step.interest:
        amount += interestOf(amount, goal.rate);
      case _Step.paid:
        amount = goal is Loan ? max(0, amount - step.amount) : amount + step.amount;
      case _Step.inside:
        set += step.amount;
    }
    look(step.day);
  }
  if (goal.closed case final closed? when reached == null || closed < reached!) reached = closed;
  final next = dayIn(last, dueDay) > today ? last : last + 1;
  final pays = goal is Saving && goal.auto != null && dayIn(last, goal.auto!.day) > today ? last : (goal is Saving ? last + 1 : next);
  final (saved, savedFrom) = goal is Loan ? _potOf(goal, pot, today) : (0, null);
  return Standing(
    goal,
    amount: amount,
    inside: set,
    pot: saved,
    potFrom: savedFrom,
    reached: reached,
    gone: _sum(emis.where((p) => p.day <= today && monthOf(p.day) == last)),
    took: reached == null ? 0 : _sum(emis.where((p) => counts(p) && monthOf(p.day) == monthOf(reached!))),
    grows: goal is Loan ? next : last + 1,
    pays: nextEmi ?? pays,
    answered: answered,
  );
}

/// What is saved for [loan] on [today], and since when.
(int, int?) _potOf(Loan loan, Iterable<Paid> pot, Day today) {
  final all = [
    for (final (i, p) in pot.indexed)
      if (p.day <= today) (i, p),
  ]..sort((a, b) => a.$2.day == b.$2.day ? a.$1.compareTo(b.$1) : a.$2.day.compareTo(b.$2.day));
  var sum = 0, from = 0;
  void grow(int to) {
    for (; from < to && sum > 0; from++) {
      sum += interestOf(sum, loan.potRate);
    }
    from = to;
  }

  int? began;
  for (final (_, p) in all) {
    grow(monthOf(p.day));
    sum = p.amount < 0 ? 0 : sum + p.amount;
    began = sum == 0 ? null : began ?? monthOf(p.day);
  }
  grow(monthOf(today));
  return (sum, began);
}

/// The same goal with [amount] as it really is today: what is owed, or what is kept elsewhere. [paid] is everything that went
/// to it, also EMIs. What was paid today is part of [amount] already.
G corrected<G extends Goal>(G goal, int amount, {Iterable<Paid> paid = const [], required Day today}) {
  final done = _sum(paid.where((p) => p.day == today));
  return switch (goal as Goal) {
    final Loan l => l.copyWith(from: today, start: amount + done),
    final Saving s => s.copyWith(from: today, start: amount - done),
  } as G;
}

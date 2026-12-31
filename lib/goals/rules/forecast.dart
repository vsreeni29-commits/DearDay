import 'dart:math';

import '../../core/day_time.dart';
import 'goal.dart';
import 'room.dart';

/// How far a forecast looks ahead. What takes longer has no date.
const mostMonths = 600;

/// More than any loan can be. One that grows beyond it will never be paid back.
const _tooMuch = 150000000000;

/// What is to come for one goal.
class Track {
  /// The month it is reached. Null when it never is, or not within [mostMonths].
  int? reached;

  /// The interest that is still to be paid, or earned.
  int interest = 0;

  /// What the money earns that is saved for a loan, and when it is paid in.
  int earned = 0;
  final lumps = <Lump>[];

  /// What it gets in each month, from this one on.
  final given = <int>[];

  /// The goal that gets its monthly amount once it is reached.
  String? next;

  /// What is left for it next month, when that is less than it asks for.
  int? tight;
}

/// What was saved for a loan is paid into it.
typedef Lump = ({int month, int amount});

class Forecast {
  const Forecast(this.now, this.tracks);

  /// The month of today, where [Track.given] begins.
  final int now;
  final Map<String, Track> tracks;
  Track of(String id) => tracks[id]!;

  /// The month everything is reached that can be reached.
  int? get last => tracks.values.map((t) => t.reached).nonNulls.fold<int?>(null, (a, b) => a == null || b > a ? b : a);
}

/// The question whether [amount] went to [goal] in a month. [free] is how much more that is than its own monthly amount, because
/// other goals gave theirs. Below zero, it needs less and leaves the rest to others.
typedef Ask = ({Goal goal, int month, int amount, int free});

/// The question whether the [pot] that was saved for a loan came back on [day], and [amount] of it was paid into the loan.
typedef PayIn = ({Loan goal, Day day, int pot, int amount});

/// What happens when [goal] is reached: [amount] a month is free, and goes [to] the next one.
typedef Handover = ({int month, Goal goal, int amount, Goal? to});

/// One goal while the months go by.
class _Run {
  _Run(this.s) : amount = s.amount, inside = s.inside, pot = s.pot, potFrom = s.potFrom, day = s.reached;
  final Standing s;
  final track = Track();
  int amount, inside, pot;
  int? potFrom;
  bool lost = false;

  /// What went to it by itself in the month that is lived through.
  int gone = 0;

  /// The day it was reached.
  Day? day;

  Goal get goal => s.goal;
  bool get open => day == null && !lost;
  int get need => switch (goal) {
    final Saving g => max(0, g.target - amount - inside),
    Loan() => amount,
  };

  /// What can still be put aside for it.
  int get wants => max(0, need - pot);

  /// What goes to it by itself in [month], and on which day.
  ({int amount, int day})? auto(int month) => switch (goal) {
    final Loan g when month >= s.pays => (amount: g.monthly, day: g.dueDay),
    Saving(:final auto?) when month >= s.pays && (auto.until ?? month) >= month => (amount: auto.amount, day: auto.day),
    _ => null,
  };

  /// What it leaves to others in a [month] after it was reached. A payment of Money that still goes out for it is not free.
  int frees(int month) => switch (goal) {
    Loan() => goal.each,
    Saving(:final auto) => goal.asked + (auto == null || s.reached != null || (auto.until ?? month) < month ? 0 : auto.amount),
  };

  void grow(int month, Day on) {
    if (month < s.grows) return;
    final more = interestOf(amount, goal.rate);
    amount += more;
    track.interest += more;
    if (amount > _tooMuch && goal is Loan) lost = true;
    if (need == 0) day ??= on;
  }

  void growPot() {
    final more = interestOf(pot, (goal as Loan).potRate);
    pot += more;
    track.earned += more;
  }

  int give(int most, Day on) {
    final sum = min(most, need);
    if (goal case final Saving g) {
      g.elsewhere ? amount += sum : inside += sum;
    } else {
      amount -= sum;
    }
    if (track.given.isNotEmpty) track.given.last += sum;
    if (need == 0) day ??= on;
    return sum;
  }

  /// The amount the owner is asked about. For a loan it may be saved first.
  int save(int most, Day on) {
    final g = goal;
    if (g is! Loan || g.payBy == PayBy.month) return give(most, on);
    final sum = min(most, wants);
    if (sum > 0) potFrom ??= monthOf(on);
    pot += sum;
    if (track.given.isNotEmpty) track.given.last += sum;
    return sum;
  }

  /// The month from which on what was saved can be paid in.
  int? get due => switch (goal) {
    Loan(:final payBy, :final later) when pot > 0 && open =>
      pot >= amount || payBy == PayBy.month ? later ?? 0 : (payBy == PayBy.year ? max(potFrom! + 12, later ?? 0) : null),
    _ => null,
  };

  void payIn(int month, Day on, {bool closing = false}) {
    if ((due ?? month + 1) > month || closing && pot < amount) return;
    final sum = min(pot, amount);
    amount -= sum;
    pot = 0;
    potFrom = null;
    track.lumps.add((month: month, amount: sum));
    if (need == 0) day ??= on;
  }
}

/// All goals in the owner's order, and what the owner decided about them.
class GoalPlan {
  const GoalPlan(this.all, {required this.today, required this.askDay, this.promised = const {}, this.room});
  final List<Standing> all;
  final Day today;

  /// The day of the month the owner is asked, and saves.
  final int askDay;

  /// The free money that was given to goals by the answers of a month, so no month gives it twice.
  final Map<int, int> promised;

  /// What Money leaves for goals. Without it nothing is limited.
  final Room? room;

  /// The payments of Money that are counted here, with their goals.
  Set<String> get _ours => {
    for (final s in all)
      if (s.goal case Loan(:final repeat?)) repeat else if (s.goal case Saving(:final repeat?) when s.reached == null) repeat,
  };

  /// What is left in [month] once everything has gone out that goes out by itself. Null when that is not known.
  int? _left(List<_Run> runs, int month, Set<String> ours) {
    var left = room?.left(month, without: ours);
    if (left == null) return null;
    for (final r in runs) {
      left = left! - r.gone;
      if (r.open && r.gone == 0) {
        // What is still to come this month, or went out before the goal was entered.
        final before = month == monthOf(today) && r.s.pays == month + 1;
        if (r.auto(before ? month + 1 : month) case final auto?) left -= min(auto.amount, r.need + interestOf(r.need, r.goal.rate));
      }
      if (r.s.answered.contains(month)) left -= r.goal.asked;
    }
    return max(0, left! - (promised[month] ?? 0));
  }

  /// Whether the question of the month of [day] is still open, or to come.
  static bool _asked(Standing s, Day day) => day > s.goal.from && !s.answered.contains(monthOf(day));

  /// What the goals get on the owner's [day] of a month: first their own amounts, then the free money in the order of the list.
  /// [over] is what this month has left over already, and nothing beyond [left] is given. [agreed] amounts are given all the same.
  Map<_Run, ({int amount, int free})> _give(List<_Run> runs, Day day, {int over = 0, int? left, bool agreed = false, bool share = true}) {
    final month = monthOf(day), got = <_Run, ({int amount, int free})>{};
    var free = over - (promised[month] ?? 0), rest = left ?? _tooMuch;
    for (final r in runs) {
      if (r.day case final on? when monthOf(on) < month) {
        free += r.frees(month);
      } else if (r.s.reached case final on? when monthOf(on) == month && on <= day && !r.s.answered.contains(month)) {
        free += r.frees(month) - (r.goal is Loan ? r.s.took : 0);
      }
    }
    final asked = [
      for (final r in runs)
        if (r.open && _asked(r.s, day)) r,
    ];
    final most = {for (final r in asked) r: min(r.goal.asked, r.wants)};
    for (final r in asked) {
      final own = r.save(agreed ? r.goal.asked : min(r.goal.asked, rest), day);
      free += r.goal.asked - own;
      rest -= own;
      got[r] = (amount: own, free: own - r.goal.asked);
    }
    for (final r in asked) {
      if (!share || min(free, rest) <= 0) break;
      if (r.wants == 0) continue;
      final more = r.save(min(free, rest), day);
      free -= more;
      rest -= more;
      got[r] = (amount: got[r]!.amount + more, free: got[r]!.free + more);
    }
    if (month == monthOf(today) + 1) {
      for (final MapEntry(key: r, value: g) in got.entries) {
        if (g.amount < most[r]!) r.track.tight = g.amount;
      }
    }
    return got;
  }

  /// Lives through the months to come. On the 1st savings earn, on its due day a loan grows and its EMI is paid, and on the owner's
  /// day the monthly amounts and the free money go to the goals, as far as something is left. Without [share] every goal is on its own.
  /// Nothing after the month [to] is looked at.
  Forecast forecast({bool share = true, int? to}) {
    final now = monthOf(today), end = min(now + mostMonths, (to ?? now + mostMonths) + 1);
    final runs = [for (final s in all) _Run(s)], ours = _ours;
    for (var m = now; m < end && runs.any((r) => r.open); m++) {
      final day = dayIn(m, askDay);
      var over = 0;
      // Whoever is highest now gets what those give that were reached before.
      final heir = runs.where((r) => r.open).first;
      for (final r in runs) {
        if (r.day case final on? when monthOf(on) < m || m == now) r.track.next ??= heir.goal.id;
        r.track.given.add(0);
        r.gone = m == now ? r.s.gone : 0;
        if (r.pot > 0 && r.open && m > now) r.growPot();
        if (!r.open || r.goal is! Saving || r.goal.rate == 0) continue;
        r.grow(m, dayIn(m, 1));
        if (!r.open) over += r.frees(m);
      }
      void payments({required bool before}) {
        for (final r in runs) {
          if (!r.open) continue;
          final auto = r.auto(m), due = dayIn(m, auto?.day ?? (r.goal is Loan ? (r.goal as Loan).dueDay : 1));
          if ((due <= day) != before) continue;
          if (r.goal is Loan) r.grow(m, due);
          if (auto == null || !r.open) continue;
          final paid = r.give(auto.amount, due);
          r.gone += paid;
          if (!r.open && before) over += r.frees(m) - paid;
        }
      }

      payments(before: true);
      for (final r in runs) {
        r.payIn(m, day);
        if (!r.open && r.track.lumps.lastOrNull?.month == m) over += r.frees(m) - r.gone;
      }
      _give(runs, day, over: over, left: _left(runs, m, ours), share: share);
      for (final r in runs) {
        r.payIn(m, day, closing: true);
      }
      payments(before: false);
      for (final r in runs) {
        r.payIn(m, dayIn(m, 31), closing: true);
      }
    }
    for (final r in runs) {
      r.track.reached = r.day == null ? null : monthOf(r.day!);
    }
    return Forecast(now, {for (final r in runs) r.goal.id: r.track});
  }

  /// The month from which on what was saved for [loan] can be paid in. Null when that is still to come, or nothing is there.
  int? _due(Standing loan) {
    final g = loan.goal, now = monthOf(today);
    if (g is! Loan || loan.pot <= 0) return null;
    if (loan.reached != null) return now;
    final due = _Run(loan).due;
    if (due == null || due > now) return null;
    if (loan.pot >= loan.amount || g.payBy == PayBy.month) return now;
    return dayIn(due, askDay) > today ? null : due;
  }

  /// Whether a question about an earlier month has to be answered before.
  bool _waits(Standing loan, int due, List<Ask> asks) => asks.any((a) => a.goal.id == loan.goal.id && a.month < due);

  /// The RDs that are due, to be paid into their loans.
  List<PayIn> get payIns {
    final asks = _asks();
    return [
      for (final s in all)
        if (_due(s) case final due? when !_waits(s, due, asks))
          (
            goal: s.goal as Loan,
            day: s.reached != null || due == monthOf(today) && s.pot >= s.amount ? today : _on(due),
            pot: s.pot,
            amount: s.reached != null ? 0 : min(s.pot, s.amount),
          ),
    ];
  }

  /// The owner's day in [month], but not one that is still to come.
  Day _on(int month) => dayIn(month, askDay) > today ? today : dayIn(month, askDay);

  /// What waits for an answer, the oldest month first. An RD that is due is asked about before the next one begins.
  List<Ask> get asks => [
    for (final a in _asks())
      if (_due(all.firstWhere((s) => s.goal.id == a.goal.id)) case final due when due == null || a.month < due) a,
  ];

  List<Ask> _asks() {
    final runs = [for (final s in all) _Run(s)], asks = <Ask>[], ours = _ours, now = monthOf(today);
    for (var m = all.map((s) => monthOf(s.goal.from)).fold(now, min); m <= now; m++) {
      final day = dayIn(m, askDay);
      if (day > today) break;
      for (final r in runs) {
        final on = r.s.reached;
        r.gone = m == now
            ? r.s.gone
            : (on != null && monthOf(on) == m ? r.s.took : (r.goal is Loan && (on == null || monthOf(on) > m) ? r.goal.monthly : 0));
      }
      for (final MapEntry(key: run, value: got) in _give(runs, day, left: _left(runs, m, ours), agreed: true).entries) {
        if (got.amount > 0) asks.add((goal: run.goal, month: m, amount: got.amount, free: got.free));
      }
    }
    return asks;
  }

  /// Every goal that is still to be reached, the earliest first, and what goes on from it. The highest open goal passes on all
  /// that got free before, the others only their own amount. More than what is left then cannot go on.
  List<Handover> handovers(Forecast forecast) {
    int? reached(Standing s) => s.reached == null ? forecast.of(s.goal.id).reached : null;
    final runs = {for (final s in all) s: _Run(s)}, ours = _ours;
    final done = [
      for (final s in all)
        if (reached(s) != null) s,
    ]..sort((a, b) => reached(a)! == reached(b)! ? all.indexOf(a) - all.indexOf(b) : reached(a)! - reached(b)!);
    Handover from(Standing s) {
      final month = reached(s)!, first = all.firstWhere((x) => x.reached == null && (reached(x) ?? month) >= month);
      final amount = [
        for (final x in all)
          if (x == s || s == first && (x.reached != null || (reached(x) ?? month) < month)) runs[x]!.frees(month + 1),
      ].fold(0, (a, b) => a + b);
      // What the others need for themselves afterwards.
      var left = room?.left(month + 1, without: ours);
      for (final x in all) {
        if (left == null || x.reached != null || (reached(x) ?? month + 1) <= month) continue;
        left -= x.goal.asked + (runs[x]!.auto(month + 1)?.amount ?? 0);
      }
      return (
        month: month,
        goal: s.goal,
        amount: left == null ? amount : amount.clamp(0, max(0, left)),
        to: all.where((x) => x.goal.id == forecast.of(s.goal.id).next).firstOrNull?.goal,
      );
    }

    return [for (final s in done) from(s)];
  }

  /// The same with [goal] in its place, or at the end of the list when it is new.
  GoalPlan having(Standing goal) {
    final known = all.any((s) => s.goal.id == goal.goal.id);
    return GoalPlan(
      [for (final s in all) s.goal.id == goal.goal.id ? goal : s, if (!known) goal],
      today: today,
      askDay: askDay,
      promised: promised,
      room: room,
    );
  }

  /// The same with other numbers for one goal, to try something out.
  GoalPlan trying(Goal goal) => having(all.firstWhere((s) => s.goal.id == goal.id).as(goal));

  /// The smallest amount in whole rupees that has to be saved each month for [goal] to be reached [by] a month. For a loan that is
  /// besides the EMI. Null when that is not possible, because it is too close or too little is left. With [share], what gets free on
  /// the way counts.
  int? amountFor(Goal goal, int by, {bool share = true}) {
    bool enough(int rupees) {
      final reached = trying(goal.asking(rupees * 100)).forecast(share: share, to: by).of(goal.id).reached;
      return reached != null && reached <= by;
    }

    var low = 0, high = _all(goal) ~/ 100;
    if (!enough(high)) return null;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      enough(middle) ? high = middle : low = middle + 1;
    }
    return low * 100;
  }

  /// More than [goal] can need in one month, in whole rupees.
  int _all(Goal goal) {
    final left = all.firstWhere((s) => s.goal.id == goal.id).as(goal).left;
    return (left + 2 * interestOf(left, goal.rate) + 99) ~/ 100 * 100;
  }

  /// The first month [goal] can be reached, when everything that is left goes to it. Null when that is never.
  int? earliest(Goal goal, {bool share = true}) => trying(goal.asking(_all(goal))).forecast(share: share).of(goal.id).reached;

  /// The goals that come later than they are wished for, with the amounts that bring them back in time. The first one comes first.
  /// One that cannot be reached in time is left as it is.
  List<Goal> mended() {
    var plan = this;
    final changed = <Goal>[];
    for (final s in all) {
      final by = s.goal.by;
      if (by == null || s.reached != null) continue;
      if (plan.forecast(to: by).of(s.goal.id).reached != null) continue;
      if (plan.amountFor(s.goal, by) case final amount?) {
        changed.add(s.goal.asking(amount));
        plan = plan.trying(changed.last);
      }
    }
    return changed;
  }
}

/// The day and the amount of the last EMI, if nothing but EMIs is paid from now on. Null when it never ends.
({Day day, int amount})? lastEmi(Standing loan, {required Day today}) {
  final goal = loan.goal as Loan, run = _Run(loan), now = monthOf(today);
  for (var m = now; run.open && m < now + mostMonths; m++) {
    final day = dayIn(m, goal.dueDay);
    run.grow(m, day);
    if (m < loan.pays) continue;
    final paid = run.give(goal.monthly, day);
    if (!run.open && !run.lost) return (day: day, amount: paid);
  }
  return null;
}

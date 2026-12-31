import 'dart:math';

import '../../core/day_time.dart';
import 'goal.dart';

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

  /// What it gets in each month, from this one on.
  final given = <int>[];

  /// The goal that gets its monthly amount once it is reached.
  String? next;
}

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

/// What happens when [goal] is reached: [amount] a month is free, and goes [to] the next one.
typedef Handover = ({int month, Goal goal, int amount, Goal? to});

/// One goal while the months go by.
class _Run {
  _Run(this.s) : amount = s.amount, inside = s.inside, day = s.reached;
  final Standing s;
  final track = Track();
  int amount, inside;
  bool lost = false;

  /// The day it was reached.
  Day? day;

  Goal get goal => s.goal;
  bool get open => day == null && !lost;
  int get need => switch (goal) {
    final Saving g => max(0, g.target - amount - inside),
    Loan() => amount,
  };

  void grow(int month, Day on) {
    if (month < s.grows) return;
    final more = interestOf(amount, goal.rate);
    amount += more;
    track.interest += more;
    if (amount > _tooMuch && goal is Loan) lost = true;
    if (need == 0) day ??= on;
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
}

/// All goals in the owner's order, and what the owner decided about them.
class GoalPlan {
  const GoalPlan(this.all, {required this.today, required this.askDay, this.promised = const {}});
  final List<Standing> all;
  final Day today;

  /// The day of the month the owner is asked, and saves.
  final int askDay;

  /// The free money that was given to goals by the answers of a month, so no month gives it twice.
  final Map<int, int> promised;

  /// Whether the question of the month of [day] is still open, or to come.
  static bool _asked(Standing s, Day day) => day > s.goal.from && !s.answered.contains(monthOf(day));

  /// What the goals get on the owner's [day] of a month: first their own amounts, then the free money in the order of the list.
  /// [over] is what this month has left over already.
  Map<_Run, ({int amount, int free})> _give(List<_Run> runs, Day day, {int over = 0, bool share = true}) {
    final month = monthOf(day), got = <_Run, ({int amount, int free})>{};
    var free = over - (promised[month] ?? 0);
    for (final r in runs) {
      if (r.day case final on? when monthOf(on) < month) {
        free += r.goal.each;
      } else if (r.s.reached case final on? when monthOf(on) == month && on <= day && !r.s.answered.contains(month)) {
        free += r.goal.each - r.s.took;
      }
    }
    final asked = [
      for (final r in runs)
        if (r.open && _asked(r.s, day)) r,
    ];
    for (final r in asked) {
      final own = r.give(r.goal.asked, day);
      free += r.goal.asked - own;
      got[r] = (amount: own, free: own - r.goal.asked);
    }
    for (final r in asked) {
      if (!share || free <= 0) break;
      if (r.need == 0) continue;
      final more = r.give(free, day);
      free -= more;
      got[r] = (amount: got[r]!.amount + more, free: got[r]!.free + more);
    }
    return got;
  }

  /// Lives through the months to come. On the 1st savings earn, on its due day a loan grows and its EMI is paid, and on the owner's
  /// day the monthly amounts and the free money go to the goals. Without [share] every goal is on its own.
  Forecast forecast({bool share = true}) {
    final now = monthOf(today), runs = [for (final s in all) _Run(s)];
    for (var m = now; m < now + mostMonths && runs.any((r) => r.open); m++) {
      final day = dayIn(m, askDay);
      var over = 0;
      // Whoever is highest now gets what those give that were reached before.
      final heir = runs.where((r) => r.open).first;
      for (final r in runs) {
        if (r.day case final on? when monthOf(on) < m || m == now) r.track.next ??= heir.goal.id;
        r.track.given.add(0);
        if (!r.open || r.goal is! Saving || r.goal.rate == 0) continue;
        r.grow(m, dayIn(m, 1));
        if (!r.open) over += r.goal.each;
      }
      void emis({required bool before}) {
        for (final r in runs) {
          final g = r.goal;
          if (g is! Loan || !r.open) continue;
          final due = dayIn(m, g.dueDay);
          if ((due <= day) != before) continue;
          r.grow(m, due);
          if (m < r.s.pays || !r.open) continue;
          final paid = r.give(g.monthly, due);
          if (!r.open && before) over += g.each - paid;
        }
      }

      emis(before: true);
      _give(runs, day, over: over, share: share);
      emis(before: false);
    }
    for (final r in runs) {
      r.track.reached = r.day == null ? null : monthOf(r.day!);
    }
    return Forecast(now, {for (final r in runs) r.goal.id: r.track});
  }

  /// What waits for an answer, the oldest month first.
  List<Ask> get asks {
    final runs = [for (final s in all) _Run(s)], asks = <Ask>[];
    for (var m = all.map((s) => monthOf(s.goal.from)).fold(monthOf(today), min); m <= monthOf(today); m++) {
      final day = dayIn(m, askDay);
      if (day > today) break;
      for (final MapEntry(key: run, value: got) in _give(runs, day).entries) {
        if (got.amount > 0) asks.add((goal: run.goal, month: m, amount: got.amount, free: got.free));
      }
    }
    return asks;
  }

  /// Every goal that is still to be reached, the earliest first, and what goes on from it. The highest open goal passes on all
  /// that got free before, the others only their own amount.
  List<Handover> handovers(Forecast forecast) {
    int? reached(Standing s) => s.reached == null ? forecast.of(s.goal.id).reached : null;
    final done = [
      for (final s in all)
        if (reached(s) != null) s,
    ]..sort((a, b) => reached(a)! == reached(b)! ? all.indexOf(a) - all.indexOf(b) : reached(a)! - reached(b)!);
    return [
      for (final s in done)
        (
          month: reached(s)!,
          goal: s.goal,
          amount: [
            for (final x in all)
              if (x == s ||
                  s == all.firstWhere((x) => x.reached == null && (reached(x) ?? reached(s)!) >= reached(s)!) &&
                      (x.reached != null || reached(x) != null && reached(x)! < reached(s)!))
                x.goal.each,
          ].fold(0, (a, b) => a + b),
          to: all.where((x) => x.goal.id == forecast.of(s.goal.id).next).firstOrNull?.goal,
        ),
    ];
  }

  /// The same with [goal] in its place, or at the end of the list when it is new.
  GoalPlan having(Standing goal) {
    final known = all.any((s) => s.goal.id == goal.goal.id);
    return GoalPlan(
      [for (final s in all) s.goal.id == goal.goal.id ? goal : s, if (!known) goal],
      today: today,
      askDay: askDay,
      promised: promised,
    );
  }

  /// The same with other numbers for one goal, to try something out.
  GoalPlan trying(Goal goal) => having(all.firstWhere((s) => s.goal.id == goal.id).as(goal));

  /// The smallest amount in whole rupees that has to be saved each month for [goal] to be reached [by] a month. Null when it is too
  /// close. With [share], what gets free on the way counts.
  int? amountFor(Saving goal, int by, {bool share = true}) {
    bool enough(int rupees) {
      final reached = trying(goal.copyWith(monthly: rupees * 100)).forecast(share: share).of(goal.id).reached;
      return reached != null && reached <= by;
    }

    var low = 0, high = (all.firstWhere((s) => s.goal.id == goal.id).as(goal).left + 99) ~/ 100;
    if (!enough(high)) return null;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      enough(middle) ? high = middle : low = middle + 1;
    }
    return low * 100;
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

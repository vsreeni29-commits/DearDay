import 'dart:math' as math;

import '../../core/day_time.dart';
import '../../money/rules/ledger.dart';
import '../../money/rules/repeats.dart';

/// Where the number for everyday spending is from.
enum Basis {
  /// The last full months.
  average,

  /// The running month, because it is higher already.
  running,

  /// The owner's own guess, as long as there is no full month.
  rough,

  /// Nothing was spent and nothing was said yet.
  none,
}

/// What life costs in a month besides everything that repeats, in paise.
class Everyday {
  const Everyday(this.each, this.basis, {this.months = const [], this.average, this.running = 0});
  final int each;
  final Basis basis;

  /// The full months that were counted, the oldest first, and their average.
  final List<int> months;
  final int? average;

  /// What was spent in the running month so far.
  final int running;
}

/// Everything that was spent, by debit and by credit card, and is neither a recurring payment nor money of a goal. It is the average of
/// the last three full months in whole rupees, or the running month as soon as that is higher. Before the first full month it is
/// [rough], the owner's own guess. A month is full when Money knows it from its first day on, by the first balance [from] or else by
/// the first entry. One without any such entry is left out, because then nothing was logged.
Everyday everydayOf(Iterable<Entry> entries, Iterable<Repeat> repeats, {required Day today, Day? from, int? rough}) {
  final begin = from ?? entries.map((e) => e.day).fold<Day?>(null, (a, b) => a == null || b < a ? b : a), now = monthOf(today);
  final first = begin == null ? now : (begin == begin.firstOfMonth ? monthOf(begin) : monthOf(begin) + 1),
      oldest = math.min(now, math.max(first, now - 3));
  final byHand = _byHand(entries, repeats, oldest, now), sums = <int, int>{};
  for (final e in entries) {
    final month = monthOf(e.day);
    if (month < oldest || e.day > today || e.repeat != null || e.goal != null || byHand.contains(e.id)) continue;
    if (e.kind != Kind.spent && e.kind != Kind.refund) continue;
    sums[month] = (sums[month] ?? 0) + (e.kind == Kind.spent ? e.amount : -e.amount);
  }
  final running = math.max(0, sums[now] ?? 0), months = sums.keys.where((m) => m < now).toList()..sort();
  final average = months.isEmpty ? null : math.max(0, (months.fold(0, (sum, m) => sum + sums[m]!) / months.length / 100).round() * 100);
  final usual = average ?? rough;
  return Everyday(
    math.max(usual ?? 0, running),
    running > (usual ?? 0) ? Basis.running : (average != null ? Basis.average : (rough != null ? Basis.rough : Basis.none)),
    months: months,
    average: average,
    running: running,
  );
}

/// What was paid by hand in the months before it became recurring, at most once a month for each repeat.
Set<String> _byHand(Iterable<Entry> entries, Iterable<Repeat> repeats, int from, int to) {
  final found = <String>{};
  for (final r in repeats) {
    if (r.kind != Kind.spent || r.every != 1) continue;
    for (var m = from; m <= to; m++) {
      final day = dayIn(m, r.dayOfMonth);
      if (day >= r.since || entries.any((e) => e.repeat == r.id && monthOf(e.day) == m)) continue;
      final own = entries.where((e) => e.repeat == null && e.goal == null && near(e.day, day) && isOne(e, r) && !found.contains(e.id));
      if (own.firstOrNull case final e?) found.add(e.id);
    }
  }
  return found;
}

/// What is left of the money of each month to come, before anything goes to a goal.
class Room {
  Room(Iterable<Repeat> repeats, {required this.everyday, required this.today})
    : _all = [
        for (final r in repeats)
          if (nextDue(r, const {}, today) case final next?) (repeat: r, from: _begins(r, monthOf(next.day), monthOf(today))),
      ];

  /// In paise.
  final int everyday;
  final Day today;
  final List<({Repeat repeat, int from})> _all;

  /// A payment that comes less often is spread over its months, and saved for from now on. One that comes for the first time next month
  /// was most likely paid by hand in this one.
  static int _begins(Repeat r, int next, int now) => r.every > 1 || next <= now + 1 ? now : next;

  /// Whether a repeat still goes on.
  bool has(String id) => _all.any((x) => x.repeat.id == id);

  /// Whether money comes in every month. Without that nothing can be said about what is left.
  late final known = _all.any((x) => x.repeat.kind == Kind.income && x.repeat.every == 1);

  /// A month that is over counts as one like the running month.
  Iterable<Repeat> _in(int month) {
    final m = math.max(month, monthOf(today));
    return _all.where((x) => x.from <= m && (x.repeat.until == null || monthOf(x.repeat.until!) >= m)).map((x) => x.repeat);
  }

  /// What comes in during [month]. A bonus once a year is not counted on.
  int income(int month) => _in(month).where((r) => r.kind == Kind.income && r.every == 1).fold(0, (sum, r) => sum + r.amount);

  /// What goes out by itself, only the repeats that [which] says yes to.
  int payments(int month, bool Function(Repeat r) which) =>
      _in(month).where((r) => r.kind == Kind.spent && which(r)).fold(0, (sum, r) => sum + (r.amount / r.every).round());

  /// What is left in [month] for goals, and for the repeats [without] that belong to them. Null when nothing is known to come in.
  int? left(int month, {Set<String> without = const {}}) =>
      known ? income(month) - payments(month, (r) => !without.contains(r.id)) - everyday : null;
}

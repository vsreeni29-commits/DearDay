import 'dart:math';

import '../../core/day_time.dart';
import 'day.dart';
import 'nutrients.dart';

/// The time a new entry in [part] begins with. [now] is the minute on the line of the shown day, when that is today.
int minuteFor(DayPart part, DayParts parts, List<Entry> there, {int? now}) {
  if (now != null && parts.partAt(now) == part) return now;
  final last = there.where((e) => parts.partAt(e.minute) == part).lastOrNull;
  if (last != null) return last.minute;
  final start = parts.startOf(part),
      end = part == DayPart.night ? parts.morning + minutesInDay : parts.startOf(DayPart.values[part.index + 1]);
  return start + min(60, (end - start) ~/ 2);
}

/// The average of the days on which it was measured, and how many those are. The day that is not over yet, [open], does not count.
({double amount, int days})? usualDay(List<({Day day, Total? total})> all, Day open) {
  final known = [
    for (final d in all)
      if (d.day != open) ?d.total?.amount,
  ];
  return known.isEmpty ? null : (amount: known.reduce((a, b) => a + b) / known.length, days: known.length);
}

/// The sums of a nutrient on the [count] days up to [until]. A day without entries has none.
List<({Day day, Total? total})> lastDays(Iterable<Entry> entries, Day until, int count, Nutrient nutrient) {
  final on = <int, List<Entry>>{};
  for (final e in entries) {
    (on[e.day] ??= []).add(e);
  }
  return [
    for (var day = until.add(1 - count); day <= until; day = day.add(1))
      (day: day, total: on[day.number] == null ? null : DayOfFood(on[day.number]!).total(nutrient)),
  ];
}

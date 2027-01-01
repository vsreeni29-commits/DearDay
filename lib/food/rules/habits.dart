import '../../core/day_time.dart';
import 'amount.dart';
import 'day.dart';
import 'nutrients.dart';

/// A food that was eaten before, as it was the last time.
class Used {
  const Used(this.last, this.times, this.here);
  final Entry last;

  /// How many times it was eaten, and how many of them at this time of day.
  final int times, here;

  String? get key => last.food;
  String get name => last.name;
  Amount get amount => last.amount;
  Values get values => last.values;
}

/// What is eaten often, with what is usual in [part] of the day first. [entries] are the ones of the last weeks.
List<Used> usual(Iterable<Entry> entries, DayPart part, DayParts parts) {
  final all = <String, List<Entry>>{};
  for (final e in entries) {
    (all[e.food ?? e.name] ??= []).add(e);
  }
  final used = [
    for (final list in all.values)
      Used(
        list.reduce((a, b) => b.day > a.day || b.day == a.day && b.minute >= a.minute ? b : a),
        list.length,
        list.where((e) => parts.partAt(e.minute) == part).length,
      ),
  ];
  return used..sort((a, b) {
    if (a.here != b.here) return b.here - a.here;
    if (a.times != b.times) return b.times - a.times;
    return b.last.day != a.last.day ? b.last.day - a.last.day : b.last.minute - a.last.minute;
  });
}

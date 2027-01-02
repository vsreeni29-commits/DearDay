import 'package:flutter/foundation.dart';

import '../../core/day_time.dart';

/// The owner's weight on a day, in grams.
@immutable
class Weighed {
  const Weighed(this.id, this.day, this.grams);
  final String id;
  final Day day;
  final int grams;
}

/// The waist on a day, in millimetres.
@immutable
class Waisted {
  const Waisted(this.day, this.mm);
  final Day day;
  final int mm;

  @override
  bool operator ==(Object other) => other is Waisted && other.day == day && other.mm == mm;
  @override
  int get hashCode => Object.hash(day, mm);
}

/// Reads "72.4", "72,4" or "72.4 kg" as grams, to one decimal like a scale. Null when it is no weight of a person.
int? parseWeight(String text) {
  final m = RegExp(r'^(\d{2,3}(?:[.,]\d{1,2})?)\s*(?:kg)?$').firstMatch(text.trim().toLowerCase());
  if (m == null) return null;
  final grams = (double.parse(m[1]!.replaceAll(',', '.')) * 10 + 1e-9).round() * 100;
  return grams >= 20000 && grams <= 350000 ? grams : null;
}

/// "72.4 kg"
String weightLabel(int grams) => '${(grams / 1000).toStringAsFixed(1)} kg';

/// The last one up to [day]. [all] is in the order of its days.
Weighed? latestOn(List<Weighed> all, Day day) => all.where((w) => w.day <= day).lastOrNull;

/// How the weight of [day] differs from the one before it. Only the number, without an opinion.
String? changeWords(List<Weighed> all, Day day) {
  final now = latestOn(all, day);
  final before = now == null ? null : latestOn(all, now.day.add(-1));
  if (before == null) return null;
  final change = now!.grams - before.grams;
  return change == 0
      ? 'The same as on ${before.day.shortLabel}'
      : '${weightLabel(change.abs())} ${change < 0 ? 'less' : 'more'} than on ${before.day.shortLabel}';
}

/// The lowest and the highest line of the curve, on whole kilograms with room around the numbers.
(int, int) weightScale(Iterable<int> grams) {
  final low = grams.reduce((a, b) => a < b ? a : b), high = grams.reduce((a, b) => a > b ? a : b);
  final from = low ~/ 1000 * 1000, to = (high + 999) ~/ 1000 * 1000;
  return (from == low && to - from < 2000 ? from - 1000 : from, to == high && to - from < 2000 || to == from ? to + 1000 : to);
}

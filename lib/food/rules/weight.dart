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

/// A weight or a waist, for the curve.
typedef Measured = ({Day day, int amount});

/// The last one up to [day]. [all] is in the order of its days.
Measured? lastOn(List<Measured> all, Day day) => all.where((w) => w.day <= day).lastOrNull;

/// How the one of [day] differs from the one before it, written with [show]. Only the number, without an opinion.
String? changeWords(List<Measured> all, Day day, String Function(int amount) show) {
  final now = lastOn(all, day), before = now == null ? null : lastOn(all, now.day.add(-1));
  if (before == null) return null;
  final change = now!.amount - before.amount;
  return change == 0
      ? 'The same as on ${before.day.shortLabel}'
      : '${show(change.abs())} ${change < 0 ? 'less' : 'more'} than on ${before.day.shortLabel}';
}

/// The lowest and the highest line of a curve, on whole kilograms or centimetres of [one] each, with room around the numbers.
(int, int) curveScale(Iterable<int> all, int one) {
  final low = all.reduce((a, b) => a < b ? a : b), high = all.reduce((a, b) => a > b ? a : b);
  final from = low ~/ one * one, to = (high + one - 1) ~/ one * one;
  return (from == low && to - from < 2 * one ? from - one : from, to == high && to - from < 2 * one || to == from ? to + one : to);
}

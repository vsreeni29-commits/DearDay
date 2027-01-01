import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/day_time.dart';
import 'day.dart';
import 'nutrients.dart';
import 'when.dart';

/// The calories of a day, or of some days as the average of those on which something was entered.
@immutable
class Stretch {
  const Stretch(this.from, this.until, this.amount, {required this.days, required this.complete});
  final Day from, until;

  /// Null when nothing is known about it.
  final double? amount;

  /// How many days have entries, and whether the calories of all that was eaten on them are known.
  final int days;
  final bool complete;

  String get words {
    final one = from == until, when = one ? from.shortLabel : '${from.shortLabel} to ${until.shortLabel}';
    if (days == 0) return '$when: nothing entered';
    if (amount == null) return '$when: not measured';
    return '$when: ${Nutrient.energy.show(amount!)}${one ? '' : ' a day'}${complete ? '' : ', not complete'}';
  }
}

/// The days from [from] to [until], [each] of them together and counted back from the last one. The day that is not over yet,
/// [open], would pull an average down, so it counts only when it is alone.
List<Stretch> caloriesOf(Iterable<Entry> entries, Day from, Day until, {int each = 1, Day? open}) {
  final all = lastDays(entries, until, until.number - from.number + 1, Nutrient.energy);
  Stretch of(List<({Day day, Total? total})> part) {
    final eaten = part.where((d) => d.total != null), over = eaten.where((d) => d.day != open);
    final days = over.isEmpty ? eaten : over, known = [for (final d in days) ?d.total!.amount];
    return Stretch(
      part.first.day,
      part.last.day,
      known.isEmpty ? null : known.reduce((a, b) => a + b) / known.length,
      days: days.length,
      complete: days.every((d) => d.total!.complete),
    );
  }

  return [for (var end = all.length; end > 0; end -= each) of(all.sublist(max(0, end - each), end))].reversed.toList();
}

/// How far the lines of a picture are from each other when its highest column is [most].
double stepFor(double most) {
  for (var ten = 100.0; ; ten *= 10) {
    for (final step in [ten, ten * 2, ten * 5]) {
      if (most <= step * 4) return step;
    }
  }
}

/// What a screen reader says instead of the picture. At least one amount is known.
String pictureInWords(List<Stretch> all) {
  final known = [for (final s in all) ?s.amount], show = Nutrient.energy.show;
  return known.length == 1
      ? 'Calories a day in one column, ${show(known.single)}'
      : 'Calories a day in ${known.length} columns, from ${show(known.reduce(min))} to ${show(known.reduce(max))}';
}

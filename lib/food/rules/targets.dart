import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../core/day_time.dart';
import 'nutrients.dart';

enum TargetKind {
  atLeast('At least'),
  atMost('At most');

  const TargetKind(this.label);
  final String label;
}

/// What the owner wants of a nutrient, from a day on. Without an amount nothing of the owner's own counts from then on.
@immutable
class Target {
  const Target(this.nutrient, this.from, this.kind, this.amount, {this.why});
  final Nutrient nutrient;
  final Day from;
  final TargetKind kind;
  final double? amount;

  /// Where a number comes from that the app worked out. One that the owner typed in has none.
  final String? why;

  bool over(double? eaten) => kind == TargetKind.atMost && eaten != null && eaten > amount!;
  bool reached(double? eaten) => kind == TargetKind.atLeast && eaten != null && eaten >= amount!;

  /// How much of it is there, from 0 to 1.
  double part(double? eaten) => amount! <= 0 ? ((eaten ?? 0) > 0 ? 1 : 0) : ((eaten ?? 0) / amount!).clamp(0, 1).toDouble();

  /// "30 g to go", "500 kcal left", "150 kcal over"
  String words(double? eaten) {
    if (eaten == null) return 'Not measured';
    final left = amount! - eaten;
    if (kind == TargetKind.atLeast) return left <= 0 ? 'Reached' : '${nutrient.show(left)} to go';
    return left < 0 ? '${nutrient.show(-left)} over' : '${nutrient.show(left)} left';
  }

  /// It is 100 only when it is all there, and more as soon as a limit is passed.
  int percent(double eaten) {
    final percent = amount! <= 0 ? 100 : (eaten / amount! * 100 + 1e-9).floor();
    return over(eaten) ? math.max(percent, 101) : percent;
  }

  String _now(double eaten) => reached(eaten) ? 'reached' : words(eaten);

  /// "58% of 55 mcg, 23 mcg to go", and "Target 55 mcg" where nothing was measured.
  String fulfilled(double? eaten) {
    final all = nutrient.show(amount!);
    return eaten == null ? '${kind == TargetKind.atLeast ? 'Target' : 'Limit'} $all' : '${percent(eaten)}% of $all, ${_now(eaten)}';
  }

  /// "58%, 23 mcg to go"
  String short(double? eaten) => eaten == null ? 'Not measured' : '${percent(eaten)}%, ${_now(eaten)}';

  @override
  bool operator ==(Object other) =>
      other is Target &&
      other.nutrient == nutrient &&
      other.from == from &&
      other.kind == kind &&
      other.amount == amount &&
      other.why == why;
  @override
  int get hashCode => Object.hash(nutrient, from, kind, amount, why);
}

/// Every target there ever was.
class Targets {
  Targets(Iterable<Target> all) : all = [...all]..sort((a, b) => a.from.compareTo(b.from));
  final List<Target> all;

  /// The ones that count on [day].
  Map<Nutrient, Target> on(Day day) {
    final there = <Nutrient, Target>{};
    for (final t in all) {
      if (t.from > day) break;
      t.amount == null ? there.remove(t.nutrient) : there[t.nutrient] = t;
    }
    return there;
  }
}

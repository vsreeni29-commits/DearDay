import 'package:flutter/foundation.dart';

import '../../core/day_time.dart';

/// A stretch of a day, in minutes from midnight of the day.
@immutable
class Span {
  const Span(this.from, this.to);

  /// Just after the morning starts this begins before it, and still belongs to the same day.
  const Span.last(int minutes, {required int now}) : from = now - minutes, to = now;

  factory Span.part(DayPart part, DayParts parts) =>
      Span(parts.startOf(part), part == DayPart.night ? parts.morning + minutesInDay : parts.startOf(DayPart.values[part.index + 1]));

  /// From one clock time to another. [now] is only given for today.
  factory Span.between(int fromClock, int toClock, {required DayParts parts, int? now}) {
    var from = parts.startOn(fromClock), to = parts.startOn(toClock);
    // 3 am belongs to the night before. But who looks back at 3 am later that day means this morning.
    if (now != null && from > now && fromClock < parts.morning) (from, to) = (fromClock, toClock);
    if (to <= from) to += minutesInDay;
    return Span(from, to);
  }

  final int from, to;

  String get label => clockRange(from, to);

  DayPart partIn(DayParts parts) => from < parts.morning ? DayPart.morning : parts.partAt(from);

  @override
  bool operator ==(Object other) => other is Span && other.from == from && other.to == to;
  @override
  int get hashCode => Object.hash(from, to);
  @override
  String toString() => '$from to $to';
}

/// The parts of the day that one can already look back on. All of them on an earlier day, when [now] is null.
List<DayPart> partsBegun(DayParts parts, int? now) => [
  for (final p in DayPart.values)
    if (now == null || parts.startOf(p) < now) p,
];

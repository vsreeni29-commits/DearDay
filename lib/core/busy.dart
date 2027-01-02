import 'package:flutter/foundation.dart';

/// Something already in the day, as one module shows it to another.
@immutable
class Busy {
  const Busy({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colour,
    required this.from,
    required this.to,
    this.movable = true,
  });

  /// Tells it apart from everything else on the day.
  final String id;
  final String name, emoji;
  final int colour;

  /// Minutes from midnight of the day that was asked for. Can be below 0 or past midnight.
  final int from, to;

  /// Whether it may be offered another time on this day.
  final bool movable;

  Busy startingAt(int start) =>
      Busy(id: id, name: name, emoji: emoji, colour: colour, from: start, to: start + to - from, movable: movable);

  @override
  bool operator ==(Object other) =>
      other is Busy &&
      other.id == id &&
      other.name == name &&
      other.emoji == emoji &&
      other.colour == colour &&
      other.from == from &&
      other.to == to &&
      other.movable == movable;
  @override
  int get hashCode => Object.hash(id, name, emoji, colour, from, to, movable);
}

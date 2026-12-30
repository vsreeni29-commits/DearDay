import 'package:flutter/foundation.dart';

/// Something already in the day, as one module shows it to another.
@immutable
class Busy {
  const Busy({required this.name, required this.emoji, required this.colour, required this.from, required this.to});
  final String name, emoji;
  final int colour;

  /// Minutes from midnight of the day that was asked for. Can be below 0 or past midnight.
  final int from, to;

  @override
  bool operator ==(Object other) =>
      other is Busy && other.name == name && other.emoji == emoji && other.colour == colour && other.from == from && other.to == to;
  @override
  int get hashCode => Object.hash(name, emoji, colour, from, to);
}

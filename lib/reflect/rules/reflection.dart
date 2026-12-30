import 'package:flutter/foundation.dart';

import '../../core/day_time.dart';
import 'ink.dart';
import 'span.dart';

/// What was written about a stretch of a day.
@immutable
class Reflection {
  const Reflection({
    required this.id,
    required this.day,
    required this.span,
    this.text = '',
    this.mood,
    this.reactions = const [],
    this.paper = 0,
    this.strokes = const [],
  });
  final String id;
  final Day day;
  final Span span;
  final String text;

  /// One emoji for how it felt.
  final String? mood;
  final List<String> reactions;

  /// How wide the paper is, in its own units. It only counts when there is ink.
  final double paper;

  /// The lowest first.
  final List<Stroke> strokes;

  bool get isEmpty => text.trim().isEmpty && mood == null && reactions.isEmpty && strokes.isEmpty;

  static const _same = Object();

  Reflection copyWith({Span? span, String? text, Object? mood = _same, List<String>? reactions, double? paper, List<Stroke>? strokes}) =>
      Reflection(
        id: id,
        day: day,
        span: span ?? this.span,
        text: text ?? this.text,
        mood: identical(mood, _same) ? this.mood : mood as String?,
        reactions: reactions ?? this.reactions,
        paper: paper ?? this.paper,
        strokes: strokes ?? this.strokes,
      );
}

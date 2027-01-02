import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/press.dart';
import '../../theme/sky.dart';
import '../rules/ink.dart';
import '../rules/reflection.dart';
import 'ink.dart';
import 'parchment.dart';
import 'sheets.dart';
import 'writing_page.dart';

/// A small piece of parchment with the beginning of a reflection.
class ReflectionCard extends StatelessWidget {
  const ReflectionCard({super.key, required this.reflection, this.lines = 4});
  final Reflection reflection;

  /// How many lines of its words are shown.
  final int lines;

  @override
  Widget build(BuildContext context) {
    final r = reflection, words = r.text.trim().replaceAll(RegExp(r'\n\s*'), '\n');
    return MergeSemantics(
      child: Parchment(
        scale: .42,
        child: Material(
          type: MaterialType.transparency,
          child: Press(
            key: ValueKey('reflection-${r.id}'),
            borderRadius: BorderRadius.circular(18),
            onTap: () => openReflection(context, r),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 19, 20, 21),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (r.mood case final mood?) ...[
                        Text(mood, style: emojiStyle(28), textScaler: TextScaler.noScaling, semanticsLabel: moods[mood]),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(r.span.label, style: anek(16, weight: 700, color: paperInk)),
                      ),
                    ],
                  ),
                  if (words.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      words,
                      maxLines: lines,
                      overflow: TextOverflow.ellipsis,
                      style: anek(17, weight: 480, color: paperInk, height: 1.32),
                    ),
                  ],
                  if (r.strokes.isNotEmpty) ...[const SizedBox(height: 8), _Drawing(r.strokes)],
                  if (r.reactions.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [for (final e in r.reactions) Text(e, style: emojiStyle(20), textScaler: TextScaler.noScaling)],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// All the ink of a page, made small.
class _Drawing extends StatelessWidget {
  const _Drawing(this.strokes);
  final List<Stroke> strokes;

  @override
  Widget build(BuildContext context) {
    final e = edgesOf(strokes)!, width = math.max(8.0, e.right - e.left), height = math.max(8.0, e.bottom - e.top);
    return Semantics(
      label: 'Drawing',
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width * math.min(.8, 130 / height)),
          child: AspectRatio(
            aspectRatio: width / height,
            child: FittedBox(
              child: SizedBox(
                width: width,
                height: height,
                child: RepaintBoundary(child: CustomPaint(painter: _Moved(strokes, Offset(-e.left, -e.top)))),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Moved extends InkPainter {
  const _Moved(super.strokes, this.by);
  final Offset by;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(by.dx, by.dy);
    super.paint(canvas, size);
  }
}

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/press.dart';
import '../../theme/sky.dart';
import '../rules/words.dart';
import '../state.dart';
import 'goal_page.dart';

/// The goals as stops of a road over the front hill, in the order they are reached. It begins today.
class GoalRoad extends ConsumerWidget {
  const GoalRoad({super.key, required this.sky});
  final Sky sky;

  /// The size of a stop, and how far the road goes up and down.
  static const _stop = 48.0, _wave = 7.0, _top = 2.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(goalPlanProvider), now = ref.watch(forecastProvider);
    if (plan == null || now == null) return const SizedBox(height: 86);
    final open = [
      for (final s in plan.all)
        if (s.reached == null) s.goal,
    ];
    int at(String id) => now.of(id).reached ?? 1 << 40;
    final stops = [...open]..sort((a, b) => at(a.id) == at(b.id) ? open.indexOf(a) - open.indexOf(b) : at(a.id).compareTo(at(b.id)));
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Builder(
        builder: (context) {
          final label = anek(16, weight: 650, color: Colors.white), wide = MediaQuery.textScalerOf(context).scale(84);
          Widget stop(int i, Widget sign, String words) => SizedBox(
            width: wide,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: _top + _wave + _up(i)),
                SizedBox.square(dimension: _stop, child: sign),
                SizedBox(height: _wave - _up(i) + 2),
                Text(words, textAlign: TextAlign.center, maxLines: 1, style: label),
              ],
            ),
          );
          final row = <Widget>[
            stop(
              0,
              DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: sky.gold),
                child: Icon(Icons.wb_sunny_rounded, color: sky.goldInk, size: 26),
              ),
              'Today',
            ),
            for (final (i, g) in stops.indexed)
              Semantics(
                button: true,
                label: '${g.name}, ${now.of(g.id).reached == null ? 'no date yet' : monthLabel(now.of(g.id).reached!)}',
                excludeSemantics: true,
                onTap: () => openGoal(context, g.id),
                child: Press(
                  key: ValueKey('road-${g.id}'),
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => openGoal(context, g.id),
                  child: stop(
                    i + 1,
                    Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: cardColours[g.colour % cardColours.length]),
                      child: Text(g.emoji, style: emojiStyle(25), textScaler: TextScaler.noScaling),
                    ),
                    now.of(g.id).reached == null ? 'No date' : _short(now.of(g.id).reached!),
                  ),
                ),
              ),
          ];
          return LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              key: const ValueKey('road'),
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: box.maxWidth),
                child: CustomPaint(
                  painter: _Dots(count: row.length, half: wide / 2),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: row),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static double _up(int i) => i.isEven ? _wave : -_wave;

  /// "Nov 2029".
  static String _short(int month) {
    final [name, year] = monthLabel(month).split(' ');
    return '${name.substring(0, 3)} $year';
  }
}

/// The road itself, from stop to stop.
class _Dots extends CustomPainter {
  const _Dots({required this.count, required this.half});
  final int count;

  /// Half as wide as a stop with its words.
  final double half;

  @override
  void paint(Canvas canvas, Size size) {
    if (count < 2) return;
    const middle = GoalRoad._top + GoalRoad._wave + GoalRoad._stop / 2, clear = GoalRoad._stop / 2 + 7;
    final step = (size.width - 2 * half) / (count - 1), dot = Paint()..color = Colors.white.withValues(alpha: .75);
    for (var i = 0; i + 1 < count; i++) {
      for (var x = clear; x <= step - clear; x += 10) {
        // A cosine leaves every stop level, so the road has no corners.
        final y = GoalRoad._up(i) * math.cos(x / step * math.pi);
        canvas.drawCircle(Offset(half + i * step + x, middle + y), 2.4, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.count != count || old.half != half;
}

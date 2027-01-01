import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/state.dart';
import '../../theme/sky.dart';
import '../rules/day.dart';
import '../rules/nutrients.dart';
import '../rules/targets.dart';
import '../rules/weight.dart';
import '../state.dart';
import 'nutrient_sheet.dart';
import 'fields.dart';
import 'targets_form.dart';

/// The four bowls, clockwise from the top left, and the colour of what is in them: rajma, turmeric, coconut and palak.
const bowls = {
  Nutrient.protein: Color(0xFFBF3A2B),
  Nutrient.fat: Color(0xFFF2A516),
  Nutrient.fibre: Color(0xFF3C8D4F),
  Nutrient.carbs: Color(0xFF7A5BB0),
};
const _calories = Color(0xFFF07F13), _over = Color(0xFFC21F3A), _steel = Color(0xFFF4F7FB);

/// How full the bowl of [nutrient] is, from 0 to 1. Without a target the fullest of the four is full.
double bowlPart(DayOfFood food, Map<Nutrient, Target> targets, Nutrient nutrient) {
  final eaten = food.total(nutrient).amount ?? 0;
  if (targets[nutrient] case final t?) return t.part(eaten);
  final most = [for (final n in bowls.keys) food.total(n).amount ?? 0].reduce(math.max);
  return most == 0 ? 0 : eaten / most;
}

/// "960 kcal left of 2,200 kcal"
String targetWords(Target? target, double? eaten) => target == null
    ? 'No target'
    : eaten == null
    ? 'Not measured'
    : '${target.words(eaten)}, ${target.kind == TargetKind.atLeast ? 'target' : 'limit'} ${target.nutrient.show(target.amount!)}';

/// The day on a steel plate: calories in the middle, protein, carbohydrate, fat and fibre in the four bowls around them.
class Thali extends ConsumerWidget {
  const Thali({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), food = ref.watch(shownFood), targets = ref.watch(shownTargets);
    if (food == null) return const SizedBox(height: 300);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: LayoutBuilder(
        builder: (context, box) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final beside = box.maxWidth >= 250 + 2 * 128 * scale;
          final size = (beside ? box.maxWidth - 2 * 128 * scale - 16 : box.maxWidth).clamp(180.0, beside ? 330.0 : 270.0);
          final plate = Center(
            child: _Plate(food: food, targets: targets, size: size),
          );
          Widget label(Nutrient n, {bool right = false}) => _BowlLabel(nutrient: n, food: food, target: targets[n], right: right);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (beside)
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          label(Nutrient.protein, right: true),
                          SizedBox(height: size * .1),
                          label(Nutrient.carbs, right: true),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox.square(dimension: size, child: plate),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          label(Nutrient.fat),
                          SizedBox(height: size * .1),
                          label(Nutrient.fibre),
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                plate,
                const SizedBox(height: 10),
                if (scale > 1.5)
                  for (final n in bowls.keys) label(n)
                else
                  for (final (a, b) in const [(Nutrient.protein, Nutrient.fat), (Nutrient.carbs, Nutrient.fibre)])
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: label(a)),
                        Expanded(child: label(b)),
                      ],
                    ),
              ],
              const SizedBox(height: 6),
              _CalorieLine(food: food, target: targets[Nutrient.energy]),
              if (targets.isEmpty)
                Align(
                  child: TextButton.icon(
                    key: const ValueKey('first-targets'),
                    onPressed: () => openTargets(context, ref),
                    icon: const Icon(Icons.flag_rounded),
                    label: Text('Type in your targets', style: anek(18, weight: 700, color: s.ink)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CalorieLine extends ConsumerWidget {
  const _CalorieLine({required this.food, required this.target});
  final DayOfFood food;
  final Target? target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), total = food.total(Nutrient.energy);
    final missing = total.missing.length;
    return Semantics(
      button: true,
      child: InkWell(
        key: const ValueKey('calories'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => openNutrient(context, ref, Nutrient.energy),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  food.entries.isEmpty && target == null
                      ? 'Nothing eaten yet'
                      : '${Nutrient.energy.show(total.amount ?? 0)} eaten${target == null ? '' : '. ${targetWords(target, total.amount)}'}',
                  textAlign: TextAlign.center,
                  style: anek(19, weight: 700, color: s.ink, height: 1.25),
                ),
                if (missing > 0)
                  Text(
                    missing == 1 ? '1 food has no calories given' : '$missing foods have no calories given',
                    textAlign: TextAlign.center,
                    style: anek(16, color: s.soft),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BowlLabel extends ConsumerWidget {
  const _BowlLabel({required this.nutrient, required this.food, required this.target, this.right = false});
  final Nutrient nutrient;
  final DayOfFood food;
  final Target? target;

  /// Whether the plate stands to its right.
  final bool right;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), total = food.total(nutrient), side = right ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final align = right ? TextAlign.right : TextAlign.left;
    final over = target?.over(total.amount) ?? false;
    return Semantics(
      button: true,
      child: InkWell(
        key: ValueKey('bowl-${nutrient.name}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => openNutrient(context, ref, nutrient),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: side,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: bowls[nutrient],
                        shape: BoxShape.circle,
                        border: Border.all(color: s.ink, width: 1),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(nutrient == Nutrient.carbs ? 'Carbs' : nutrient.label, style: anek(17, weight: 600, color: s.ink)),
                      ),
                    ),
                  ],
                ),
                Text(
                  total.amount == null ? '–' : nutrient.show(total.amount!),
                  textAlign: align,
                  style: anek(25, weight: 750, color: s.ink, height: 1.15),
                ),
                if (target case final t?)
                  Text(
                    total.amount == null ? 'Not measured' : t.words(total.amount),
                    textAlign: align,
                    style: anek(16, weight: over ? 700 : 450, color: over ? Theme.of(context).colorScheme.error : s.soft),
                  )
                else if (total.missing.isNotEmpty)
                  Text(
                    '${total.missing.length} not measured',
                    textAlign: align,
                    style: anek(16, color: s.soft),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate({required this.food, required this.targets, required this.size});
  final DayOfFood food;
  final Map<Nutrient, Target> targets;
  final double size;

  @override
  Widget build(BuildContext context) {
    final eaten = food.total(Nutrient.energy).amount ?? 0, target = targets[Nutrient.energy];
    return ExcludeSemantics(
      child: TweenAnimationBuilder(
        // The bowls fill when something is added, and rest then.
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        tween: _LevelsTween(end: [target == null ? 0 : target.part(eaten), for (final n in bowls.keys) bowlPart(food, targets, n)]),
        builder: (context, levels, child) => CustomPaint(
          size: Size.square(size),
          painter: _PlatePainter(levels, over: target?.over(eaten) ?? false, ring: target != null),
          child: child,
        ),
        child: SizedBox.square(
          dimension: size,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: size * .035),
              SizedBox(
                width: size * .5,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    Nutrient.energy.number(eaten),
                    textScaler: TextScaler.noScaling,
                    style: anek(size * .115, weight: 800, color: cardInk, height: 1),
                  ),
                ),
              ),
              Text(
                'kcal',
                textScaler: TextScaler.noScaling,
                style: anek(size * .055, weight: 600, color: cardInk, height: 1.1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelsTween extends Tween<List<double>> {
  _LevelsTween({required List<double> end}) : super(begin: List.filled(end.length, 0), end: end);
  @override
  List<double> lerp(double t) => [for (var i = 0; i < end!.length; i++) begin![i] + (end![i] - begin![i]) * t];
}

/// Calories run around the rim. What is in a bowl covers as much of it as is there of the target.
class _PlatePainter extends CustomPainter {
  _PlatePainter(this.levels, {required this.over, required this.ring});
  final List<double> levels;
  final bool over, ring;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide, c = size.center(Offset.zero), paint = Paint();
    void disc(Offset at, double r, Color colour) => canvas.drawCircle(at, r, paint..color = colour);
    disc(c, d * .5, const Color(0xFF8D9AAB));
    disc(c, d * .496, const Color(0xFFCFD7E1));
    disc(c, d * .445, const Color(0xFFAAB6C4));
    disc(c, d * .441, _steel);
    disc(c, d * .438, const Color(0xFFE7ECF2));
    disc(c, d * .425, _steel);
    if (ring && levels[0] > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: d * .47),
        -math.pi / 2,
        math.pi * 2 * levels[0].clamp(.004, 1),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = d * .036
          ..color = over ? _over : _calories,
      );
    }
    for (final (i, n) in bowls.keys.indexed) {
      final at = c + Offset.fromDirection(math.pi * (1.25 + .5 * i), d * .288), r = d * .138, full = r - d * .018;
      disc(at + Offset(d * .006, d * .01), r, const Color(0x26000000));
      disc(at, r, const Color(0xFF9AA7B6));
      disc(at, r - d * .005, const Color(0xFFD9E0E8));
      disc(at, full, const Color(0xFFC3CDD8));
      final level = full * math.sqrt(levels[i + 1].clamp(0, 1));
      if (level <= 0) continue;
      // Its darker edge sets it apart from the steel.
      disc(at, level, Color.lerp(bowls[n], Colors.black, .5)!);
      disc(at, level - d * .006, bowls[n]!);
      // Light on the food, so it does not look like a hole.
      canvas.drawArc(
        Rect.fromCircle(center: at, radius: level * .78),
        math.pi * 1.05,
        math.pi * .5,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = level * .09
          ..color = const Color(0x59FFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(_PlatePainter old) => old.levels != levels || old.over != over || old.ring != ring;
}

/// The heading above the plate.
class ThaliTitle extends ConsumerWidget {
  const ThaliTitle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), count = ref.watch(shownFood)?.entries.length ?? 0;
    final weight = latestOn(ref.watch(weightsProvider).value ?? const [], ref.watch(shownDay));
    final foods = count == 1 ? '1 food' : '$count foods';
    return TitleAndButton(
      title: "The day's thali",
      below: [count == 0 ? 'It fills with what you eat' : foods, if (weight != null) 'weight ${weightLabel(weight.grams)}'].join(', '),
      button: PillButton(
        key: const ValueKey('targets'),
        label: 'Targets',
        icon: Icons.flag_rounded,
        onTap: () => openTargets(context, ref),
        fill: s.action,
        ink: s.actionInk,
      ),
    );
  }
}

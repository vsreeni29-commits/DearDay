import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../core/day_time.dart' show monthNames, monthOf;
import '../../money/rules/ledger.dart' show Way;
import '../../money/rules/money.dart';
import '../../money/ui/money_form.dart' show MoneyForm;
import '../../theme/sky.dart';
import '../rules/forecast.dart';
import '../rules/goal.dart';
import '../rules/link.dart';
import '../rules/room.dart';
import '../rules/words.dart';
import '../state.dart';
import 'fields.dart' show AmountPanel;

/// The colours of the goals on a dark ground, in the order of [cardColours]. Any two of them can be told apart, also by eyes that
/// do not see red and green.
const bandColours = [
  Color(0xFFFFAA80), Color(0xFF48FFBD), Color(0xFF5DD8FF), //
  Color(0xFFE7DE2F), Color(0xFFAA9FFF), Color(0xFFFF7FC2),
];

/// The months the picture shows: from the next one on, or this one when everything ends in it.
({int from, int to}) monthsShown(Forecast f) {
  final last = f.last, open = f.tracks.values.any((t) => t.reached == null);
  final from = last == f.now ? f.now : f.now + 1;
  return (from: from, to: math.max(from + 5, last == null ? from + 23 : (open ? last + 6 : last)));
}

/// How much each goal gets in every month to come. What gets free can be seen moving on to the next goal.
class MoneyPicture extends ConsumerStatefulWidget {
  const MoneyPicture({super.key});
  @override
  ConsumerState<MoneyPicture> createState() => _MoneyPictureState();
}

class _MoneyPictureState extends ConsumerState<MoneyPicture> {
  /// The month that was pressed.
  int? _month;

  static const _height = 190.0;

  @override
  Widget build(BuildContext context) {
    final sky = SkyScope.of(context), plan = ref.watch(goalPlanProvider), now = ref.watch(forecastProvider);
    if (plan == null || now == null) return const SizedBox.shrink();
    final goals = [
      for (final s in plan.all)
        if (s.reached == null) s.goal,
    ];
    if (goals.isEmpty) return const SizedBox.shrink();
    final (:from, :to) = monthsShown(now);
    final count = to - from + 1, on = (_month ?? from).clamp(from, to);
    int given(Goal g, int month) {
      final all = now.of(g.id).given, i = month - now.now;
      return i < all.length ? all[i] : 0;
    }

    final sums = [for (var m = from; m <= to; m++) goals.fold(0, (sum, g) => sum + given(g, m))];
    final most = sums.fold(0, math.max), total = sums[on - from];
    void show(int month) => setState(() => _month = month.clamp(from, to));
    // Every one, two, five or ten years, so that the years have room.
    final years = [for (var y = (from + 11) ~/ 12; y * 12 <= to; y++) y];
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(color: sky.deep, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('Where the money goes', style: anek(24, weight: 700, width: 108, color: Colors.white, height: 1.1)),
          ),
          const SizedBox(height: 4),
          Text(
            most == 0 ? 'Nothing goes to them yet.' : 'Each month until ${monthLabel(to)}. Press a month to see it.',
            style: anek(17, color: Colors.white, height: 1.25),
          ),
          const SizedBox(height: 14),
          Semantics(
            slider: true,
            label: 'Month',
            value: '${monthLabel(on)}, ${rupees(total)}',
            increasedValue: monthLabel(math.min(to, on + 1)),
            decreasedValue: monthLabel(math.max(from, on - 1)),
            onIncrease: () => show(on + 1),
            onDecrease: () => show(on - 1),
            excludeSemantics: true,
            child: LayoutBuilder(
              builder: (context, box) {
                final each = box.maxWidth / count;
                void at(Offset p) => show(from + (p.dx / each).floor());
                return GestureDetector(
                  key: const ValueKey('picture'),
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => at(d.localPosition),
                  onHorizontalDragStart: (d) => at(d.localPosition),
                  onHorizontalDragUpdate: (d) => at(d.localPosition),
                  child: CustomPaint(
                    size: Size(box.maxWidth, _height + 26),
                    painter: _Bands(
                      bands: [
                        for (final g in goals)
                          (
                            colour: bandColours[g.colour % bandColours.length],
                            emoji: g.emoji,
                            given: [for (var m = from; m <= to; m++) given(g, m)],
                          ),
                      ],
                      most: most,
                      on: on - from,
                      years: [for (final y in years) (at: y * 12 - from, name: '$y')],
                      gold: sky.gold,
                      ground: sky.deep,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: _month != null,
            child: Text(
              '${monthLabel(on)}: ${rupees(total)}',
              key: const ValueKey('picture-month'),
              style: anek(20, weight: 700, color: Colors.white),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 18,
            runSpacing: 6,
            children: [
              for (final g in goals)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(color: bandColours[g.colour % bandColours.length], borderRadius: BorderRadius.circular(5)),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${g.emoji} ${g.name} ${rupees(given(g, on))}',
                        key: ValueKey('given-${g.id}'),
                        style: anek(18, weight: 600, color: Colors.white, height: 1.25),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

typedef _Band = ({Color colour, String emoji, List<int> given});

class _Bands extends CustomPainter {
  _Bands({required this.bands, required this.most, required this.on, required this.years, required this.gold, required this.ground});

  /// The first one is at the bottom.
  final List<_Band> bands;
  final int most, on;
  final List<({int at, String name})> years;
  final Color gold, ground;

  static const _gap = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height - 26, count = bands.first.given.length, each = size.width / count;
    final from = List.filled(count, 0.0);
    if (most > 0) {
      for (final b in bands) {
        final tops = [for (var i = 0; i < count; i++) from[i] + b.given[i] / most * (h - 8)], fill = Paint()..color = b.colour;
        // Months in a row are one shape, so there are no fine lines between them.
        for (var i = 0; i < count;) {
          var j = i;
          while (j < count && b.given[j] > 0) {
            j++;
          }
          if (j > i) {
            double bottom(int k) => h - from[k] - (from[k] == 0 ? 0 : _gap);
            canvas.drawPath(
              Path()..addPolygon([
                // Also a very small amount can be seen.
                for (var k = i; k < j; k++)
                  for (final x in [k, k + 1]) Offset(x * each, math.min(h - tops[k], bottom(k) - 1.5)),
                for (var k = j - 1; k >= i; k--)
                  for (final x in [k + 1, k]) Offset(x * each, bottom(k)),
              ], true),
              fill,
            );
          }
          i = math.max(j, i + 1);
        }
        _emoji(canvas, b, from, tops, each, h);
        for (var i = 0; i < count; i++) {
          from[i] = tops[i];
        }
      }
    }
    canvas.drawRect(Rect.fromLTWH(0, h, size.width, 2), Paint()..color = Colors.white.withValues(alpha: .6));
    // The month that is shown.
    final x = (on + .5) * each, line = Paint()..color = gold;
    canvas.drawRect(Rect.fromCenter(center: Offset(x.clamp(1.5, size.width - 1.5), h / 2), width: 5, height: h), Paint()..color = ground);
    canvas.drawRect(Rect.fromCenter(center: Offset(x.clamp(1.5, size.width - 1.5), h / 2), width: 3, height: h), line);
    canvas.drawCircle(Offset(x.clamp(6, size.width - 6), 5), 6, line);
    var end = -20.0;
    for (final y in years) {
      final at = y.at * each, name = _text(y.name, anek(16, weight: 600, color: Colors.white));
      final left = (at - name.width / 2).clamp(0.0, size.width - name.width);
      if (left > end + 14) {
        canvas.drawRect(Rect.fromLTWH(at.clamp(0, size.width - 2), h, 2, 6), Paint()..color = Colors.white);
        name.paint(canvas, Offset(left, h + 7));
        end = left + name.width;
      }
      name.dispose();
    }
  }

  static TextPainter _text(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  /// Says which goal a band is, where it is high and long enough for that.
  void _emoji(Canvas canvas, _Band b, List<double> from, List<double> tops, double each, double h) {
    var best = (at: 0, length: 0);
    for (var i = 0; i < tops.length;) {
      var j = i;
      while (j < tops.length && tops[j] - from[j] >= 26 && from[j] == from[i] && tops[j] == tops[i]) {
        j++;
      }
      if (j - i > best.length) best = (at: i, length: j - i);
      i = math.max(j, i + 1);
    }
    if (best.length * each < 26) return;
    final sign = _text(b.emoji, anek(18));
    final middle = Offset((best.at + best.length / 2) * each, h - (from[best.at] + tops[best.at]) / 2);
    sign.paint(canvas, middle - Offset(sign.width / 2, sign.height / 2));
    sign.dispose();
  }

  @override
  bool shouldRepaint(_Bands old) => true;
}

/// The same in words: what is reached when, and what goes on to the next goal.
class HandedOn extends ConsumerWidget {
  const HandedOn({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), plan = ref.watch(goalPlanProvider), now = ref.watch(forecastProvider);
    if (plan == null || now == null) return const SizedBox.shrink();
    final all = plan.handovers(now);
    if (all.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('Step by step', style: anek(24, weight: 700, width: 108, color: sky.ink, height: 1.1)),
          ),
          for (final h in all)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(h.goal.emoji, style: anek(24, height: 1.1)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${monthLabel(h.month)}, ${h.goal.name} ${h.goal is Loan ? 'is paid back' : 'is reached'}',
                          key: ValueKey('step-${h.goal.id}'),
                          style: anek(19, weight: 650, color: sky.ink, height: 1.2),
                        ),
                        if (h.amount > 0)
                          Text(
                            h.to == null
                                ? '${rupees(h.amount)} a month is free from then on.'
                                : '${rupees(h.amount)} a month goes to ${h.to!.name}.',
                            style: anek(17, color: sky.soft, height: 1.3),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Where the money of a month goes, and how much of it can be saved.
class EveryMonth extends ConsumerWidget {
  const EveryMonth({super.key});

  /// Where the number for everyday spending is from.
  static String _from(Everyday e, int now, int? rough) => switch (e.basis) {
    Basis.average => 'The average of ${namesOf([for (final m in e.months) monthNames[m % 12]])}.',
    Basis.running =>
      'So far in ${monthNames[now % 12]}.${switch ((e.average, rough)) {
        (final average?, _) => ' The average before was ${rupees(average)}.',
        (_, final rough?) => ' Your own guess was ${rupees(rough)}.',
        _ => '',
      }}',
    Basis.rough => 'Your own guess, until Money knows a whole month.',
    Basis.none => 'Money has no whole month yet. Write what you usually spend.',
  };

  static Future<void> _guess(BuildContext context, WidgetRef ref) {
    final store = ref.read(goalStore), rough = ref.read(goalBookProvider).value?.rough;
    return openPanel<void>(
      context,
      AmountPanel(
        title: 'Everyday spending',
        note:
            'Food, petrol, shopping and everything else that does not repeat, also what you pay by credit card. '
            'Once Money knows a whole month, the app takes what you really spent.',
        label: 'In a month',
        amount: rough,
        save: (amount, _) => store.setEveryday(amount),
        remove: rough == null ? null : () => store.setEveryday(null),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), plan = ref.watch(goalPlanProvider), life = ref.watch(everydayProvider);
    final rough = ref.watch(goalBookProvider).value?.rough;
    if (plan == null || life == null) return const SizedBox.shrink();
    final m = eachMonth(plan), small = anek(16, color: s.soft, height: 1.3), red = Theme.of(context).colorScheme.error;
    String minus(int amount) => '${amount < 0 ? '−' : ''}${rupees(amount.abs())}';
    Widget line(String label, String amount, String key, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 14,
        children: [
          Text(
            label,
            style: anek(18, weight: strong ? 700 : 450, color: s.ink, height: 1.25),
          ),
          Text(
            amount,
            key: ValueKey(key),
            style: anek(strong ? 24 : 18, weight: strong ? 750 : 650, color: s.ink, height: 1.2),
          ),
        ],
      ),
    );
    Widget rule() => Container(height: 2, margin: const EdgeInsets.symmetric(vertical: 4), color: s.soft.withValues(alpha: .5));
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('Every month', style: anek(24, weight: 700, width: 108, color: s.ink, height: 1.1)),
          ),
          const SizedBox(height: 6),
          if (m.income == 0) ...[
            Text(
              'Add your salary once. Then the app knows how much is left for goals after your EMIs, recurring payments and spending.',
              key: const ValueKey('each-none'),
              style: anek(18, color: s.ink, height: 1.35),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: PillButton(
                key: const ValueKey('goals-salary'),
                label: 'Add my salary',
                icon: Icons.add_rounded,
                onTap: () => openPanel<void>(context, const MoneyForm.add(every: 1, way: Way.into)),
                fill: s.action,
                ink: s.actionInk,
              ),
            ),
          ] else ...[
            line('Comes in', rupees(m.income), 'each-in'),
            if (m.emis > 0) line('EMIs', '−${rupees(m.emis)}', 'each-emis'),
            if (m.others > 0) line('Other recurring payments', '−${rupees(m.others)}', 'each-others'),
            line('Everyday spending', m.everyday == 0 ? rupees(0) : '−${rupees(m.everyday)}', 'each-everyday'),
            Text(_from(life, monthOf(plan.today), rough), key: const ValueKey('everyday-from'), style: small),
            if (life.average == null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const ValueKey('everyday-guess'),
                  onPressed: () => _guess(context, ref),
                  icon: const Icon(Icons.edit_rounded, size: 20),
                  label: Text(rough == null ? 'Write it' : 'Change it', style: anek(17, weight: 650, color: s.ink)),
                ),
              ),
            rule(),
            line('Left for goals', minus(m.left), 'each-left', strong: true),
            if (m.goals > 0) ...[
              line('Goals', '−${rupees(m.goals)}', 'each-goals'),
              rule(),
              line(m.free < 0 ? 'Missing' : 'Still free', minus(m.free), 'each-free', strong: true),
            ],
            if (m.left < 0)
              Text(
                'More goes out than comes in, so nothing is left for goals.',
                key: const ValueKey('each-short'),
                style: anek(18, weight: 650, color: red, height: 1.3),
              )
            else if (m.free < 0)
              Text(
                'Your goals need ${rupees(-m.free)} a month more than is left. Their dates are later until that changes.',
                key: const ValueKey('each-short'),
                style: anek(18, weight: 650, color: red, height: 1.3),
              ),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/backup_nudge.dart';
import '../../app/controls.dart';
import '../../app/day_frame.dart';
import '../../app/frame.dart';
import '../../app/settings_page.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/scene.dart';
import '../../theme/sky.dart';
import '../rules/day.dart';
import '../rules/nutrients.dart';
import '../state.dart';
import 'aim_card.dart';
import 'find_food.dart';
import 'food_card.dart';
import 'nutrient_list.dart';
import 'photo_page.dart';
import 'plate.dart';
import 'thali.dart';
import 'weight_card.dart';

/// "Add food" and the camera.
class _Buttons extends ConsumerWidget {
  const _Buttons({required this.onSky});
  final bool onSky;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reading all foods takes a moment, so it begins before the first one is looked for.
    ref.listen(builtInProvider, (_, _) {});
    final s = SkyScope.of(context);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.end,
      children: [
        PillButton(
          key: const ValueKey('add-food'),
          label: 'Add food',
          icon: Icons.add_rounded,
          onTap: () => openFinder(context, plateFor(ref)),
          fill: s.gold,
          ink: s.goldInk,
        ),
        PillButton(
          key: const ValueKey('camera'),
          label: 'Camera',
          icon: Icons.photo_camera_rounded,
          onTap: () => photograph(context, ref, plateFor(ref)),
          fill: onSky ? s.deep : s.action,
          ink: onSky ? Colors.white : s.actionInk,
        ),
      ],
    );
  }
}

/// What was eaten in one part of the day, in its own sky.
class _FoodPart extends ConsumerWidget {
  const _FoodPart({required this.part, required this.width, this.scrolls = true});
  final DayPart part;
  final double width;
  final bool scrolls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = Sky.of(part), parts = ref.watch(partsProvider), food = ref.watch(shownFood);
    final here = [
      for (final e in food?.entries ?? const <Entry>[])
        if (parts.partAt(e.minute) == part) e,
    ];
    final sum = DayOfFood(here).total(Nutrient.energy);
    return PartFrame(
      key: ValueKey('part-food-${part.name}'),
      part: part,
      scrolls: scrolls,
      trailing: sum.missing.length == here.length
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: 8, right: 4),
              child: Text(Nutrient.energy.show(sum.amount ?? 0), style: anek(19, weight: 700, color: sky.onSky)),
            ),
      cards: [
        for (final e in here)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FoodCard(key: ValueKey(e.id), entry: e, narrow: width < 380 * MediaQuery.textScalerOf(context).scale(1)),
          ),
        if (food != null)
          Align(
            alignment: Alignment.centerLeft,
            child: PillButton(
              key: ValueKey('add-${part.name}'),
              label: 'Add',
              icon: Icons.add_rounded,
              onTap: () => openFinder(context, plateFor(ref, part: part)),
              fill: sky.deep,
              ink: Colors.white,
            ),
          ),
      ],
    );
  }
}

/// The four parts as they stand in a page that scrolls: two beside each other, or all below each other.
class _Parts extends StatelessWidget {
  const _Parts({required this.beside});
  final bool beside;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) => _build(beside ? box.maxWidth / 2 : box.maxWidth));

  Widget _build(double width) {
    Widget part(DayPart p) => ColoredBox(
      color: Sky.of(p).sky,
      child: Padding(
        padding: const EdgeInsets.only(top: 18),
        child: _FoodPart(part: p, width: width, scrolls: false),
      ),
    );
    if (!beside) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final p in DayPart.values) part(p)]);
    return Column(
      children: [
        for (final (a, b) in const [(DayPart.morning, DayPart.afternoon), (DayPart.evening, DayPart.night)])
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: part(a)),
                Expanded(child: part(b)),
              ],
            ),
          ),
      ],
    );
  }
}

class FoodPhone extends ConsumerWidget {
  const FoodPhone({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), day = ref.watch(shownDay);
    return CustomScrollView(
      key: ValueKey(day),
      slivers: [
        SliverToBoxAdapter(
          child: PhoneHeader(
            titles: dayTitles(ref),
            short: true,
            views: const SizedBox(height: 48),
            buttons: [RoundButton(icon: Icons.settings_rounded, label: 'Settings', sky: sky, onTap: () => openSettings(context))],
            strip: WeekStrip(sky: sky),
          ),
        ),
        const SliverToBoxAdapter(child: BackupNudge()),
        const SliverToBoxAdapter(
          child: Padding(padding: EdgeInsets.fromLTRB(16, 14, 16, 0), child: _Buttons(onSky: false)),
        ),
        const SliverToBoxAdapter(child: AimCard()),
        const SliverToBoxAdapter(child: ThaliTitle()),
        const SliverToBoxAdapter(child: Thali()),
        const SliverToBoxAdapter(child: _Parts(beside: false)),
        const SliverToBoxAdapter(child: NutrientList()),
        const SliverToBoxAdapter(child: WeightCard()),
      ],
    );
  }
}

class FoodWide extends ConsumerWidget {
  const FoodWide({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), day = ref.watch(shownDay);
    final header = WideHeader(titles: dayTitles(ref), buttons: const [_Buttons(onSky: true)]);
    Widget page(String name, List<Widget> children) => SingleChildScrollView(
      key: ValueKey('$name-${day.number}'),
      primary: false,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
    const sums = [AimCard(), ThaliTitle(), Thali()], rest = [NutrientList(), WeightCard()];
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        // Held sideways the four parts stay beside the sums. Held upright all of it is one page.
        final sideways = box.maxWidth > box.maxHeight * 1.05 && box.maxWidth >= 300 + 460 * scale;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (box.maxHeight > 760)
              Stack(
                children: [
                  Positioned.fill(
                    child: SkyScene(sky: sky, ground: 4, gap: 90, spread: 2.4, scale: .8, words: wordsEnd(context)),
                  ),
                  Padding(padding: const EdgeInsets.only(bottom: 66), child: header),
                ],
              )
            else
              ColoredBox(color: sky.sky, child: header),
            Expanded(
              child: sideways
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: SquareDay(
                            column: (part, width, scrolls) => _FoodPart(part: part, width: width, scrolls: scrolls),
                          ),
                        ),
                        Expanded(child: page('food-sums', const [...sums, ...rest])),
                      ],
                    )
                  : page('food-all', [...sums, _Parts(beside: box.maxWidth >= 200 + 340 * scale), ...rest]),
            ),
            const BackupNudge(),
            ColoredBox(
              color: sky.deep,
              child: BottomBar(strip: WeekStrip(sky: sky)),
            ),
          ],
        );
      },
    );
  }
}

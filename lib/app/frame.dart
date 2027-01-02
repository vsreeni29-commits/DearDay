import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/day_time.dart';
import '../theme/scene.dart';
import '../theme/sky.dart';
import 'controls.dart';
import 'state.dart';

typedef Titles = ({String title, String below});

/// The words at the top of a page about one day.
Titles dayTitles(WidgetRef ref) {
  final day = ref.watch(shownDay), today = ref.watch(todayProvider), now = ref.watch(clockProvider);
  final year = day.year == today.year ? '' : ' ${day.year}';
  return (title: day.weekdayName, below: '${day.label}$year${day == today ? ', ${clock(now.hour * 60 + now.minute)}' : ''}');
}

Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
  final place = ref.read(placeProvider.notifier), d = await pickDay(context, ref.read(shownDay));
  if (d != null) place.goTo(d);
}

class TodayButton extends ConsumerWidget {
  const TodayButton({super.key, required this.sky});
  final Sky sky;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(placeProvider).day == null
      ? const SizedBox.shrink()
      : PillButton(
          key: const ValueKey('today'),
          label: 'Today',
          icon: Icons.wb_sunny_rounded,
          onTap: ref.read(placeProvider.notifier).today,
          fill: sky.gold,
          ink: sky.goldInk,
        );
}

/// The sky at the top of a phone, with the page's name, its buttons and the days to choose from.
class PhoneHeader extends ConsumerWidget {
  const PhoneHeader({
    super.key,
    required this.titles,
    required this.views,
    required this.buttons,
    required this.strip,
    this.oneDay = true,
    this.short = false,
    this.back,
    this.onDate,
  });
  final Titles titles;

  /// The switch at the top left.
  final Widget views;
  final List<Widget> buttons;

  /// Lies on the front hill.
  final Widget strip;

  /// Whether the page is about one day, so the date can be pressed.
  final bool oneDay;

  /// Leaves more room for what is below.
  final bool short;

  /// The way back to now, when it is not today that the page is about.
  final Widget? back;

  /// Chooses the date for a page that is not about one day.
  final VoidCallback? onDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context);
    final media = MediaQuery.of(context), large = media.textScaler.scale(16) > 21;
    final gap = (media.size.height * (oneDay && !short ? .155 : .12)).clamp(84.0, 135.0);
    return Stack(
      children: [
        Positioned.fill(
          child: SkyScene(
            sky: sky,
            ground: 76,
            gap: gap,
            // On a narrow phone the rings would reach the date.
            spread: large ? 1.6 : (oneDay ? (media.size.width < 380 ? 2.5 : 3.3) : 1.9),
            scale: gap / 135 * .25 + .75,
            words: oneDay ? wordsEnd(context) : double.infinity,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(fit: BoxFit.scaleDown, child: views),
                      ),
                    ),
                    for (final (i, b) in buttons.indexed) ...[SizedBox(width: i == 0 ? 10 : 8), b],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Semantics(
                        header: true,
                        child: Text(titles.title, style: anek(46, weight: 750, width: 112, color: sky.onSky, height: 1.05)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (oneDay)
                      InkWell(
                        key: const ValueKey('pick-date'),
                        onTap: onDate ?? () => _pickDate(context, ref),
                        child: Semantics(
                          button: true,
                          hint: onDate == null ? 'Choose another day' : 'Choose another month',
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                            child: Align(
                              widthFactor: 1,
                              alignment: Alignment.topLeft,
                              child: Text(titles.below, style: anek(20, weight: 700, color: sky.onSky)),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                // Large text wraps, so the sun moves down and stays clear of it.
                height: oneDay ? gap - (large ? -28 : 24) : gap + 6,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 18),
                    child: back ?? TodayButton(sky: sky),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 60), child: strip),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Where the title ends, for a sky behind it. Without [longest] that is the longest weekday.
double wordsEnd(BuildContext context, {double longest = 290}) => 22 + MediaQuery.textScalerOf(context).scale(longest);

/// The page's name and its buttons at the top of a wide screen.
class WideHeader extends ConsumerWidget {
  const WideHeader({super.key, required this.titles, required this.buttons, this.oneDay = true, this.onSun = false, this.onDate});
  final Titles titles;
  final List<Widget> buttons;
  final bool oneDay;

  /// Whether it lies across all four skies, starting on Morning.
  final bool onSun;

  /// Chooses the date for a page that is not about one day.
  final VoidCallback? onDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ink = onSun ? Sky.of(DayPart.morning).onSky : SkyScope.of(context).onSky;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Semantics(
            header: true,
            child: Text(titles.title, style: anek(42, weight: 750, width: 112, color: ink, height: 1.05)),
          ),
        ),
        const SizedBox(height: 4),
        LayoutBuilder(
          builder: (context, box) =>
              Text(titles.below, style: wholeWords(context, titles.below, anek(20, weight: 700, color: ink), box.maxWidth)),
        ),
      ],
    );
    return SafeArea(
      bottom: false,
      left: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, 18, 18, onSun ? 0 : 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: !oneDay
                  ? words
                  : Align(
                      alignment: Alignment.topLeft,
                      child: Semantics(
                        button: true,
                        child: InkWell(key: const ValueKey('pick-date'), onTap: onDate ?? () => _pickDate(context, ref), child: words),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            // In a narrow window with large text the buttons stand below each other.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .62),
              child: Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.end, children: buttons),
            ),
          ],
        ),
      ),
    );
  }
}

/// The views and the days to choose from, on the dark ground of a wide screen.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, this.views, required this.strip, this.back});

  /// The way back to now, when it is not today that the page is about.
  final Widget? back;
  final Widget? views;
  final Widget strip;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    left: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      child: Row(
        children: [
          if (views != null)
            Flexible(
              flex: 0,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .38),
                child: FittedBox(fit: BoxFit.scaleDown, child: views),
              ),
            ),
          const SizedBox(width: 16),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: back ?? TodayButton(sky: SkyScope.of(context)),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460, minHeight: 58), child: strip),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

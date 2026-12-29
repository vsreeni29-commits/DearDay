import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../activity/rules/schedule.dart';
import '../activity/ui/activity_editor.dart';
import '../activity/ui/day_phone.dart';
import '../activity/ui/day_wide.dart';
import '../activity/ui/month.dart';
import '../activity/ui/routine_editor.dart';
import '../activity/ui/week.dart';
import '../core/day_time.dart';
import '../theme/scene.dart';
import '../theme/sky.dart';
import 'backup_nudge.dart';
import 'controls.dart';
import 'settings_page.dart';
import 'state.dart';

class Home extends ConsumerWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context);
    final darkIcons = sky.part == DayPart.morning;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: darkIcons ? Brightness.dark : Brightness.light,
        systemNavigationBarIconBrightness: sky.dark || isWide(context) ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(body: isWide(context) ? const _WideHome() : const _PhoneHome()),
    );
  }
}

void _openRoutines(BuildContext context) => openPanel<void>(context, const RoutinesPage());
void _openSettings(BuildContext context) => openPanel<void>(context, const SettingsPage());

/// The words at the top of each view.
({String title, String below}) _titles(WidgetRef ref) {
  final day = ref.watch(shownDay), today = ref.watch(todayProvider), schedule = ref.watch(shownSchedule);
  String summary(Day a, Day b) => schedule == null ? '' : summaryLine(Summary.of(schedule.between(a, b)));
  switch (ref.watch(placeProvider.select((p) => p.view))) {
    case HomeView.day:
      final now = ref.watch(clockProvider);
      final year = day.year == today.year ? '' : ' ${day.year}';
      return (title: day.weekdayName, below: '${day.label}$year${day == today ? ', ${clock(now.hour * 60 + now.minute)}' : ''}');
    case HomeView.week:
      final monday = day.monday, away = (monday.number - today.monday.number) ~/ 7;
      return (
        title: switch (away) {
          0 => 'This week',
          1 => 'Next week',
          -1 => 'Last week',
          _ => 'Week',
        },
        below: summary(monday, monday.add(6)),
      );
    case HomeView.month:
      final first = day.firstOfMonth;
      return (title: day.monthName, below: summary(first, first.monthsLater(1).add(-1)));
  }
}

/// Moves one week or one month back or forward.
void _step(WidgetRef ref, int by) {
  final day = ref.read(shownDay), place = ref.read(placeProvider);
  final to = place.view == HomeView.month ? day.monthsLater(by) : day.add(7 * by);
  final today = ref.read(todayProvider);
  final sameMonth = to.year == today.year && to.month == today.month;
  ref.read(placeProvider.notifier).goTo(place.view == HomeView.month && sameMonth ? today : to);
}

/// The buttons for the previous and next week or month, with the dates between them.
class _Stepper extends ConsumerWidget {
  const _Stepper();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(shownDay), month = ref.watch(placeProvider).view == HomeView.month;
    final what = month ? 'month' : 'week';
    Widget button(IconData icon, String label, int by) => IconButton(
      onPressed: () => _step(ref, by),
      icon: Icon(icon, color: Colors.white, size: 30),
      tooltip: label,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        button(Icons.chevron_left_rounded, 'Previous $what', -1),
        Flexible(
          child: Text(
            month ? '${day.monthName} ${day.year}' : weekLabel(day),
            textAlign: TextAlign.center,
            style: anek(18, weight: 650, color: Colors.white),
          ),
        ),
        button(Icons.chevron_right_rounded, 'Next $what', 1),
      ],
    );
  }
}

class _TodayButton extends ConsumerWidget {
  const _TodayButton({required this.sky});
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

class _PhoneHome extends ConsumerWidget {
  const _PhoneHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(placeProvider.select((p) => p.view));
    final edges = MediaQuery.paddingOf(context);
    return Column(
      children: [
        // Keeps the clock and battery icons readable while the page scrolls.
        Container(color: SkyScope.of(context).sky, height: edges.top),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: edges.bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _PhoneHeader(),
                const BackupNudge(),
                if (view != HomeView.day)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                    child: Text(_titles(ref).below, style: anek(18, weight: 600, color: SkyScope.of(context).ink)),
                  ),
                switch (view) {
                  HomeView.day => const PhoneDay(),
                  HomeView.week => const PhoneWeek(),
                  HomeView.month => const Padding(padding: EdgeInsets.fromLTRB(10, 16, 10, 24), child: MonthGrid()),
                },
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PhoneHeader extends ConsumerWidget {
  const _PhoneHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), view = ref.watch(placeProvider.select((p) => p.view));
    final titles = _titles(ref), day = ref.watch(shownDay);
    final media = MediaQuery.of(context), large = media.textScaler.scale(16) > 21;
    final gap = (media.size.height * (view == HomeView.day ? .155 : .12)).clamp(84.0, 135.0);
    return Stack(
      children: [
        Positioned.fill(
          child: SkyScene(
            sky: sky,
            ground: 76,
            gap: gap,
            spread: large ? 1.6 : (view == HomeView.day ? 3.3 : 1.9),
            scale: gap / 135 * .25 + .75,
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
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ViewSwitch(sky: sky),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    RoundButton(icon: Icons.repeat_rounded, label: 'Routines', sky: sky, onTap: () => _openRoutines(context)),
                    const SizedBox(width: 8),
                    RoundButton(icon: Icons.settings_rounded, label: 'Settings', sky: sky, onTap: () => _openSettings(context)),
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
                    if (view == HomeView.day)
                      InkWell(
                        key: const ValueKey('pick-date'),
                        onTap: () async {
                          final d = await pickDay(context, day);
                          if (d != null) ref.read(placeProvider.notifier).goTo(d);
                        },
                        child: Semantics(
                          button: true,
                          hint: 'Choose another day',
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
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
                height: view == HomeView.day ? gap - (large ? -28 : 24) : gap + 6,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 18),
                    child: _TodayButton(sky: sky),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 60),
                  child: view == HomeView.day ? WeekStrip(sky: sky) : const _Stepper(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WideHome extends ConsumerWidget {
  const _WideHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), view = ref.watch(placeProvider.select((p) => p.view));
    final width = MediaQuery.sizeOf(context).width;
    return Row(
      children: [
        _Rail(sky: sky, wide: width >= 1300),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              // Each column needs room for an emoji, a tick and a word as long as "reflections".
              final fourColumns = box.maxWidth >= 580 + MediaQuery.textScalerOf(context).scale(340) && box.maxHeight > 520;
              if (view == HomeView.day && fourColumns) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    WideDay(header: const _WideHeader(onSun: true), top: (box.maxHeight * .3).clamp(150.0, 262.0), ground: 88),
                    const Positioned(left: 0, right: 0, bottom: 0, child: Column(children: [BackupNudge(), _BottomBar()])),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (view == HomeView.day && box.maxHeight > 640)
                    Stack(
                      children: [
                        Positioned.fill(child: SkyScene(sky: sky, ground: 4, gap: 96, spread: 2.4, scale: .8)),
                        const Padding(padding: EdgeInsets.only(bottom: 74), child: _WideHeader(onSun: false)),
                      ],
                    )
                  else
                    ColoredBox(color: sky.sky, child: const _WideHeader(onSun: false)),
                  Expanded(
                    child: switch (view) {
                      HomeView.day => const SquareDay(),
                      HomeView.week => const WideWeek(),
                      HomeView.month => LayoutBuilder(
                        builder: (context, box) => SingleChildScrollView(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1000),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                                child: MonthGrid(height: box.maxHeight - 26),
                              ),
                            ),
                          ),
                        ),
                      ),
                    },
                  ),
                  const BackupNudge(),
                  ColoredBox(color: sky.deep, child: const _BottomBar()),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WideHeader extends ConsumerWidget {
  const _WideHeader({required this.onSun});

  /// Whether it lies across all four skies, starting on Morning.
  final bool onSun;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), day = ref.watch(shownDay), titles = _titles(ref);
    final view = ref.watch(placeProvider.select((p) => p.view));
    final ink = onSun ? Sky.of(DayPart.morning).onSky : sky.onSky;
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
              child: view != HomeView.day
                  ? words
                  : Align(
                      alignment: Alignment.topLeft,
                      child: InkWell(
                        key: const ValueKey('pick-date'),
                        onTap: () async {
                          final d = await pickDay(context, day);
                          if (d != null) ref.read(placeProvider.notifier).goTo(d);
                        },
                        child: words,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.end,
              children: [
                PillButton(
                  key: const ValueKey('routines'),
                  label: 'Routines',
                  icon: Icons.repeat_rounded,
                  onTap: () => _openRoutines(context),
                  fill: sky.deep,
                  ink: Colors.white,
                ),
                PillButton(
                  key: const ValueKey('add'),
                  label: 'Add activity',
                  icon: Icons.add_rounded,
                  onTap: () => addActivity(context, ref, day),
                  fill: sky.gold,
                  ink: sky.goldInk,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Day, week and month, and the days to choose from, on the dark ground.
class _BottomBar extends ConsumerWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), view = ref.watch(placeProvider.select((p) => p.view));
    return SafeArea(
      top: false,
      left: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
        child: Row(
          children: [
            Flexible(
              flex: 0,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .38),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ViewSwitch(sky: sky, background: Colors.white.withValues(alpha: .16)),
                ),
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
                      child: _TodayButton(sky: sky),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460, minHeight: 58),
                        child: view == HomeView.day ? WeekStrip(sky: sky) : const _Stepper(),
                      ),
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
}

/// The side navigation. Other modules appear here once they are built.
class _Rail extends StatelessWidget {
  const _Rail({required this.sky, required this.wide});
  final Sky sky;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    Widget tab(IconData icon, String label, {bool selected = false, required VoidCallback onTap}) {
      final ink = selected ? sky.goldInk : Colors.white;
      final text = FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: anek(wide ? 19 : 16, weight: selected ? 700 : 550, color: ink),
        ),
      );
      return Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? sky.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            key: ValueKey('rail-$label'),
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Container(
              constraints: BoxConstraints(minHeight: wide ? 56 : 72),
              padding: EdgeInsets.symmetric(horizontal: wide ? 18 : 6, vertical: 8),
              child: wide
                  ? Row(
                      children: [
                        Icon(icon, color: ink, size: 26),
                        const SizedBox(width: 14),
                        Flexible(child: text),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, color: ink, size: 26),
                        const SizedBox(height: 4),
                        text,
                      ],
                    ),
            ),
          ),
        ),
      );
    }

    return Consumer(
      builder: (context, ref, _) => Container(
        color: sky.deep,
        width: (wide ? 212 : 104) + MediaQuery.paddingOf(context).left,
        padding: EdgeInsets.fromLTRB(
          10 + MediaQuery.paddingOf(context).left,
          MediaQuery.paddingOf(context).top + 20,
          10,
          MediaQuery.paddingOf(context).bottom + 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(wide ? 18 : 0, 6, 0, 18),
              child: Text(
                wide ? 'Dear Day' : 'Dear\nDay',
                textAlign: wide ? TextAlign.left : TextAlign.center,
                textScaler: TextScaler.noScaling,
                style: anek(wide ? 27 : 20, weight: 750, width: 115, color: Colors.white, height: 1),
              ),
            ),
            tab(Icons.calendar_today_rounded, 'Activity', selected: true, onTap: ref.read(placeProvider.notifier).today),
            const Spacer(),
            tab(Icons.settings_rounded, 'Settings', onTap: () => _openSettings(context)),
          ],
        ),
      ),
    );
  }
}

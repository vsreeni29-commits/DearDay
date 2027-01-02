import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/agenda.dart';
import '../../app/backup_nudge.dart';
import '../../app/controls.dart';
import '../../app/day_frame.dart';
import '../../app/frame.dart';
import '../../app/settings_page.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/scene.dart';
import '../../theme/sky.dart';
import '../rules/schedule.dart';
import 'activity_editor.dart';
import 'day_phone.dart';
import 'month.dart';
import 'part_column.dart';
import 'routine_editor.dart';
import 'week.dart';

void _openRoutines(BuildContext context) => openPanel<void>(context, const RoutinesPage());

/// The words at the top of each view.
Titles _titles(WidgetRef ref) {
  final day = ref.watch(shownDay), today = ref.watch(todayProvider), agenda = ref.watch(shownAgenda);
  String summary(Day a, Day b) => agenda == null ? '' : summaryLine(Summary.of(agenda.between(a, b)));
  switch (ref.watch(placeProvider.select((p) => p.view))) {
    case HomeView.day:
      return dayTitles(ref);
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

Widget _views(WidgetRef ref, Sky sky, {Color? background}) => ViewSwitch(
  sky: sky,
  background: background,
  views: {for (final v in HomeView.values) v: v.label},
  view: ref.watch(placeProvider.select((p) => p.view)),
  onChanged: ref.read(placeProvider.notifier).show,
);

class ActivityPhone extends ConsumerWidget {
  const ActivityPhone({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), view = ref.watch(placeProvider.select((p) => p.view));
    final titles = _titles(ref), oneDay = view == HomeView.day;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PhoneHeader(
            titles: titles,
            oneDay: oneDay,
            views: _views(ref, sky),
            buttons: [
              RoundButton(icon: Icons.repeat_rounded, label: 'Routines', sky: sky, onTap: () => _openRoutines(context)),
              RoundButton(icon: Icons.settings_rounded, label: 'Settings', sky: sky, onTap: () => openSettings(context)),
            ],
            strip: oneDay ? WeekStrip(sky: sky) : const _Stepper(),
          ),
          const BackupNudge(),
          if (!oneDay)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
              child: Text(titles.below, style: anek(18, weight: 600, color: sky.ink)),
            ),
          switch (view) {
            HomeView.day => const PhoneDay(),
            HomeView.week => const PhoneWeek(),
            HomeView.month => const Padding(padding: EdgeInsets.fromLTRB(10, 16, 10, 24), child: MonthGrid()),
          },
        ],
      ),
    );
  }
}

Widget _column(DayPart part, double width, bool scrolls) => PartColumn(part: part, width: width, scrolls: scrolls);

class ActivityWide extends ConsumerWidget {
  const ActivityWide({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), view = ref.watch(placeProvider.select((p) => p.view)), day = ref.watch(shownDay);
    WideHeader header({bool onSun = false}) => WideHeader(
      titles: _titles(ref),
      oneDay: view == HomeView.day,
      onSun: onSun,
      buttons: [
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
    );
    final bar = BottomBar(
      views: _views(ref, sky, background: Colors.white.withValues(alpha: .16)),
      strip: view == HomeView.day ? WeekStrip(sky: sky) : const _Stepper(),
    );
    return LayoutBuilder(
      builder: (context, box) {
        // Each column needs room for an emoji, a tick and a word as long as "reflections".
        final fourColumns = box.maxWidth >= 580 + MediaQuery.textScalerOf(context).scale(340) && box.maxHeight > 520;
        if (view == HomeView.day && fourColumns) {
          return Stack(
            fit: StackFit.expand,
            children: [
              WideDay(header: header(onSun: true), top: (box.maxHeight * .3).clamp(150.0, 262.0), ground: 88, column: _column),
              Positioned(left: 0, right: 0, bottom: 0, child: Column(children: [const BackupNudge(), bar])),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (view == HomeView.day && box.maxHeight > 640)
              Stack(
                children: [
                  Positioned.fill(
                    child: SkyScene(sky: sky, ground: 4, gap: 96, spread: 2.4, scale: .8, words: wordsEnd(context)),
                  ),
                  Padding(padding: const EdgeInsets.only(bottom: 74), child: header()),
                ],
              )
            else
              ColoredBox(color: sky.sky, child: header()),
            Expanded(
              child: switch (view) {
                HomeView.day => const SquareDay(column: _column),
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
            ColoredBox(color: sky.deep, child: bar),
          ],
        );
      },
    );
  }
}

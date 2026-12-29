import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/scene.dart';
import '../../theme/sky.dart';
import '../rules/model.dart';
import '../rules/schedule.dart';
import 'tiles.dart';

/// How far the day has gone, from 0 at the start of Morning to 1, with each part taking a quarter.
double dayProgress(DayParts parts, DateTime now) {
  final part = parts.partOf(now), start = parts.startOf(part);
  final end = part == DayPart.night ? parts.morning + minutesInDay : parts.startOf(DayPart.values[part.index + 1]);
  final minute = parts.startOn(now.hour * 60 + now.minute);
  return ((part.index + (minute - start) / (end - start)) / 4).clamp(.03, .97);
}

/// The four parts of the day side by side under one path of the sun.
class WideDay extends ConsumerWidget {
  const WideDay({super.key, required this.header, required this.top, required this.ground});

  /// Lies over the sky at the top.
  final Widget header;

  /// Height of the sky above the headings, and of the dark ground at the bottom.
  final double top, ground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(shownDay), isToday = day == ref.watch(todayProvider);
    final current = Sky.of(ref.watch(currentPart));
    return Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, box) => Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final p in DayPart.values)
                Expanded(
                  child: ColoredBox(
                    color: Sky.of(p).sky,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hills(sky: Sky.of(p), ground: ground),
                        Padding(
                          padding: EdgeInsets.only(top: top, bottom: ground),
                          child: PartColumn(part: p, width: box.maxWidth / 4),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: top,
          child: IgnorePointer(
            child: SunPath(
              sky: current,
              progress: isToday ? dayProgress(ref.watch(partsProvider), ref.watch(clockProvider)) : null,
              top: top * .27,
              height: top * .7,
            ),
          ),
        ),
        Positioned(left: 0, right: 0, top: 0, child: header),
      ],
    );
  }
}

/// An upright tablet has room for two parts beside each other. In a short window
/// the four parts grow to fit what is in them and scroll as one page.
class SquareDay extends StatelessWidget {
  const SquareDay({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final short = box.maxHeight / 2 < MediaQuery.textScalerOf(context).scale(280);
      Widget row(DayPart a, DayPart b) => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in [a, b])
            Expanded(
              child: ColoredBox(
                color: Sky.of(p).sky,
                child: Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: PartColumn(part: p, width: box.maxWidth / 2, scrolls: !short),
                ),
              ),
            ),
        ],
      );
      final rows = [row(DayPart.morning, DayPart.afternoon), row(DayPart.evening, DayPart.night)];
      return short
          ? SingleChildScrollView(
              child: Column(children: [for (final r in rows) IntrinsicHeight(child: r)]),
            )
          : Column(children: [for (final r in rows) Expanded(child: r)]);
    },
  );
}

/// One part of the day: its name, its hours, and its activities as cards.
class PartColumn extends ConsumerWidget {
  const PartColumn({super.key, required this.part, required this.width, this.scrolls = true});
  final DayPart part;
  final double width;

  /// Whether its activities scroll by themselves.
  final bool scrolls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = Sky.of(part), day = ref.watch(shownDay), schedule = ref.watch(shownSchedule);
    final all = schedule == null ? const <Occurrence>[] : byPart(schedule, schedule.on(day))[part]!;
    final overlaps = schedule == null ? const <String, List<Occurrence>>{} : findOverlaps(schedule.between(day.add(-1), day.add(1)));
    const inside = EdgeInsets.fromLTRB(13, 8, 13, 24);
    final cards = [
      if (schedule != null && all.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Text('Nothing planned', style: anek(17, weight: 550, color: sky.onSky)),
        ),
      for (final o in all)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ActivityCard(key: ValueKey(o.key), occurrence: o, sky: sky, width: width - inside.horizontal, overlaps: overlaps[o.key]),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Semantics(
                  header: true,
                  child: Text(part.label, style: anek(26, weight: 750, width: 112, color: sky.onSky, height: 1.05)),
                ),
              ),
              const SizedBox(height: 4),
              Text(ref.watch(partsProvider).hours(part), style: anek(17, weight: 550, color: sky.onSky)),
            ],
          ),
        ),
        if (scrolls)
          Expanded(
            child: ListView(padding: inside, children: cards),
          )
        else
          Padding(
            padding: inside,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: cards),
          ),
      ],
    );
  }
}

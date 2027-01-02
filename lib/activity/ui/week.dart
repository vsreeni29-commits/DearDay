import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/agenda.dart';
import '../../app/controls.dart';
import '../../app/press.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/scene.dart';
import '../../theme/sky.dart';
import '../rules/agenda.dart';
import '../rules/model.dart';
import '../rules/schedule.dart';
import 'tiles.dart';

/// "18 of 40 done, 12 hr 30 min of 30 hr"
String summaryLine(Summary s) => s.planned == 0
    ? 'Nothing planned'
    : '${s.done} of ${s.planned} done, ${lengthLabel(s.doneMinutes)} of ${lengthLabel(s.plannedMinutes)}'
          '${s.skipped > 0 ? ', ${s.skipped} skipped' : ''}';

/// "28 December to 3 January"
String weekLabel(Day day) {
  final a = day.monday, b = a.add(6);
  return a.month == b.month ? '${a.dayOfMonth} to ${b.label}' : '${a.label} to ${b.label}';
}

/// "3 of 10 done", or "10 planned" when the day has not started.
String countLine(Summary s, {required bool ahead}) => s.planned == 0
    ? 'Nothing planned'
    : ahead && s.done == 0
    ? '${s.planned} planned'
    : '${s.done} of ${s.planned} done';

/// On the phone, one row for each day.
class PhoneWeek extends ConsumerWidget {
  const PhoneWeek({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context);
    final monday = ref.watch(shownDay).monday, today = ref.watch(todayProvider);
    final agenda = ref.watch(shownAgenda);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 24),
      child: Column(
        children: [
          if (agenda != null)
            for (var i = 0; i < 7; i++) _row(ref, agenda, monday.add(i), today, sky),
        ],
      ),
    );
  }

  Widget _row(WidgetRef ref, Agenda agenda, Day d, Day today, Sky sky) {
    final all = agenda.on(d), s = Summary.of(all), isToday = d == today;
    final ink = isToday ? sky.nowInk : sky.ink, soft = isToday ? sky.nowInk : sky.soft;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: isToday ? sky.now : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: Press(
          key: ValueKey('week-${d.number}'),
          borderRadius: BorderRadius.circular(24),
          onTap: () => ref.read(placeProvider.notifier).goTo(d, view: HomeView.day),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: SizedBox(
                    width: 54,
                    child: s.fill == null
                        ? null
                        : DaySun(
                            fill: s.fill,
                            size: 54,
                            colour: isToday ? Colors.white : sky.sun,
                            ring: d > today && s.done == 0 ? soft.withValues(alpha: .5) : ink,
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${d.weekdayName} ${d.dayOfMonth}', style: anek(20, weight: 700, color: ink)),
                      Text(
                        countLine(s, ahead: d > today),
                        style: anek(16, color: soft),
                      ),
                      if (all.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: ExcludeSemantics(
                            child: Wrap(
                              spacing: 5,
                              runSpacing: 2,
                              children: [
                                for (final o in all)
                                  Opacity(
                                    opacity: o.mark == Mark.skipped ? .4 : 1,
                                    child: Text(o.details.emoji, style: emojiStyle(20), textScaler: TextScaler.noScaling),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// On wide screens, seven days side by side with the four parts from top to bottom.
class WideWeek extends ConsumerStatefulWidget {
  const WideWeek({super.key});
  @override
  ConsumerState<WideWeek> createState() => _WideWeekState();
}

class _WideWeekState extends ConsumerState<WideWeek> {
  final _parts = {for (final p in DayPart.values) p: GlobalKey()};
  bool _moved = false;

  /// Opens at the part of the day that is on now.
  void _showNow() {
    if (_moved) return;
    _moved = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final at = _parts[ref.read(currentPart)]!.currentContext;
      if (at != null) Scrollable.ensureVisible(at);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sky = SkyScope.of(context);
    final monday = ref.watch(shownDay).monday, today = ref.watch(todayProvider), now = ref.watch(clockProvider);
    final agenda = ref.watch(shownAgenda);
    if (agenda == null) return const SizedBox.expand();
    _showNow();
    final days = [for (var i = 0; i < 7; i++) byPart(agenda, agenda.on(monday.add(i)))];
    return Column(
      children: [
        Container(
          color: sky.deep,
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [for (var i = 0; i < 7; i++) Expanded(child: _head(ref, sky, monday.add(i), today, days[i].values.expand((l) => l)))],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              child: Column(
                children: [
                  for (final p in DayPart.values)
                    ColoredBox(
                      key: _parts[p],
                      color: Sky.of(p).sky,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight / 4),
                        child: IntrinsicHeight(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                                child: Text(p.label, style: anek(19, weight: 700, width: 112, color: Sky.of(p).onSky)),
                              ),
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    for (var i = 0; i < 7; i++)
                                      Expanded(
                                        child: Container(
                                          color: monday.add(i) == today ? Sky.of(p).rings[0].withValues(alpha: .7) : null,
                                          padding: const EdgeInsets.fromLTRB(5, 6, 5, 8),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                            children: [
                                              for (final o in days[i][p]!)
                                                Padding(
                                                  padding: const EdgeInsets.only(bottom: 5),
                                                  child: _chip(context, ref, o, isNow(o, now), Sky.of(p), box.maxWidth / 7 - 10),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _head(WidgetRef ref, Sky sky, Day d, Day today, Iterable<Occurrence> all) {
    final s = Summary.of(all), isToday = d == today, ink = isToday ? sky.goldInk : Colors.white;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: isToday ? sky.gold : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: Press(
          key: ValueKey('week-${d.number}'),
          borderRadius: BorderRadius.circular(18),
          onTap: () => ref.read(placeProvider.notifier).goTo(d, view: HomeView.day),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('${d.weekdayName.substring(0, 3)} ${d.dayOfMonth}', style: anek(18, weight: 700, color: ink)),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      s.planned == 0 ? 'Free' : countLine(s, ahead: d > today),
                      style: anek(15, weight: 500, color: ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// One activity, [width] wide. Where that is narrow, its words go under the emoji.
  Widget _chip(BuildContext context, WidgetRef ref, Occurrence o, bool now, Sky sky, double width) {
    final narrow = width < MediaQuery.textScalerOf(context).scale(130);
    final done = o.mark == Mark.done, skipped = o.mark == Mark.skipped, time = skipped ? 'Skipped' : clock(o.details.start);
    final room = width - 15 - (narrow ? 0 : 32 + (done ? 20 : 0));
    final emoji = ExcludeSemantics(
      child: Text(o.details.emoji, style: emojiStyle(19), textScaler: TextScaler.noScaling),
    );
    const tick = Icon(Icons.check_circle_rounded, size: 20, color: cardInk, semanticLabel: 'Done');
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          o.details.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: wholeWords(
            context,
            o.details.name,
            anek(15.5, weight: 700, width: 88, color: cardInk, height: 1.1),
            room,
          ).copyWith(decoration: skipped ? TextDecoration.lineThrough : null),
        ),
        Text(time, style: wholeWords(context, time, anek(14, weight: 450, width: 90, color: cardInk), room)),
      ],
    );
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: now ? [BoxShadow(color: sky.sun, spreadRadius: 3)] : null,
      ),
      child: Material(
        color: now ? Colors.white : cardColours[o.details.colour % cardColours.length],
        borderRadius: BorderRadius.circular(16),
        child: Press(
          key: ValueKey('open-${o.key}'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => openOccurrence(context, ref, o),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 5, 6, 5),
              child: narrow
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [emoji, const Spacer(), if (done) tick]),
                        words,
                      ],
                    )
                  : Row(
                      children: [
                        emoji,
                        const SizedBox(width: 6),
                        Expanded(child: words),
                        if (done) tick,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/day_frame.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/model.dart';
import '../rules/schedule.dart';
import 'tiles.dart';

/// The activities of one part of the day.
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
    final cards = [
      if (schedule != null && all.isEmpty) PartFrame.note(sky, 'Nothing planned'),
      for (final o in all)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ActivityCard(
            key: ValueKey(o.key),
            occurrence: o,
            sky: sky,
            width: width - PartFrame.inside.horizontal,
            overlaps: overlaps[o.key],
          ),
        ),
    ];
    return PartFrame(part: part, scrolls: scrolls, cards: cards);
  }
}

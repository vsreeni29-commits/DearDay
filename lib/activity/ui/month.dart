import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/agenda.dart';
import '../../app/press.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/scene.dart';
import '../../theme/sky.dart';
import '../rules/agenda.dart';
import '../rules/schedule.dart';

/// A month of small suns that fill up as each day's activities and tasks are done.
class MonthGrid extends ConsumerWidget {
  const MonthGrid({super.key, this.height});

  /// Spreads the rows over this height where there is room for it, on wide screens.
  final double? height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context);
    final first = ref.watch(shownDay).firstOfMonth, last = first.monthsLater(1).add(-1), today = ref.watch(todayProvider);
    final agenda = ref.watch(shownAgenda);
    final weeks = [for (var m = first.monday; m <= last; m = m.add(7)) m];
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final rowHeight = height == null ? 84.0 : ((height! - 90 * scale) / weeks.length).clamp(68.0, 120.0);
    Widget row(Day monday) => Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: monday.add(i) < first || monday.add(i) > last
                ? const SizedBox()
                : _cell(ref, agenda, monday.add(i), today, sky, rowHeight - 34),
          ),
      ],
    );
    return Column(
      children: [
        Row(
          children: [
            for (final n in weekdayNames)
              Expanded(
                child: Center(
                  child: Semantics(
                    label: n,
                    excludeSemantics: true,
                    child: Text(n[0], style: anek(16, weight: 600, color: sky.soft)),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (final m in weeks) SizedBox(height: rowHeight, child: row(m)),
        const SizedBox(height: 14),
        _Legend(sky: sky),
      ],
    );
  }

  Widget _cell(WidgetRef ref, Agenda? agenda, Day d, Day today, Sky sky, double room) {
    final s = agenda == null ? null : Summary.of(agenda.on(d));
    final waiting = s?.fill == 0 && d >= today, isToday = d == today;
    final said = s == null || s.planned == 0 ? 'nothing planned' : '${s.done} of ${s.planned} done';
    return Semantics(
      button: true,
      label: '${d.weekdayName} ${d.label}, $said',
      excludeSemantics: true,
      onTap: () => ref.read(placeProvider.notifier).goTo(d, view: HomeView.day),
      child: Press(
        key: ValueKey('month-${d.number}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => ref.read(placeProvider.notifier).goTo(d, view: HomeView.day),
        child: LayoutBuilder(
          builder: (context, box) {
            final size = room.clamp(20.0, 78.0).clamp(20.0, box.maxWidth * .84);
            return Column(
              children: [
                DaySun(fill: s?.fill, size: size, colour: sky.sun, ring: waiting ? sky.soft.withValues(alpha: .5) : sky.ink),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(color: isToday ? sky.gold : null, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    '${d.dayOfMonth}',
                    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
                    style: anek(17, weight: isToday ? 750 : 550, color: isToday ? sky.goldInk : sky.ink),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.sky});
  final Sky sky;

  @override
  Widget build(BuildContext context) {
    Widget item(double fill, String label, {bool faint = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DaySun(fill: fill, size: 30, colour: sky.sun, ring: faint ? sky.soft.withValues(alpha: .5) : sky.ink),
        const SizedBox(width: 4),
        Text(label, style: anek(16, color: sky.ink)),
      ],
    );
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      alignment: WrapAlignment.center,
      children: [item(1, 'All done'), item(.5, 'Partly done'), item(0, 'None done'), item(0, 'Still to come', faint: true)],
    );
  }
}

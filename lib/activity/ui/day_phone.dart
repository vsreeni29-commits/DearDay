import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/agenda.dart';
import '../../app/controls.dart';
import '../../app/press.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/agenda.dart';
import '../rules/model.dart';
import '../rules/schedule.dart';
import 'activity_editor.dart';
import 'tiles.dart';

/// The part of the day that is on now, with bars for the other parts.
class PhoneDay extends ConsumerWidget {
  const PhoneDay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), part = sky.part;
    final day = ref.watch(shownDay), today = ref.watch(todayProvider);
    final agenda = ref.watch(shownAgenda);
    final all = agenda?.on(day) ?? const <Occurrence>[];
    final parts = agenda == null ? null : byPart(agenda, all);
    final here = parts?[part] ?? const <Occurrence>[];
    final overlaps = agenda == null ? const <String, List<Occurrence>>{} : findOverlaps(agenda.between(day.add(-1), day.add(1)));
    final summary = Summary.of(all);
    final hours = ref.watch(partsProvider).hours(part);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Semantics(
                        header: true,
                        child: Text(part.label, style: anek(30, weight: 700, width: 112, color: sky.ink, height: 1.05)),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      agenda == null || all.isEmpty ? hours : '${summary.done} of ${summary.planned} done${day == today ? ' today' : ''}',
                      style: anek(16, color: sky.soft),
                    ),
                  ],
                ),
              ),
              PillButton(
                key: const ValueKey('add'),
                label: 'Add',
                icon: Icons.add_rounded,
                onTap: () => addActivity(context, ref, day, part: part),
                fill: sky.action,
                ink: sky.actionInk,
              ),
            ],
          ),
        ),
        if (agenda != null && here.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
            child: Text(
              all.isEmpty && agenda.schedule.data.routines.isEmpty
                  ? 'Nothing planned yet. Add an activity, or make a routine that fills your days by itself.'
                  : 'Nothing planned for this ${part.label.toLowerCase()}.',
              style: anek(18, color: sky.ink, height: 1.35),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              for (final o in here)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: ActivityRow(key: ValueKey(o.key), occurrence: o, sky: sky, overlaps: overlaps[o.key]),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (agenda != null) ..._bars(context, ref, agenda, day, today, part, parts!),
        const SizedBox(height: 24),
      ],
    );
  }

  /// Later parts first, then tomorrow morning at night, then the parts that have passed.
  Iterable<Widget> _bars(
    BuildContext context,
    WidgetRef ref,
    Agenda agenda,
    Day day,
    Day today,
    DayPart part,
    Map<DayPart, List<Occurrence>> parts,
  ) sync* {
    Widget bar(DayPart p, String label, List<Occurrence> all, Day d) => _PartBar(
      part: p,
      label: label,
      all: all,
      onTap: () {
        final now = d == today && p == ref.read(currentPart);
        ref.read(placeProvider.notifier).goTo(d, part: now ? null : p);
        Scrollable.maybeOf(context)?.position.animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      },
    );
    for (final p in DayPart.values.skip(part.index + 1)) {
      yield bar(p, p.label, parts[p]!, day);
    }
    if (part == DayPart.night) {
      final next = day.add(1);
      yield bar(
        DayPart.morning,
        day == today ? 'Tomorrow morning' : '${next.weekdayName} morning',
        byPart(agenda, agenda.on(next))[DayPart.morning]!,
        next,
      );
    }
    for (final p in DayPart.values.take(part.index)) {
      yield bar(p, p.label, parts[p]!, day);
    }
  }
}

class _PartBar extends StatelessWidget {
  const _PartBar({required this.part, required this.label, required this.all, required this.onTap});
  final DayPart part;
  final String label;
  final List<Occurrence> all;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sky = Sky.of(part), s = Summary.of(all);
    final count = s.planned == 0
        ? 'Nothing planned'
        : s.done > 0
        ? '${s.done} of ${s.planned} done'
        : '${s.planned} planned';
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      child: Material(
        color: sky.sky,
        borderRadius: BorderRadius.circular(22),
        child: Press(
          key: ValueKey('bar-${part.name}'),
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Align(
                heightFactor: 1,
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      Text(label, style: anek(18, weight: 700, color: sky.onSky)),
                      Text(count, style: anek(18, weight: 500, color: sky.onSky)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/state.dart';
import '../../core/busy.dart';
import '../../core/day_time.dart';
import '../../theme/scene.dart';
import '../../theme/sky.dart';
import '../rules/plan.dart';
import '../state.dart';
import 'task_sheet.dart';

/// "2 hr 19 min of work, done by 7:40 pm"
String planLine(DayPlan p) {
  final late = p.plan.late, ends = p.plan.ends;
  if (ends == null) return 'Your tasks with their times';
  final by = '${ends > minutesInDay ? '${p.day.add(ends ~/ minutesInDay).weekdayName} ' : ''}${clock(ends)}';
  return '${lengthLabel(p.plan.work)} of work, done by $by${late == 0 ? '' : '. ${late == 1 ? '1 task ends' : '$late tasks end'} after midnight'}';
}

/// The tasks at their times, between what is already in the day, under the sky of each part of the day.
class PlanPane extends ConsumerStatefulWidget {
  const PlanPane({super.key, required this.plan, this.above = const [], this.atNow = false});
  final DayPlan plan;

  /// Scrolls away with the plan.
  final List<Widget> above;

  /// Whether it opens at this moment instead of at the first task.
  final bool atNow;

  @override
  ConsumerState<PlanPane> createState() => _PlanPaneState();
}

class _PlanPaneState extends ConsumerState<PlanPane> {
  final _now = GlobalKey();
  DayPlan get plan => widget.plan;

  @override
  void initState() {
    super.initState();
    if (!widget.atNow) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_now.currentContext case final here?) Scrollable.ensureVisible(here, alignment: .3);
    });
  }

  @override
  Widget build(BuildContext context) {
    final stretches = _stretches(ref.watch(partsProvider));
    final last = stretches.isEmpty ? SkyScope.of(context) : Sky.of(stretches.last.part), now = plan.now;
    final all = [for (final s in stretches) ...s.entries];
    final next = now == null ? null : all.where((e) => e.to > now).firstOrNull ?? all.lastOrNull;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...widget.above,
              if (plan.plan.unplaced.isNotEmpty) _Unplaced(plan: plan),
              for (final s in stretches) _Stretch(stretch: s, plan: plan, next: next, nextKey: _now),
            ],
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: ColoredBox(
            color: last.sky,
            child: SizedBox(height: 110, child: Hills(sky: last, ground: 22)),
          ),
        ),
      ],
    );
  }

  /// Everything from the first task to the last one, grouped by the parts of the day.
  List<({DayPart part, String title, List<_Entry> entries})> _stretches(DayParts parts) {
    final slots = plan.plan.slots;
    if (slots.isEmpty) return const [];
    final first = math.min(plan.setup.start, slots.first.from), last = plan.plan.ends!;
    final entries = <_Entry>[
      for (final s in slots) _Entry(s.from, s.to, slot: s),
      if (plan.setup.around)
        for (final b in plan.busy)
          if (b.to > first && b.from < last) _Entry(b.from, b.to, busy: b),
    ]..sort((a, b) => a.from.compareTo(b.from));
    final result = <({DayPart part, String title, List<_Entry> entries})>[];
    var end = first;
    int? before;
    for (final e in entries) {
      final appDay = ((e.from - parts.morning) / minutesInDay).floor(), part = parts.partAt(e.from), key = appDay * 4 + part.index;
      if (key != before) {
        final title = appDay <= 0 ? part.label : '${plan.day.add(appDay).weekdayName} ${part.label.toLowerCase()}';
        result.add((part: part, title: title, entries: []));
      }
      before = key;
      result.last.entries.add(e..free = math.max(0, e.from - end));
      end = math.max(end, e.to);
    }
    return result;
  }
}

class _Entry {
  _Entry(this.from, this.to, {this.slot, this.busy});
  final int from, to;
  final Slot? slot;
  final Busy? busy;

  /// Unused minutes just before it.
  int free = 0;
}

/// Tasks that need more time in one go than there is.
class _Unplaced extends StatelessWidget {
  const _Unplaced({required this.plan});
  final DayPlan plan;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), all = plan.plan.unplaced;
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.error, width: 2),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final t in all)
            Text('${t.name} needs ${lengthLabel(t.length)} in one go.', style: anek(18, weight: 650, color: s.ink, height: 1.3)),
          Text(
            'No free time is that long before ${plan.day.add(2).weekdayName}. '
            'Split ${all.length == 1 ? 'it into smaller tasks' : 'them into smaller tasks'}, or turn off working around your activities.',
            style: anek(16, color: s.ink, height: 1.3),
          ),
        ],
      ),
    );
  }
}

class _Stretch extends StatelessWidget {
  const _Stretch({required this.stretch, required this.plan, required this.next, required this.nextKey});
  final ({DayPart part, String title, List<_Entry> entries}) stretch;
  final DayPlan plan;

  /// What is on now, or comes next, or came last.
  final _Entry? next;
  final GlobalKey nextKey;

  @override
  Widget build(BuildContext context) {
    final sky = Sky.of(stretch.part);
    return Container(
      color: sky.sky,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      child: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8),
              child: Semantics(
                header: true,
                child: Text(stretch.title, style: anek(22, weight: 750, width: 112, color: sky.onSky, height: 1.1)),
              ),
            ),
            for (final e in stretch.entries) ...[
              if (e.free > 0) _Free(from: e.from - e.free, to: e.from, plan: plan, sky: sky),
              Padding(
                key: e == next ? nextKey : null,
                padding: const EdgeInsets.only(bottom: 8),
                child: e.slot != null
                    ? _TaskCard(slot: e.slot!, plan: plan, sky: sky, width: box.maxWidth)
                    : _BusyCard(busy: e.busy!, day: plan.day, sky: sky, width: box.maxWidth),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Taller for a longer time, within limits, so the shape of the day can be seen.
double _height(int minutes, double least) => (minutes * 1.05).clamp(least, 190).toDouble();

class _Free extends StatelessWidget {
  const _Free({required this.from, required this.to, required this.plan, required this.sky});
  final int from, to;
  final DayPlan plan;
  final Sky sky;

  @override
  Widget build(BuildContext context) {
    final now = plan.now, here = now != null && from <= now && now < to;
    return Container(
      constraints: BoxConstraints(minHeight: _height(to - from, 30)),
      padding: const EdgeInsets.fromLTRB(12, 0, 8, 8),
      alignment: Alignment.centerLeft,
      child: Text(
        '${here ? 'Now ${clock(now)}, ' : ''}${lengthLabel(to - from)} free',
        style: anek(16, weight: here ? 700 : 550, color: sky.onSky),
      ),
    );
  }
}

class _TaskCard extends ConsumerWidget {
  const _TaskCard({required this.slot, required this.plan, required this.sky, required this.width});
  final Slot slot;
  final DayPlan plan;
  final Sky sky;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = slot.task, current = plan.isNow(slot), room = width - 122;
    final times = slotTimes(plan.day, slot.from, slot.to);
    final besides = plan.setup.around ? const <Busy>[] : plan.besides(slot);
    final notes = [
      if (t.done) realLine(t) else if (current) 'Now, until ${clock(slot.to)}',
      if (slot.pastMidnight && slot.from < minutesInDay) 'Runs past midnight',
      if (besides.isNotEmpty) 'Same time as ${besides.map((b) => b.name).join(', ')}',
    ];
    final small = anek(15, weight: 520, width: 90, color: cardInk);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: current ? [BoxShadow(color: sky.sun, spreadRadius: 5)] : null,
      ),
      child: Material(
        color: current ? Colors.white : cardColours[t.colour % cardColours.length],
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          key: ValueKey('plan-${t.id}'),
          borderRadius: BorderRadius.circular(26),
          onTap: () => openTask(context, t),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: _height(slot.to - slot.from, 66)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Text(t.emoji, style: emojiStyle(29), textScaler: TextScaler.noScaling),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          times,
                          style: wholeWords(context, times, anek(17, weight: 750, width: 96, color: cardInk, height: 1.15), room),
                        ),
                        Text(
                          t.name,
                          style: wholeWords(context, t.name, anek(18.5, weight: 600, width: 92, color: cardInk, height: 1.15), room),
                        ),
                        for (final n in notes) Text(n, style: wholeWords(context, n, small, room)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  TickButton(
                    key: ValueKey('plan-tick-${t.id}'),
                    name: t.name,
                    done: t.done,
                    ring: cardInk,
                    fill: cardInk,
                    ink: Colors.white,
                    onTap: () => toggleTask(ref, t),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An activity that was already in the day. Only an outline, so the tasks stand out.
class _BusyCard extends StatelessWidget {
  const _BusyCard({required this.busy, required this.day, required this.sky, required this.width});
  final Busy busy;
  final Day day;
  final Sky sky;
  final double width;

  @override
  Widget build(BuildContext context) {
    final b = busy, room = width - 76, times = slotTimes(day, b.from, b.to);
    return Container(
      constraints: BoxConstraints(minHeight: _height(math.min(b.to - b.from, 85), 54)),
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: sky.onSky, width: 1.5),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Text(b.emoji, style: emojiStyle(25), textScaler: TextScaler.noScaling),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(times, style: wholeWords(context, times, anek(16, weight: 600, width: 96, color: sky.onSky, height: 1.15), room)),
                Text(b.name, style: wholeWords(context, b.name, anek(17, weight: 500, width: 92, color: sky.onSky, height: 1.15), room)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

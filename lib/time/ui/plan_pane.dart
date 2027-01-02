import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/press.dart';
import '../../app/state.dart';
import '../../core/busy.dart';
import '../../core/day_time.dart';
import '../../theme/scene.dart';
import '../../theme/sky.dart';
import '../rules/day_plan.dart';
import '../rules/plan.dart';
import '../state.dart';
import 'questions.dart';
import 'task_sheet.dart';

/// "2 hr 19 min of work, done by 7:40 pm"
String planLine(DayPlan p) {
  final late = p.plan.late, ends = p.plan.ends;
  if (ends == null) return 'Your tasks with their times';
  return '${lengthLabel(p.plan.work)} of work, done by ${clock(ends)}${late == 0 ? '' : '. ${late == 1 ? '1 task ends' : '$late tasks end'} after midnight'}';
}

/// The tasks at their times, between what is already in the day, under the sky of each part of the day.
/// A task slides to another place after a long press.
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
  final _rows = <GlobalKey>[];
  DayPlan get plan => widget.plan;

  /// The row that a task being slid is just above now, or null when it would not move.
  final _gap = ValueNotifier<int?>(null);
  EdgeDraggingAutoScroller? _scroller;
  Offset _finger = Offset.zero;

  /// The touch was broken off, for example by a gesture of the system. That is not the same as letting go.
  bool _brokenOff = false;

  @override
  void initState() {
    super.initState();
    if (!widget.atNow) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_now.currentContext case final here?) Scrollable.ensureVisible(here, alignment: .3);
    });
  }

  @override
  void dispose() {
    _scroller?.stopAutoScroll();
    _gap.dispose();
    super.dispose();
  }

  // Sliding

  /// The row under the finger: the upper half of a card means above it, the lower half below it,
  /// and free time means where it starts.
  int _rowAt(double y) {
    final rows = plan.timeline;
    for (var i = 0; i < rows.length; i++) {
      final box = _rows[i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero).dy, height = box.size.height;
      if (y < top + (rows[i].free ? height : height / 2)) return i;
    }
    return rows.length;
  }

  /// The page scrolls by itself during a drag, and Flutter finds no drop targets inside it meanwhile.
  /// So the place follows from where the finger is.
  void _look(String id) {
    final page = _scroller?.scrollable.context.findRenderObject() as RenderBox?;
    final inside = page != null && page.size.contains(page.globalToLocal(_finger));
    final row = inside ? _rowAt(_finger.dy) : null;
    _gap.value = row == null || plan.slide(id, row) == null ? null : row;
  }

  void _slideTo(Offset finger, String id) {
    _finger = finger;
    _look(id);
    // The page follows when the finger comes near its upper or lower edge, and keeps going while it stays there.
    _scroller?.startAutoScrollIfNecessary(Rect.fromCenter(center: finger, width: 1, height: 130));
  }

  void _started(String id) {
    _scroller = EdgeDraggingAutoScroller(Scrollable.of(context), velocityScalar: 40, onScrollViewScrolled: () => _slideTo(_finger, id));
  }

  Future<void> _ended(String id) async {
    final to = _brokenOff ? null : _gap.value;
    _scroller?.stopAutoScroll();
    _scroller = null;
    _gap.value = null;
    if (to != null) await rearrange(context, ref, plan, ({move = const {}, keep = const {}}) => plan.slide(id, to, move: move, keep: keep));
  }

  @override
  Widget build(BuildContext context) {
    final rows = plan.timeline, stretches = _stretches(ref.watch(partsProvider));
    while (_rows.length < rows.length) {
      _rows.add(GlobalKey());
    }
    final last = stretches.isEmpty ? SkyScope.of(context) : Sky.of(stretches.last.part), now = plan.now;
    final solid = [
      for (final e in rows)
        if (!e.free) e,
    ];
    final next = now == null ? null : solid.where((e) => e.to > now).firstOrNull ?? solid.lastOrNull;

    Widget row(int i, Sky sky, double width) {
      final e = rows[i];
      final child = e.free
          ? _Free(from: e.from, to: e.to, plan: plan, sky: sky)
          : Padding(
              key: e == next ? _now : null,
              padding: const EdgeInsets.only(bottom: 8),
              child: e.busy != null
                  ? _BusyCard(busy: e.busy!, sky: sky, width: width)
                  : e.open == null
                  ? _TaskCard(slot: e.slot!, plan: plan, sky: sky, width: width)
                  : _slidable(e.slot!, sky, width),
            );
      return Stack(
        key: _rows[i],
        clipBehavior: Clip.none,
        children: [
          SizedBox(width: double.infinity, child: child),
          _Mark(gap: _gap, row: i, sky: sky, below: false),
          if (i == rows.length - 1) _Mark(gap: _gap, row: rows.length, sky: sky, below: true),
        ],
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...widget.above,
              for (final s in stretches)
                _Stretch(
                  title: s.part.label,
                  sky: Sky.of(s.part),
                  rows: [for (final i in s.rows) (width) => row(i, Sky.of(s.part), width)],
                ),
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

  /// A card that can be slid by a finger, the pen or the mouse, or with a screen reader's actions.
  Widget _slidable(Slot slot, Sky sky, double width) {
    final t = slot.task, card = _TaskCard(slot: slot, plan: plan, sky: sky, width: width);
    Future<void> step(bool up) async {
      final done = await rearrange(
        context,
        ref,
        plan,
        ({move = const {}, keep = const {}}) => plan.step(t.id, up: up, move: move, keep: keep),
      );
      if (!done || !mounted) return;
      final now = (await ref.read(planner).read(plan.day)).slotOf(t);
      if (now != null && mounted) say(context, '${t.name}, ${clockRange(now.from, now.to)}');
    }

    return Semantics(
      customSemanticsActions: {
        if (plan.step(t.id, up: true) != null) const CustomSemanticsAction(label: 'Move up'): () => step(true),
        if (plan.step(t.id, up: false) != null) const CustomSemanticsAction(label: 'Move down'): () => step(false),
      },
      child: Listener(
        onPointerDown: (_) => _brokenOff = false,
        onPointerCancel: (_) => _brokenOff = true,
        child: LongPressDraggable<String>(
          key: ValueKey('slide-${t.id}'),
          data: t.id,
          maxSimultaneousDrags: 1,
          delay: longPress,
          onDragStarted: () => _started(t.id),
          onDragUpdate: (d) => _slideTo(d.globalPosition, t.id),
          onDragEnd: (_) => _ended(t.id),
          childWhenDragging: Opacity(opacity: .4, child: card),
          feedback: _Lifted(gap: _gap, slot: slot, plan: plan, sky: sky, width: width, theme: Theme.of(context)),
          child: card,
        ),
      ),
    );
  }

  /// The rows of the day, grouped by the parts of the day.
  List<({DayPart part, List<int> rows})> _stretches(DayParts parts) {
    final result = <({DayPart part, List<int> rows})>[];
    for (final (i, e) in plan.timeline.indexed) {
      // Free time belongs to what comes after it.
      final at = e.free ? plan.timeline[i + 1] : e, part = parts.partAt(math.max(at.from, plan.start));
      if (result.isEmpty || result.last.part != part) result.add((part: part, rows: []));
      result.last.rows.add(i);
    }
    return result;
  }
}

/// Where the task being slid would go.
class _Mark extends StatelessWidget {
  const _Mark({required this.gap, required this.row, required this.sky, required this.below});
  final ValueNotifier<int?> gap;
  final int row;
  final Sky sky;

  /// Under the last row instead of above this one.
  final bool below;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    right: 0,
    top: below ? null : -7,
    bottom: below ? 1 : null,
    child: IgnorePointer(
      child: ValueListenableBuilder(
        valueListenable: gap,
        builder: (_, at, _) => at != row
            ? const SizedBox()
            : Container(
                key: const ValueKey('slide-mark'),
                height: 6,
                decoration: BoxDecoration(color: sky.onSky, borderRadius: BorderRadius.circular(3)),
              ),
      ),
    ),
  );
}

/// The card under the finger. It shows the times it would get.
class _Lifted extends StatelessWidget {
  const _Lifted({required this.gap, required this.slot, required this.plan, required this.sky, required this.width, required this.theme});
  final ValueNotifier<int?> gap;
  final Slot slot;
  final DayPlan plan;
  final Sky sky;
  final double width;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Theme(
    data: theme,
    child: SkyScope(
      sky: sky,
      child: SizedBox(
        width: width,
        child: Material(
          color: Colors.transparent,
          elevation: 10,
          shadowColor: sky.deep,
          borderRadius: BorderRadius.circular(26),
          child: ValueListenableBuilder(
            valueListenable: gap,
            builder: (_, to, _) {
              final after = to == null ? null : plan.slide(slot.task.id, to)?.after;
              return _TaskCard(
                slot: after?.slotOf(slot.task) ?? slot,
                plan: after ?? plan,
                sky: sky,
                width: width,
                lifted: slot.to - slot.from,
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _Stretch extends StatelessWidget {
  const _Stretch({required this.title, required this.sky, required this.rows});
  final String title;
  final Sky sky;
  final List<Widget Function(double width)> rows;

  @override
  Widget build(BuildContext context) => Container(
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
              child: Text(title, style: anek(22, weight: 750, width: 112, color: sky.onSky, height: 1.1)),
            ),
          ),
          for (final row in rows) row(box.maxWidth),
        ],
      ),
    ),
  );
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
  const _TaskCard({required this.slot, required this.plan, required this.sky, required this.width, this.lifted});
  final Slot slot;
  final DayPlan plan;
  final Sky sky;
  final double width;

  /// Its length while it is being slid. The copy under the finger has no keys of its own.
  final int? lifted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = slot.task, current = plan.isNow(slot), room = width - 122;
    final times = clockRange(slot.from, slot.to);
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
        child: Press(
          key: lifted == null ? ValueKey('plan-${t.id}') : null,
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
                    key: lifted == null ? ValueKey('plan-tick-${t.id}') : null,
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
  const _BusyCard({required this.busy, required this.sky, required this.width});
  final Busy busy;
  final Sky sky;
  final double width;

  @override
  Widget build(BuildContext context) {
    final b = busy, room = width - 76, times = clockRange(b.from, b.to);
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

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show DelayedMultiDragGestureRecognizer, MultiDragGestureRecognizer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/day_plan.dart';
import '../rules/plan.dart';
import 'questions.dart';
import 'task_editor.dart';
import 'task_sheet.dart';

/// A heading over one half of the Time page.
class PaneTitle extends StatelessWidget {
  const PaneTitle({super.key, required this.title, required this.below, this.trailing});
  final String title, below;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: anek(28, weight: 700, width: 112, color: s.ink, height: 1.05)),
                ),
                const SizedBox(height: 3),
                Text(below, style: anek(16, color: s.soft)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// The day's tasks, to put in order by dragging. Finished ones come last.
class TasksPane extends ConsumerStatefulWidget {
  const TasksPane({super.key, required this.plan, this.above = const [], this.withAdd = false});
  final DayPlan plan;

  /// Scrolls away with the tasks.
  final List<Widget> above;

  /// On a phone the buttons at the top have no room for this one.
  final bool withAdd;

  @override
  ConsumerState<TasksPane> createState() => _TasksPaneState();
}

class _TasksPaneState extends ConsumerState<TasksPane> {
  /// The order just dragged, until it comes back from storage.
  List<String>? _dragged;

  Future<void> _drag(String id, int to) async {
    final plan = widget.plan;
    final done = await rearrange(context, ref, plan, ({move = const {}, keep = const {}}) => plan.drag(id, to, move: move, keep: keep));
    if (!done && mounted) setState(() => _dragged = null);
  }

  @override
  Widget build(BuildContext context) {
    final sky = SkyScope.of(context), plan = widget.plan;
    var open = [
      for (final t in plan.tasks)
        if (!t.done) t,
    ];
    final done = [
      for (final t in plan.tasks)
        if (t.done) t,
    ];
    if (_dragged case final order?) {
      final byId = {for (final t in open) t.id: t};
      if (listEquals(order, [for (final t in open) t.id]) || !setEquals(order.toSet(), byId.keys.toSet())) {
        _dragged = null;
      } else {
        open = [for (final id in order) byId[id]!];
      }
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverList.list(
          children: [
            ...widget.above,
            PaneTitle(
              title: 'Tasks',
              below: plan.tasks.isEmpty
                  ? 'Nothing here yet'
                  : open.isEmpty
                  ? 'All ${done.length == 1 ? 'done' : '${done.length} done'}'
                  : open.length == 1
                  ? '1 to do'
                  : '${open.length} to do. Long press and slide one to change the order',
              trailing: !widget.withAdd
                  ? null
                  : PillButton(
                      key: const ValueKey('add-task'),
                      label: 'Add',
                      icon: Icons.add_rounded,
                      onTap: () => addTask(context, ref, plan.day),
                      fill: sky.action,
                      ink: sky.actionInk,
                    ),
            ),
            if (plan.tasks.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 22),
                child: Text(
                  'Add what needs doing and three guesses of how long it takes. Each task gets its own time in the day.',
                  style: anek(18, color: sky.ink, height: 1.35),
                ),
              ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          sliver: SliverReorderableList(
            itemCount: open.length,
            itemBuilder: (context, i) => _TaskRow(key: ValueKey(open[i].id), task: open[i], plan: plan, index: i),
            proxyDecorator: (child, _, _) => Material(
              color: sky.ground,
              elevation: 8,
              shadowColor: sky.deep,
              borderRadius: BorderRadius.circular(24),
              child: SkyScope(sky: sky, child: child),
            ),
            onReorderItem: (from, to) {
              final ids = [for (final t in open) t.id], id = ids.removeAt(from);
              setState(() => _dragged = [...ids]..insert(to, id));
              _drag(id, to);
            },
          ),
        ),
        if (done.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            sliver: SliverList.list(
              children: [
                if (open.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 4),
                    child: Semantics(
                      header: true,
                      child: Text('Done', style: anek(20, weight: 700, color: sky.ink)),
                    ),
                  ),
                for (final t in done) _TaskRow(key: ValueKey(t.id), task: t, plan: plan),
              ],
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({super.key, required this.task, required this.plan, this.index});
  final Task task;
  final DayPlan plan;

  /// Its place among the open tasks. Finished tasks cannot be dragged.
  final int? index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), t = task, slot = plan.slotOf(t);
    final current = slot != null && plan.isNow(slot), ink = current ? sky.nowInk : sky.ink, soft = current ? sky.nowInk : sky.soft;
    final line = t.done
        ? realLine(t)
        : slot == null
        ? '${doesNotFit(plan)}, ${lengthLabel(t.length)}'
        : current
        ? 'Now, until ${clock(slot.to)}'
        : '${clockRange(slot.from, slot.to)}, ${lengthLabel(t.length)}';
    // A long press anywhere here lifts it too, not only on the handle.
    final words = Row(
      children: [
        EmojiTile(emoji: t.emoji, colour: t.colour),
        const SizedBox(width: 12),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.name,
                  style: wholeWords(context, t.name, anek(20, weight: current ? 700 : 650, color: ink, height: 1.15), box.maxWidth),
                ),
                const SizedBox(height: 2),
                // Keeps a number on the same line as its unit.
                Text(
                  line.replaceAll(RegExp(' (?=min|hr)'), '\u00a0'),
                  style: wholeWords(context, line, anek(16, color: soft), box.maxWidth),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: current ? sky.now : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          key: ValueKey('open-${t.id}'),
          borderRadius: BorderRadius.circular(24),
          onTap: () => openTask(context, t),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(2, 9, 12, 9),
            child: Row(
              children: [
                if (index != null)
                  ReorderableDragStartListener(
                    index: index!,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      child: SizedBox.square(
                        key: ValueKey('drag-${t.id}'),
                        dimension: 48,
                        child: Icon(Icons.drag_indicator_rounded, color: soft, size: 26, semanticLabel: 'Drag to change the order'),
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 12),
                Expanded(
                  child: index == null ? words : _LongPressToDrag(index: index!, child: words),
                ),
                const SizedBox(width: 6),
                TickButton(
                  key: ValueKey('tick-${t.id}'),
                  name: t.name,
                  done: t.done,
                  ring: soft,
                  fill: sky.tick,
                  ink: sky.tickInk,
                  onTap: () => toggleTask(ref, t),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lifts a row of the list after [longPress].
class _LongPressToDrag extends ReorderableDragStartListener {
  const _LongPressToDrag({required super.index, required super.child});
  @override
  MultiDragGestureRecognizer createRecognizer() => DelayedMultiDragGestureRecognizer(debugOwner: this, delay: longPress);
}

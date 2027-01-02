import 'package:flutter/foundation.dart' show listEquals, setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/press.dart';
import '../../app/state.dart' show platformProvider;
import '../../core/day_time.dart' show monthNames, monthOf;
import '../../money/rules/money.dart';
import '../../money/state.dart' show dateProvider;
import '../../money/ui/accounts_form.dart' show DayOfMonthField;
import '../../money/ui/money_form.dart' show Missing;
import '../../theme/sky.dart';
import '../rules/forecast.dart';
import '../rules/goal.dart';
import '../rules/link.dart' show namesOf;
import '../rules/words.dart';
import '../state.dart';
import '../store.dart';
import 'goal_page.dart';

/// The owner's goals, to put in order by dragging. Reached ones come last.
class GoalsList extends ConsumerStatefulWidget {
  const GoalsList({super.key});
  @override
  ConsumerState<GoalsList> createState() => _GoalsListState();
}

class _GoalsListState extends ConsumerState<GoalsList> {
  /// The order just dragged, until it comes back from storage.
  List<String>? _dragged;
  bool _all = false;

  /// Stores the new order. Goals that would come too late in it get the amount they need, as far as that is possible.
  Future<void> _drag(List<String> ids, GoalPlan before) async {
    final root = lasting(context), store = ref.read(goalStore), today = ref.read(dateProvider);
    final rest = [
      for (final s in before.all)
        if (!ids.contains(s.goal.id)) s.goal.id,
    ];
    var changed = const <Goal>[];
    final done = await stored(
      () => store.together(() async {
        await store.order([...ids, ...rest]);
        changed = (await store.plan(today)).mended();
        await store.setAmounts({for (final g in changed) g.id: g.asked});
      }),
    );
    if (!done && mounted) setState(() => _dragged = null);
    if (!root.mounted || done && changed.isEmpty) return;
    if (!done) return say(root, notStored);
    final first = changed.first;
    say(
      root,
      changed.length == 1
          ? '${first.name} needs ${rupees(first.asked)} a month now, to be there in ${monthLabel(first.by!)}.'
          : '${namesOf([for (final g in changed) g.name])} need more each month now, to be there in time.',
      undo: () => _back(store, before),
    );
  }

  static Future<void> _back(GoalStore store, GoalPlan before) => store.together(() async {
    await store.order([for (final s in before.all) s.goal.id]);
    await store.setAmounts({for (final s in before.all) s.goal.id: s.goal.asked});
  });

  @override
  Widget build(BuildContext context) {
    final sky = SkyScope.of(context),
        plan = ref.watch(goalPlanProvider),
        now = ref.watch(forecastProvider),
        alone = ref.watch(aloneProvider);
    if (plan == null || now == null || alone == null) return const SliverToBoxAdapter();
    var open = [
      for (final s in plan.all)
        if (s.reached == null) s,
    ];
    final done = [
      for (final s in plan.all)
        if (s.reached != null) s,
    ]..sort((a, b) => b.reached!.compareTo(a.reached!));
    if (_dragged case final order?) {
      final byId = {for (final s in open) s.goal.id: s};
      if (listEquals(order, [for (final s in open) s.goal.id]) || !setEquals(order.toSet(), byId.keys.toSet())) {
        _dragged = null;
      } else {
        open = [for (final id in order) byId[id]!];
      }
    }
    final next = monthNames[(monthOf(plan.today) + 1) % 12], all = open.fold(0, (sum, s) => sum + s.goal.asked);
    Widget row(Standing s, {int? index}) => _GoalRow(
      key: ValueKey(s.goal.id),
      standing: s,
      track: now.of(s.goal.id),
      alone: alone.of(s.goal.id).reached,
      next: next,
      index: index,
    );
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: PaneTitle(
            title: 'Your goals',
            below: [
              if (open.length > 1 && all > 0) 'Save ${rupees(all)} a month for all of them.',
              open.isEmpty
                  ? 'Nothing left to reach'
                  : open.length == 1
                  ? 'Freed money goes to ${now.of(open.single.goal.id).reached == alone.of(open.single.goal.id).reached ? 'the next one you add' : open.single.goal.name}'
                  : 'Freed money goes to the highest one. Long press and slide to change the order',
            ].join(' '),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          sliver: SliverReorderableList(
            itemCount: open.length,
            itemBuilder: (context, i) => row(open[i], index: i),
            proxyDecorator: (child, _, _) => LiftedRow(sky: sky, child: child),
            onReorderItem: (from, to) {
              final ids = [for (final s in open) s.goal.id], id = ids.removeAt(from);
              final order = [...ids]..insert(to, id);
              setState(() => _dragged = order);
              _drag(order, plan);
            },
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          sliver: SliverList.list(
            children: [
              if (done.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 16, 14, 4),
                  child: Semantics(
                    header: true,
                    child: Text('Reached', style: anek(20, weight: 700, color: sky.ink)),
                  ),
                ),
                for (final s in _all ? done : done.take(3)) row(s),
                if (!_all && done.length > 3)
                  TextButton(
                    key: const ValueKey('all-reached'),
                    onPressed: () => setState(() => _all = true),
                    child: Text('Show all ${done.length}'),
                  ),
              ],
              const _AskDay(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({super.key, required this.standing, required this.track, required this.alone, required this.next, this.index});
  final Standing standing;
  final Track track;

  /// The month it would be reached on its own.
  final int? alone;

  /// The name of the next month.
  final String next;

  /// Its place among the open goals. Reached ones cannot be dragged.
  final int? index;

  @override
  Widget build(BuildContext context) {
    final sky = SkyScope.of(context), s = standing, g = s.goal, open = s.reached == null, date = dateOf(s, track);
    final sooner = track.reached == null || alone == null ? 0 : alone! - track.reached!;
    final wished = g.by, to = track.reached, late_ = open && wished != null && to != null && to > wished, need = open ? needOf(g) : null;
    final far = switch (g) {
      Loan() when open => '${stillOwed(s.amount)} owed${s.pot > 0 ? ', ${savedSoFar(s.pot)} in the RD' : ''}',
      Loan() => rupees(g.whole),
      Saving() => '${savedSoFar(s.there)} of ${rupees(g.target)}',
    };
    final note = late_
        ? '${spanLabel(to - wished)} after your wish, ${monthLabel(wished)}'
        : noDate(s, track) ??
              switch (track.tight) {
                0 when open => 'Nothing is left for it in $next',
                final left? when open => 'Only ${rupees(left)} is left for it in $next',
                _ => open && sooner > 0 ? '${spanLabel(sooner)} sooner, thanks to freed money' : null,
              };
    final problem = late_ || open && (track.reached == null && g is Loan || track.tight != null);
    final words = Row(
      children: [
        EmojiTile(emoji: g.emoji, colour: g.colour, faded: g.closed != null),
        const SizedBox(width: 12),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              Widget line(String text, TextStyle style, {Key? key}) =>
                  Text(text, key: key, style: wholeWords(context, text, style, box.maxWidth));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  line(g.name, anek(20, weight: 650, color: sky.ink, height: 1.15)),
                  line(date, anek(23, weight: 750, width: 106, color: sky.ink, height: 1.2), key: ValueKey('date-${g.id}')),
                  if (need != null) line(need, anek(17, weight: 650, color: sky.ink, height: 1.25), key: ValueKey('need-${g.id}')),
                  if (note != null)
                    line(
                      note,
                      anek(16, weight: problem ? 650 : 500, color: problem ? sky.ink : sky.soft),
                      key: ValueKey('note-${g.id}'),
                    ),
                  if (open) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Progress(s.share)),
                  line(far, anek(16, color: sky.soft)),
                ],
              );
            },
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: Press(
          key: ValueKey('open-${g.id}'),
          borderRadius: BorderRadius.circular(24),
          onTap: () => openGoal(context, g.id),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(2, 9, 14, 9),
            child: Row(
              children: [
                if (index != null)
                  DragHandle(key: ValueKey('drag-${g.id}'), index: index!, colour: sky.soft)
                else
                  const SizedBox(width: 12),
                Expanded(
                  child: index == null ? words : LongPressToDrag(index: index!, child: words),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// When the app asks. It can be pressed to change that.
class _AskDay extends ConsumerWidget {
  const _AskDay();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(goalBookProvider).value;
    if (book?.askDay == null) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key: const ValueKey('goals-ask'),
        onPressed: () => openPanel<void>(context, const _AskPanel()),
        icon: Icon(book!.reminds ? Icons.notifications_active_rounded : Icons.event_repeat_rounded, size: 22),
        label: Text(
          'Asks on the ${nth(book.askDay!)} of each month${book.reminds ? ', with a reminder' : ''}',
          style: anek(17, weight: 650, color: SkyScope.of(context).ink),
        ),
      ),
    );
  }
}

class _AskPanel extends ConsumerStatefulWidget {
  const _AskPanel();
  @override
  ConsumerState<_AskPanel> createState() => _AskPanelState();
}

class _AskPanelState extends ConsumerState<_AskPanel> {
  late final book = ref.read(goalBookProvider).value!;
  late int? day = book.askDay;
  late bool reminds = book.reminds;
  bool _wrong = false, saving = false, _failed = false;

  Future<void> _save() async {
    if (saving || _wrong || day == null) return;
    saving = true;
    final store = ref.read(goalStore);
    final done = await stored(
      () => store.together(() async {
        await store.setDay(day!);
        await store.setReminder(reminds);
      }),
    );
    saving = false;
    if (!mounted) return;
    if (!done) return setState(() => _failed = true);
    if (reminds && !book.reminds) await askForReminders(context, ref);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Panel(
    title: 'Did you save it?',
    problem: _failed ? notStored : null,
    action: 'Save',
    onAction: _save,
    children: [
      Text(
        'Once a month the app asks whether the money went to your goals. The dates follow what you answer.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      const SizedBox(height: 18),
      DayOfMonthField(
        name: 'goals-ask-day',
        label: 'Ask me on day',
        help: 'In a short month it is the last day.',
        value: day,
        last: true,
        onChanged: (v, wrong) => setState(() {
          day = v;
          _wrong = wrong;
        }),
      ),
      if (day == null && !_wrong) const Missing('Write a day from 1 to 31.'),
      const SizedBox(height: 10),
      if (ref.watch(platformProvider).reminders.available)
        SwitchListTile(
          key: const ValueKey('goals-remind'),
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          title: Text('Remind me on that day', style: anek(19, weight: 650, color: SkyScope.of(context).ink)),
          subtitle: const Text('At 9 in the morning, also when the app is closed.'),
          value: reminds,
          onChanged: (v) => setState(() => reminds = v),
        ),
    ],
  );
}

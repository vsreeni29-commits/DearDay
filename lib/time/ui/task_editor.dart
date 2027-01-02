import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/length_field.dart';
import '../../core/day_time.dart';
import '../../core/db/database.dart' show newId;
import '../../theme/sky.dart';
import '../rules/day_plan.dart';
import '../rules/plan.dart';
import '../state.dart';
import 'questions.dart';
import 'task_sheet.dart' show doesNotFit;

/// Opens the form for a new task on [day].
Future<void> addTask(BuildContext context, WidgetRef ref, Day day) =>
    openPanel<void>(context, TaskEditor(day: day, colour: (ref.read(dayPlan(day))?.tasks.length ?? 0) % cardColours.length));

class TaskEditor extends ConsumerStatefulWidget {
  const TaskEditor({super.key, required this.day, this.colour = 0, this.editing});
  final Day day;
  final int colour;

  /// The task being changed, or null for a new one.
  final Task? editing;

  @override
  ConsumerState<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends ConsumerState<TaskEditor> {
  late Day day = widget.day;
  late String name = widget.editing?.name ?? '', emoji = widget.editing?.emoji ?? defaultEmoji;
  late int colour = widget.editing?.colour ?? widget.colour;
  late int? optimistic = widget.editing?.guess.optimistic,
      likely = widget.editing?.guess.likely,
      pessimistic = widget.editing?.guess.pessimistic;
  bool saving = false;

  /// The start that was picked. Until then a new task starts now, or on another day at the first free time.
  int? start;

  String? get _problem => Guess.problem(optimistic, likely, pessimistic);
  Guess? get _guess =>
      _problem != null || optimistic == null || likely == null || pessimistic == null ? null : Guess(optimistic!, likely!, pessimistic!);

  /// The task as it stands in the form.
  Task _task(Guess guess) {
    final t = widget.editing;
    return Task(
      id: t?.id ?? _id,
      day: day,
      name: name.trim(),
      emoji: emoji,
      colour: colour,
      guess: guess,
      at: t?.at,
      done: t?.done ?? false,
      doneAt: t?.doneAt,
      realLength: t?.realLength,
      heldFrom: t?.heldFrom,
      heldLength: t?.heldLength,
    );
  }

  late final _id = newId();

  Future<void> _save() async {
    setState(() => saving = true);
    if (await _store() && mounted) return Navigator.pop(context);
    if (mounted) setState(() => saving = false);
  }

  /// False when the owner went back to the form.
  Future<bool> _store() async {
    final plans = ref.read(planner), old = widget.editing, t = _task(_guess!);
    if (old != null && old.day == day && start == null) {
      await ref.read(timeStore).edit(old, (name: t.name, emoji: emoji, colour: colour, guess: t.guess));
      return true;
    }
    final plan = await plans.read(day), from = start ?? plan.newStart;
    if (!mounted) return false;
    final change = from == null ? plan.place(t, plan.firstFreeFor(t)) : await askPlace(context, plan, t, from);
    if (change == null) return false;
    await plans.save(change, put: [t]);
    return true;
  }

  /// "Now, 9:12 am", "First free time, 9:35 am" or the time that was picked.
  String _starts(DayPlan? plan) {
    final guess = _guess;
    if (start case final from?) return clock(from);
    if (plan == null) return '';
    if (widget.editing case final t? when t.day == day) {
      final slot = plan.slotOf(t);
      return slot == null ? doesNotFit(plan) : clock(slot.from);
    }
    if (plan.newStart case final from?) return from == plan.now ? 'Now, ${clock(from)}' : clock(from);
    final free = guess == null ? null : plan.firstFreeFor(_task(guess));
    return 'First free time${free == null ? '' : ', ${clock(free)}'}';
  }

  @override
  Widget build(BuildContext context) {
    final guess = _guess, add = widget.editing == null, plan = ref.watch(dayPlan(day));
    return Panel(
      title: add ? 'New task' : 'Change task',
      action: add ? 'Add task' : 'Save',
      onAction: name.trim().isEmpty || guess == null || saving ? null : _save,
      children: [
        NameFields(
          name: name,
          emoji: emoji,
          colour: colour,
          hint: 'What needs doing?',
          onChanged: (n, e, c) => setState(() {
            name = n;
            emoji = e;
            colour = c;
          }),
        ),
        const FieldLabel('How many minutes could it take?'),
        LengthField(label: 'Optimistic', help: 'If all goes well', value: optimistic, onChanged: (m) => setState(() => optimistic = m)),
        LengthField(
          label: 'Most likely',
          help: 'On a usual day',
          value: likely,
          from: optimistic ?? 0,
          onChanged: (m) => setState(() => likely = m),
        ),
        LengthField(
          label: 'Pessimistic',
          help: 'If things go wrong',
          value: pessimistic,
          from: likely ?? optimistic ?? 0,
          last: true,
          onChanged: (m) => setState(() => pessimistic = m),
        ),
        _Estimate(guess: guess, problem: _problem),
        const SizedBox(height: 14),
        // A finished task stays where it was.
        if (!(widget.editing?.done ?? false))
          Pair(
            FieldButton(
              key: const ValueKey('task-start'),
              label: 'Starts',
              value: _starts(plan),
              icon: Icons.schedule_rounded,
              onTap: () async {
                if (plan == null) return;
                final shown = start ?? (widget.editing?.day == day ? plan.slotOf(widget.editing!)?.from : null) ?? plan.newStart;
                final t = await pickTime(context, shown ?? plan.start, help: 'Start this task at');
                if (t != null && mounted) setState(() => start = plan.minute(t));
              },
            ),
            FieldButton(
              key: const ValueKey('task-day'),
              label: 'Day',
              value: '${day.weekdayName} ${day.label}',
              icon: Icons.calendar_today_rounded,
              onTap: () async {
                final d = await pickDay(context, day);
                if (d != null && d != day && mounted) {
                  setState(() {
                    day = d;
                    start = null;
                  });
                }
              },
            ),
          ),
      ],
    );
  }
}

/// What the three guesses add up to, or what is still wrong with them.
class _Estimate extends StatelessWidget {
  const _Estimate({required this.guess, required this.problem});
  final Guess? guess;
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), g = guess;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 84),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: g == null ? null : s.gold,
          border: g == null ? Border.all(color: problem == null ? s.soft : Theme.of(context).colorScheme.error, width: 2) : null,
          borderRadius: BorderRadius.circular(24),
        ),
        child: g == null
            ? Text(problem ?? 'Fill in the three times to see the estimate.', style: anek(18, weight: 600, color: s.ink, height: 1.3))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estimate ${lengthLabel(g.estimate)}', style: anek(26, weight: 750, width: 108, color: s.goldInk, height: 1.1)),
                  const SizedBox(height: 3),
                  Text(
                    '(${g.optimistic} + 4 × ${g.likely} + ${g.pessimistic}) ÷ 6${(g.optimistic + 4 * g.likely + g.pessimistic) % 6 == 0 ? '' : ', rounded up'}',
                    style: anek(16, weight: 500, color: s.goldInk),
                  ),
                ],
              ),
      ),
    );
  }
}

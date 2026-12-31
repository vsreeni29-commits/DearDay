import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/amount_field.dart';
import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../core/day_time.dart';
import '../../core/db/database.dart' show newId;
import '../../money/rules/money.dart';
import '../../money/state.dart';
import '../../money/store.dart' show Book;
import '../../money/ui/accounts_form.dart' show DayOfMonthField;
import '../../money/ui/money_form.dart' show Missing;
import '../../theme/sky.dart';
import '../rules/forecast.dart';
import '../rules/goal.dart';
import '../rules/link.dart';
import '../rules/words.dart';
import '../state.dart';
import '../store.dart';
import 'fields.dart';

/// The first colour no goal has yet, so the bands of the picture can be told apart.
int freeColour(Iterable<Goal> goals) {
  final used = [for (final g in goals) g.colour % cardColours.length];
  int count(int c) => used.where((x) => x == c).length;
  return [for (var c = 0; c < cardColours.length; c++) c].reduce((a, b) => count(b) < count(a) ? b : a);
}

/// Something to save for. The first goal also asks on which day of the month the app may ask.
class SavingForm extends ConsumerStatefulWidget {
  const SavingForm({super.key, this.editing});
  final Saving? editing;
  @override
  ConsumerState<SavingForm> createState() => _SavingFormState();
}

class _SavingFormState extends ConsumerState<SavingForm> {
  late final Day today = ref.read(dateProvider);
  late final Book book = ref.read(bookProvider).value ?? const Book();
  late final GoalBook goals = ref.read(goalBookProvider).value ?? const GoalBook();
  late final GoalPlan plan = ref.read(goalPlanProvider) ?? goals.plan(book.entries, book.repeats, book.used, today);
  late final Saving? old = widget.editing;

  /// How it stands now.
  late final Standing? was = old == null ? null : plan.all.where((s) => s.goal.id == old!.id).firstOrNull;
  late final _id = old?.id ?? newId();

  late String name = old?.name ?? '', emoji = old?.emoji ?? '🎯';
  late int colour = old?.colour ?? freeColour(goals.goals);
  late int? target = old?.target, there = was?.there, monthly = old?.monthly, rate = (old?.rate ?? 0) == 0 ? null : old!.rate;

  /// Whether the date is wished for and the amount is worked out.
  late bool byDate = old?.by != null;
  late int? by = old?.by;
  late bool elsewhere = old?.elsewhere ?? false;
  late int? askDay = plan.askDay;
  final _wrong = <String>{};
  final _targetKey = GlobalKey(), _nameKey = GlobalKey(), _planKey = GlobalKey();
  bool _marks = false, saving = false, _failed = false;

  void _set(String what, bool wrong, VoidCallback change) => setState(() {
    change();
    wrong ? _wrong.add(what) : _wrong.remove(what);
  });

  int get _there => there ?? 0;
  bool get _firstGoal => goals.askDay == null;

  /// The goal as the form has it, without its monthly amount.
  Saving _goal(int monthly) => Saving(
    id: _id,
    name: name.trim(),
    emoji: emoji,
    colour: colour,
    from: old?.from ?? today,
    start: old?.start ?? (elsewhere ? _there : 0),
    monthly: monthly,
    rate: elsewhere ? rate ?? 0 : 0,
    closed: old?.closed,
    target: target ?? 0,
    elsewhere: elsewhere,
    by: byDate ? by : null,
  );

  /// The plan with this goal in it, as if it were stored.
  GoalPlan _with(int monthly) {
    final goal = _goal(monthly), before = was;
    if (before == null) {
      return plan.having(standingOf(goal, inside: [if (!elsewhere && _there > 0) (day: today, amount: _there)], today: today));
    }
    final parts = _parts(before);
    return plan.having(before.as(goal, amount: parts.outside, inside: parts.inside));
  }

  /// What is there, by where it is kept, after a correction.
  ({int outside, int inside}) _parts(Standing before) {
    final change = _there - before.there;
    if (elsewhere) {
      final outside = max(0, before.amount + change);
      return (outside: outside, inside: _there - outside);
    }
    final inside = max(0, before.inside + change);
    return (outside: _there - inside, inside: inside);
  }

  /// The amount each month. For a wished date it is worked out, unless nothing that matters for it was changed.
  int? get _monthly {
    if (!byDate) return monthly;
    if (by == null || target == null) return null;
    final o = old, w = was;
    if (o != null && w != null && o.by == by && o.target == target && w.there == _there && o.elsewhere == elsewhere) return o.monthly;
    return _with(0).amountFor(_goal(0), by!);
  }

  String? get _planProblem => byDate
      ? by == null
            ? 'Choose the month you wish for'
            : target != null && _monthly == null
            ? '${monthLabel(by!)} is too close for that amount. Choose a later month.'
            : null
      : monthly == null
      ? 'Write how much you can save each month. 0 is fine if it should wait for freed money.'
      : null;

  Future<void> _save() async {
    if (saving) return;
    final noTarget = (target ?? 0) == 0;
    if (_wrong.isNotEmpty || name.trim().isEmpty || noTarget || _planProblem != null || (_firstGoal && askDay == null)) {
      setState(() => _marks = true);
      final first = name.trim().isEmpty
          ? _nameKey
          : noTarget
          ? _targetKey
          : _planProblem != null
          ? _planKey
          : null;
      if (first != null) {
        await Scrollable.ensureVisible(first.currentContext!, alignment: .1, duration: const Duration(milliseconds: 200));
      }
      return;
    }
    saving = true;
    final amount = _monthly!, before = was, store = ref.read(goalStore);
    var carry = 0;
    if (before != null && old!.elsewhere != elsewhere) {
      final parts = _parts(before), moved = elsewhere ? parts.inside : parts.outside;
      if (moved > 0) {
        final yes = await askChoice(
          context,
          title: 'And the ${rupees(moved)} that are there?',
          body: elsewhere ? 'Until now they were in your bank account.' : 'Until now they were outside your bank account.',
          answers: {true: elsewhere ? 'I moved them out' : 'I moved them back into it', false: 'They stay where they are'},
        );
        if (!mounted) return;
        if (yes == null) {
          saving = false;
          return;
        }
        if (yes) carry = moved;
      }
    }
    final done = await stored(
      () => store.together(() async {
        if (_firstGoal) await store.setDay(askDay!);
        var goal = _goal(amount);
        if (before == null) {
          await store.save(goal);
          if (!elsewhere && _there > 0) await store.put(goal, _there, today);
          return;
        }
        final parts = _parts(before);
        // The interest of the past was earned at the old rate, and what is corrected is right from today on.
        if (parts.outside != before.amount || goal.rate != old!.rate) {
          goal = corrected(goal, parts.outside, paid: paidTo(goal, book.entries), today: today);
        }
        await store.save(goal);
        if (parts.inside != before.inside) await store.setAside(goal, parts.inside - before.inside, today);
        if (carry > 0) await store.carry(goal, carry, today);
      }),
    );
    saving = false;
    if (!mounted) return;
    done ? Navigator.pop(context) : setState(() => _failed = true);
  }

  /// The date, or the amount that a wished date needs.
  Widget _result() {
    final amount = _monthly;
    if (_planProblem != null && byDate && by != null) return Outcome(main: _planProblem!, good: false, problem: true);
    if ((target ?? 0) == 0 || amount == null) {
      return Outcome(main: byDate ? 'The amount for each month will stand here.' : 'The month you reach it will stand here.', good: false);
    }
    final now = _with(amount), reached = now.forecast().of(_id).reached, alone = now.forecast(share: false).of(_id).reached;
    if (byDate) {
      final own = _with(0).amountFor(_goal(0), by!, share: false);
      return Outcome(
        main: '${rupees(amount)} a month',
        more: own == null || own <= amount
            ? 'Then you have it in ${monthLabel(reached ?? by!)}.'
            : 'Together with freed money. Without that it would be ${rupees(own)}.',
      );
    }
    if (reached == null) {
      return const Outcome(main: 'No date yet. It waits for freed money, or until you save something each month.', good: false);
    }
    final sooner = alone == null ? null : alone - reached;
    return Outcome(
      main: monthLabel(reached),
      more: sooner == 0
          ? 'If you save ${rupees(amount)} every month.'
          : sooner == null
          ? 'Thanks to freed money.'
          : '${spanLabel(sooner)} sooner, thanks to freed money.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Panel(
      title: old == null ? 'New saving goal' : 'Change ${old!.name}',
      problem: _failed ? notStored : null,
      action: 'Save',
      onAction: _save,
      children: [
        KeyedSubtree(
          key: _nameKey,
          child: NameFields(
            name: name,
            emoji: emoji,
            colour: colour,
            usual: '🎯',
            hint: 'What do you save for?',
            onChanged: (n, e, c) => setState(() {
              name = n;
              emoji = e;
              colour = c;
            }),
          ),
        ),
        if (_marks && name.trim().isEmpty) const Missing('Give it a name'),
        FieldLabel(key: _targetKey, 'How much do you need?'),
        AmountField(
          name: 'goal-target',
          label: 'Altogether',
          value: target,
          big: true,
          onChanged: (v, wrong) => _set('target', wrong, () => target = v),
        ),
        if (_marks && (target ?? 0) == 0 && !_wrong.contains('target')) const Missing('Write how much you need'),
        const SizedBox(height: 14),
        AmountField(
          name: 'goal-there',
          label: old == null ? 'Saved already' : 'There now',
          value: there == 0 ? null : there,
          onChanged: (v, wrong) => _set('there', wrong, () => there = v),
        ),
        FieldLabel(key: _planKey, 'What do you want to choose?'),
        Pills<bool>(
          options: const {false: 'The amount each month', true: 'The date'},
          value: byDate,
          onChanged: (v) => setState(() {
            // What was worked out so far is a good start for the other way.
            if (!v && byDate) monthly = _monthly ?? monthly;
            byDate = v;
          }),
        ),
        const SizedBox(height: 14),
        if (byDate)
          FieldButton(
            key: const ValueKey('goal-by'),
            label: 'I want to have it in',
            value: by == null ? 'Choose a month' : monthLabel(by!),
            icon: Icons.calendar_month_rounded,
            onTap: () async {
              final next = monthOf(today) + 1, m = await pickMonth(context, month: by ?? monthOf(today) + 12, first: next);
              if (m != null && mounted) setState(() => by = m);
            },
          )
        else
          AmountField(
            key: const ValueKey('monthly-field'),
            name: 'goal-monthly',
            label: 'Each month',
            value: monthly,
            last: !_firstGoal,
            onChanged: (v, wrong) => _set('monthly', wrong, () => monthly = v),
          ),
        if (_marks && _planProblem != null && !(byDate && by != null) && !_wrong.contains('monthly')) Missing(_planProblem!),
        const SizedBox(height: 14),
        _result(),
        const FieldLabel('Where is the money kept?'),
        Pills<bool>(
          options: const {false: 'In my bank account', true: 'Somewhere else'},
          value: elsewhere,
          onChanged: (v) => setState(() => elsewhere = v),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
          child: Text(
            elsewhere
                ? 'Such as a fixed deposit. The available balance goes down when you save, but it is not counted as spending.'
                : 'The available balance stays as it is, and Money says how much of it is set aside.',
            style: text.bodySmall,
          ),
        ),
        if (elsewhere) ...[
          const SizedBox(height: 14),
          RateField(
            label: 'Interest a year',
            help: 'Leave it empty if there is none, or if you are not sure.',
            value: rate,
            onChanged: (v, wrong) => _set('rate', wrong, () => rate = v),
          ),
        ],
        if (_firstGoal) ...[
          const FieldLabel('Once a month the app asks whether you saved'),
          DayOfMonthField(
            name: 'goals-ask-day',
            label: 'Ask me on day',
            help: 'The day after your salary is a good one. It can be changed later.',
            value: askDay,
            last: true,
            onChanged: (v, wrong) => _set('ask', wrong, () => askDay = v),
          ),
          if (_marks && askDay == null && !_wrong.contains('ask')) const Missing('Write a day from 1 to 31.'),
        ],
      ],
    );
  }
}

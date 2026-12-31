import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/amount_field.dart';
import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../core/db/database.dart' show newId;
import '../../money/rules/money.dart';
import '../../money/rules/repeats.dart';
import '../../money/state.dart';
import '../../money/ui/accounts_form.dart' show DayOfMonthField;
import '../../money/ui/money_form.dart' show Missing;
import '../../theme/sky.dart';
import '../rules/forecast.dart';
import '../rules/goal.dart';
import '../rules/link.dart';
import '../rules/words.dart';
import '../state.dart';
import 'fields.dart';

/// The first colour no goal has yet, so the bands of the picture can be told apart.
int freeColour(Iterable<Goal> goals) {
  final used = [for (final g in goals) g.colour % cardColours.length];
  int count(int c) => used.where((x) => x == c).length;
  return [for (var c = 0; c < cardColours.length; c++) c].reduce((a, b) => count(b) < count(a) ? b : a);
}

/// Something to save for: how much, and by which month. The app says how much that is every month. The first goal also asks on which day
/// of the month the app may ask.
class SavingForm extends ConsumerStatefulWidget {
  const SavingForm({super.key, this.editing});
  final Saving? editing;
  @override
  ConsumerState<SavingForm> createState() => _SavingFormState();
}

class _SavingFormState extends ConsumerState<SavingForm> with GoalForm {
  late final Saving? old = widget.editing;

  /// How it stands now.
  late final Standing? was = old == null ? null : plan.all.where((s) => s.goal.id == old!.id).firstOrNull;
  late final _id = old?.id ?? newId();

  late String name = old?.name ?? '', emoji = old?.emoji ?? '🎯';
  late int colour = old?.colour ?? freeColour(goals.goals);
  late int? target = old?.target, there = was?.there, monthly = old?.monthly, rate = (old?.rate ?? 0) == 0 ? null : old!.rate;

  /// What goes to it from the bank account today, when it is new.
  int? bank;

  /// Whether the month is wished for and the amount is worked out.
  late bool byDate = old == null || old!.by != null;
  late int? by = old?.by;

  /// The recurring payments of Money that can belong to it, and the one that does.
  late final List<Repeat> known = toChoose(book.repeats, book.used, goals.goals, loan: false, mine: old?.repeat, today: today);
  late Repeat? payment = known.where((r) => r.id == old?.repeat).firstOrNull;
  late bool elsewhere = old?.elsewhere ?? false;
  late int? askDay = plan.askDay;
  final _wrong = <String>{};
  final _targetKey = GlobalKey(), _nameKey = GlobalKey(), _planKey = GlobalKey(), _thereKey = GlobalKey();
  bool _marks = false, saving = false, _failed = false;

  void _set(String what, bool wrong, VoidCallback change) => setState(() {
    change();
    wrong ? _wrong.add(what) : _wrong.remove(what);
  });

  /// What is there once the form is saved. No more than what is free can come from the bank account.
  int get _there => (there ?? 0) + min(bank ?? 0, freeInBank(ref, aside: _aside) ?? bank ?? 0);

  /// What is set aside in the bank account for all other goals.
  int get _aside => plan.all.where((s) => s.goal.closed == null && s.goal.id != _id).fold(0, (sum, s) => sum + s.inside);
  bool get _tooMuch => (bank ?? 0) > (freeInBank(ref, aside: _aside) ?? bank ?? 0);
  bool get _firstGoal => goals.askDay == null;

  /// The goal as the form has it, with [monthly] to be asked about.
  Saving _goal(int monthly) => Saving(
    id: _id,
    name: name.trim(),
    emoji: emoji,
    colour: colour,
    from: old?.from ?? today,
    start: old?.start ?? (elsewhere ? there ?? 0 : 0),
    monthly: monthly,
    rate: elsewhere ? rate ?? 0 : 0,
    closed: old?.closed,
    target: target ?? 0,
    elsewhere: elsewhere,
    by: byDate ? by : null,
    repeat: payment?.id,
    auto: switch (payment) {
      final r? => (amount: r.amount, day: r.dayOfMonth, until: r.until == null ? null : monthOf(r.until!)),
      null => null,
    },
  );

  /// The plan with this goal in it, as if it were stored.
  GoalPlan _with(int monthly) {
    final goal = _goal(monthly), before = was, next = payment == null ? null : book.next(payment!, today);
    final pays = next == null ? null : monthOf(next.day);
    if (before == null) {
      return plan.having(
        Standing(
          goal,
          amount: elsewhere ? _there : 0,
          inside: elsewhere ? 0 : _there,
          reached: goal.target > 0 && _there >= goal.target ? today : null,
          grows: monthOf(today) + 1,
          pays: pays ?? monthOf(today) + 1,
        ),
      );
    }
    final parts = _parts(before);
    return plan.having(before.as(goal, amount: parts.outside, inside: parts.inside, pays: pays));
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

  /// The amount each month. For a wished month it is worked out, unless nothing that matters for it was changed.
  int? get _monthly {
    if (!byDate) return monthly;
    if (by == null || target == null) return null;
    if (_same && (plan.forecast().of(_id).reached ?? by! + 1) <= by!) return old!.monthly;
    return _with(0).amountFor(_goal(0), by!);
  }

  /// Whether nothing was changed that matters for the amount.
  bool get _same {
    final o = old, w = was;
    return o != null &&
        w != null &&
        o.by == by &&
        o.target == target &&
        w.there == _there &&
        o.elsewhere == elsewhere &&
        o.repeat == payment?.id &&
        o.rate == (elsewhere ? rate ?? 0 : 0);
  }

  String? get _planProblem => byDate
      ? by == null
            ? 'Choose the month you want it in'
            // A goal that is late already can still get another name.
            : target != null && _monthly == null && !_same
            ? 'Not possible'
            : null
      : monthly == null
      ? 'Write how much you can save each month. 0 is fine if it should wait for freed money.'
      : null;

  Future<void> _save() async {
    if (saving) return;
    final noTarget = (target ?? 0) == 0;
    if (_wrong.isNotEmpty || name.trim().isEmpty || noTarget || _planProblem != null || _tooMuch || (_firstGoal && askDay == null)) {
      setState(() => _marks = true);
      final first = name.trim().isEmpty
          ? _nameKey
          : noTarget
          ? _targetKey
          : _planProblem != null
          ? _planKey
          : _tooMuch
          ? _thereKey
          : null;
      if (first != null) {
        await Scrollable.ensureVisible(first.currentContext!, alignment: .1, duration: const Duration(milliseconds: 200));
      }
      return;
    }
    saving = true;
    final amount = _monthly ?? old!.monthly, before = was, store = ref.read(goalStore);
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
        await saveUsual(store);
        var goal = _goal(amount);
        if (before == null) {
          // What went to it by itself today is in the amount already.
          final start = goal.start;
          goal = corrected(goal, start, paid: paidTo(goal, book.entries), today: today);
          await store.save(goal);
          if ((bank ?? 0) > 0) await store.put(goal, bank!, today);
          return;
        }
        final parts = _parts(before);
        // The interest of the past was earned at the old rate, and what is corrected is right from today on.
        if (parts.outside != before.amount || goal.rate != old!.rate || goal.repeat != old!.repeat) {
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

  /// The month, or the amount that a wished month needs.
  Widget _result() {
    final amount = _monthly;
    if ((target ?? 0) == 0 || (byDate ? by == null : amount == null)) {
      return Outcome(main: byDate ? 'The amount for each month will stand here.' : 'The month you reach it will stand here.', good: false);
    }
    if (amount == null) {
      return TooEarly(by: by!, earliest: _with(0).earliest(_goal(0)), onTake: (month) => setState(() => by = month));
    }
    final then = _with(amount), track = then.forecast().of(_id), reached = track.reached, auto = payment?.amount;
    final besides = auto == null ? null : 'Besides the ${rupees(auto)} that goes to it by itself.', room = fits(then, track);
    if (byDate) {
      final own = _with(0).amountFor(_goal(0), by!, share: false);
      return Outcome(
        main: '${rupees(amount)} a month',
        more: [
          ?besides,
          if (own == null)
            'Together with freed money you have it in ${monthLabel(reached ?? by!)}.'
          else if (own > amount)
            'Together with freed money. Without that it would be ${rupees(own)}.'
          else
            'Then you have it in ${monthLabel(reached ?? by!)}.',
          ?room,
        ].join(' '),
      );
    }
    if (reached == null) {
      return const Outcome(main: 'No date yet. It waits for freed money, or until you save something each month.', good: false);
    }
    final alone = then.forecast(share: false).of(_id).reached, sooner = alone == null ? null : alone - reached;
    return Outcome(
      main: monthLabel(reached),
      more: [
        ?besides,
        if (sooner == 0)
          'If you save ${rupees(amount)} every month.'
        else if (sooner == null)
          'Thanks to freed money.'
        else
          '${spanLabel(sooner)} sooner, thanks to freed money.',
        ?room,
      ].join(' '),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(balancesProvider);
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
        ...usualField(_set),
        FieldLabel(key: _planKey, 'How do you want to plan it?'),
        Pills<bool>(
          options: const {true: 'I choose the month', false: 'I choose the amount'},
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
            onChanged: (v, wrong) => _set('monthly', wrong, () => monthly = v),
          ),
        if (_marks && _planProblem != null && !(byDate && by != null) && !_wrong.contains('monthly')) Missing(_planProblem!),
        const SizedBox(height: 14),
        _result(),
        NoSalary(plan),
        const FieldLabel('Where is the money kept?'),
        Pills<bool>(
          options: const {false: 'In my bank account', true: 'Somewhere else'},
          value: elsewhere,
          onChanged: (v) => setState(() {
            elsewhere = v;
            if (!v && old == null) there = null;
          }),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
          child: Text(
            elsewhere
                ? 'Such as an RD or a fixed deposit. The available balance goes down when you save, but it is not counted as spending.'
                : 'The available balance stays as it is, and Money says how much of it is set aside.',
            style: text.bodySmall,
          ),
        ),
        SizedBox(key: _thereKey, height: 24),
        if (old != null || elsewhere) ...[
          AmountField(
            name: 'goal-there',
            label: old == null ? 'There already' : 'There now',
            value: there == 0 ? null : there,
            onChanged: (v, wrong) => _set('there', wrong, () => there = v),
          ),
          const SizedBox(height: 14),
        ],
        if (old == null)
          BankField(
            name: 'goal-bank',
            label: elsewhere ? 'From your bank balance today' : 'Of your bank balance, for this goal',
            aside: _aside,
            value: bank,
            onChanged: (v, wrong) => _set('bank', wrong, () => bank = v),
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
        if (known.isNotEmpty) ...[
          const FieldLabel('Does something in Money go to it already?'),
          PaymentPills(name: 'payment', all: known, none: 'No', value: payment, clear: true, onChanged: (r) => setState(() => payment = r)),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Text(
              'Such as an RD that is paid every month. It counts by itself, and you are only asked about the rest.',
              style: text.bodySmall,
            ),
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

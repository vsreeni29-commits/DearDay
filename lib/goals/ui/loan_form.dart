import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/amount_field.dart';
import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../core/day_time.dart';
import '../../core/db/database.dart' show newId;
import '../../money/rules/categories.dart' show loanCategory;
import '../../money/rules/ledger.dart' show Kind;
import '../../money/rules/money.dart';
import '../../money/rules/repeats.dart';
import '../../money/state.dart';
import '../../money/store.dart' show Book;
import '../../money/ui/accounts_form.dart' show DayOfMonthField;
import '../../money/ui/money_form.dart' show Missing, dateLabel;
import '../rules/forecast.dart';
import '../rules/goal.dart';
import '../rules/link.dart';
import '../rules/words.dart';
import '../state.dart';
import '../store.dart';
import 'fields.dart';
import 'saving_form.dart' show freeColour;

/// A loan and its EMI. The EMI is one that Money has already, or it is set up here once and enters itself there from then on.
class LoanForm extends ConsumerStatefulWidget {
  const LoanForm({super.key, this.editing});
  final Loan? editing;
  @override
  ConsumerState<LoanForm> createState() => _LoanFormState();
}

class _LoanFormState extends ConsumerState<LoanForm> {
  late final Day today = ref.read(dateProvider);
  late final Book book = ref.read(bookProvider).value ?? const Book();
  late final GoalBook goals = ref.read(goalBookProvider).value ?? const GoalBook();
  late final GoalPlan plan = ref.read(goalPlanProvider) ?? goals.plan(book.entries, book.repeats, book.used, today);
  late final Loan? old = widget.editing;
  late final Standing? was = old == null ? null : plan.all.where((s) => s.goal.id == old!.id).firstOrNull;
  late final _id = old?.id ?? newId(), _emiId = newId();

  /// EMIs in Money that belong to no loan yet.
  late final List<Repeat> known = old != null
      ? const []
      : [
          for (final r in book.repeats)
            if (r.category == loanCategory && r.kind == Kind.spent && r.every == 1 && !r.varies)
              if (!ref.read(loanOfEmi).containsKey(r.id) && book.next(r, today) != null) r,
        ];

  /// The EMI in Money. For a new loan the one that was picked.
  late Repeat? emi = old == null ? null : emiOf(old!, book.repeats);

  /// Whether it is clear which EMI is meant.
  late bool _picked = old != null || known.isEmpty;

  late String name = old?.name ?? '', emoji = old?.emoji ?? '🏦';
  late int colour = old?.colour ?? freeColour(goals.goals);
  late int? owed = was?.amount, rate = old?.rate;
  late int? monthly = emi?.amount ?? old?.monthly, extra = (old?.extra ?? 0) == 0 ? null : old!.extra;
  late Day? next = _nextOf(emi);
  late int? askDay = plan.askDay;

  final _wrong = <String>{};
  final _nameKey = GlobalKey(), _owedKey = GlobalKey(), _emiKey = GlobalKey();
  int _fresh = 0;
  bool _marks = false, saving = false, _failed = false;

  Day? _nextOf(Repeat? r) => r == null ? null : book.next(r, today)?.day;

  void _set(String what, bool wrong, VoidCallback change) => setState(() {
    change();
    wrong ? _wrong.add(what) : _wrong.remove(what);
  });

  void _pick(Repeat? r) => setState(() {
    if (r != null && (name.trim().isEmpty || known.any((k) => k.title == name))) {
      name = r.title;
      _fresh++;
    }
    emi = r;
    _picked = true;
    monthly = r?.amount;
    next = _nextOf(r);
  });

  /// Asked about, because it is not paid by itself.
  bool get _asks => goals.askDay == null && (extra ?? 0) > 0;
  bool get _noEmi => !_picked || (monthly ?? 0) == 0 || next == null;

  /// The EMI as Money will have it.
  Repeat _repeat() {
    final e = emi, moved = e == null || next != _nextOf(e);
    return Repeat(
      id: e?.id ?? old?.repeat ?? _emiId,
      title: e?.title ?? name.trim(),
      category: e?.category ?? loanCategory,
      kind: Kind.spent,
      amount: monthly!,
      dayOfMonth: moved ? next!.dayOfMonth : e.dayOfMonth,
      month: moved ? monthOf(next!) : e.month,
      since: moved ? next! : e.since,
      until: moved ? null : e.until,
      last: moved ? null : e.last,
    );
  }

  /// The loan as the form has it. What was paid today is in the amount that is owed already.
  Loan _loan(Repeat r) {
    final o = old, first = next == today && emi == null;
    final rebased = o != null && was != null && (owed != was!.amount || (rate ?? 0) != o.rate);
    // The amount it began with, unless nothing was paid since then and it was only written wrongly.
    final whole = o == null || (was != null && was!.there == 0) ? owed! : max(o.whole, owed!);
    final loan = Loan(
      id: _id,
      name: name.trim(),
      emoji: emoji,
      colour: colour,
      // An EMI that is due today is still to be paid.
      from: o?.from ?? (first ? today.add(-1) : today),
      start: o?.start ?? owed!,
      whole: whole,
      monthly: o?.monthly ?? monthly!,
      extra: extra ?? 0,
      rate: rate ?? 0,
      dueDay: o?.dueDay ?? r.dayOfMonth,
      repeat: r.id,
      closed: o?.closed,
    );
    if (o == null ? first : !rebased) return loan;
    return corrected(loan, owed!, paid: paidTo(loan, book.entries), today: today);
  }

  Standing _standing(Repeat r) {
    final loan = _loan(r).copyWith(monthly: monthly, dueDay: r.dayOfMonth), pays = monthOf(next!);
    if (was case final before?) {
      return Standing(loan, amount: owed!, inside: 0, grows: before.grows, pays: pays, answered: before.answered);
    }
    return Standing(
      loan,
      amount: owed!,
      grows: dayIn(monthOf(today), r.dayOfMonth) > today ? monthOf(today) : monthOf(today) + 1,
      pays: pays,
    );
  }

  Future<void> _save() async {
    if (saving) return;
    final noName = name.trim().isEmpty, noOwed = owed == null || (old == null && owed == 0);
    if (_wrong.isNotEmpty || noName || noOwed || _noEmi || (_asks && askDay == null)) {
      setState(() => _marks = true);
      final first = !_picked || (_noEmi && !noName && !noOwed)
          ? _emiKey
          : noName
          ? _nameKey
          : noOwed
          ? _owedKey
          : null;
      if (first != null) {
        await Scrollable.ensureVisible(first.currentContext!, alignment: .1, duration: const Duration(milliseconds: 200));
      }
      return;
    }
    saving = true;
    final store = ref.read(goalStore), r = _repeat(), loan = _loan(r);
    final done = await stored(
      () => store.together(() async {
        if (_asks) await store.setDay(askDay!);
        await store.save(loan, emi: r);
      }),
    );
    saving = false;
    if (!mounted) return;
    done ? Navigator.pop(context) : setState(() => _failed = true);
  }

  Widget _result() {
    if (owed == null || (monthly ?? 0) == 0 || next == null) {
      return const Outcome(main: 'The month of the last EMI will stand here.', good: false);
    }
    if (owed == 0) return const Outcome(main: 'Nothing is owed any more.', good: false);
    final s = _standing(_repeat()), loan = s.goal as Loan, now = plan.having(s).forecast().of(_id);
    if (now.reached == null) {
      final interest = interestOf(owed!, loan.rate);
      return Outcome(
        main: interest >= loan.each
            ? 'This never ends. The interest is ${rupees(interest)} a month, and ${rupees(loan.each)} does not cover it.'
            : 'This takes more than 50 years.',
        good: false,
        problem: true,
      );
    }
    final alone = plan.having(s).forecast(share: false).of(_id).reached, sooner = alone == null ? 0 : alone - now.reached!;
    return Outcome(
      main: 'Paid back in ${monthLabel(now.reached!)}',
      more: [
        if (now.interest > 0) '${rupees(now.interest)} of interest is still to come.',
        if (sooner > 0) '${spanLabel(sooner)} sooner, thanks to freed money.',
      ].join(' '),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Panel(
      title: old == null ? 'New loan' : 'Change ${old!.name}',
      problem: _failed ? notStored : null,
      action: 'Save',
      onAction: _save,
      children: [
        if (known.isNotEmpty) ...[
          FieldLabel(key: _emiKey, 'Which EMI in Money is it?'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in known)
                PillChoice(
                  key: ValueKey('emi-${r.id}'),
                  label: '${r.title}, ${rupees(r.amount)}',
                  selected: emi?.id == r.id,
                  onTap: () => _pick(r),
                ),
              PillChoice(
                key: const ValueKey('emi-new'),
                label: 'It is not there yet',
                selected: _picked && emi == null,
                onTap: () => _pick(null),
              ),
            ],
          ),
          if (_marks && !_picked) const Missing('Choose one, so that nothing is entered twice'),
          const SizedBox(height: 22),
        ],
        KeyedSubtree(
          key: _nameKey,
          child: NameFields(
            key: ValueKey('loan-name-$_fresh'),
            name: name,
            emoji: emoji,
            colour: colour,
            usual: '🏦',
            hint: 'Which loan is it?',
            autofocus: known.isEmpty && old == null,
            onChanged: (n, e, c) => setState(() {
              name = n;
              emoji = e;
              colour = c;
            }),
          ),
        ),
        if (_marks && name.trim().isEmpty) const Missing('Give it a name'),
        FieldLabel(key: _owedKey, 'How much is owed?'),
        AmountField(
          name: 'loan-owed',
          label: 'Owed now',
          value: owed,
          big: true,
          onChanged: (v, wrong) => _set('owed', wrong, () => owed = v),
        ),
        if (_marks && (owed ?? 0) == 0 && old == null && !_wrong.contains('owed')) const Missing('Write how much is still owed'),
        const SizedBox(height: 14),
        RateField(
          label: 'Interest a year',
          help: 'It stands on the statement of the loan. The app counts it each month on what is still owed.',
          value: rate,
          onChanged: (v, wrong) => _set('rate', wrong, () => rate = v),
        ),
        FieldLabel(key: known.isEmpty ? _emiKey : null, 'EMI'),
        AmountField(
          key: ValueKey('emi-amount-${emi?.id}'),
          name: 'loan-emi',
          label: 'Each month',
          value: monthly,
          onChanged: (v, wrong) => _set('emi', wrong, () => monthly = v),
        ),
        const SizedBox(height: 14),
        FieldButton(
          key: const ValueKey('loan-next'),
          label: 'Next EMI on',
          value: next == null ? 'Choose the day' : dateLabel(next!, today),
          icon: Icons.calendar_today_rounded,
          onTap: () async {
            final d = await pickDay(context, next ?? today, first: today);
            if (d != null && mounted) setState(() => next = d);
          },
        ),
        if (_marks && _picked && _noEmi && !_wrong.contains('emi'))
          Missing((monthly ?? 0) == 0 ? 'Write how much the EMI is' : 'Choose the day of the next EMI'),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text('It enters itself in Money on its day, and stops when the loan has ended.', style: text.bodySmall),
        ),
        const SizedBox(height: 14),
        AmountField(
          name: 'loan-extra',
          label: 'Extra each month, if you like',
          value: extra,
          last: !_asks,
          onChanged: (v, wrong) => _set('extra', wrong, () => extra = v),
        ),
        const SizedBox(height: 14),
        _result(),
        if (_asks) ...[
          const FieldLabel('Once a month the app asks whether you paid the extra'),
          DayOfMonthField(
            name: 'goals-ask-day',
            label: 'Ask me on day',
            help: 'It can be changed later.',
            value: askDay,
            last: true,
            onChanged: (v, wrong) => _set('ask', wrong, () => askDay = v),
          ),
        ],
      ],
    );
  }
}

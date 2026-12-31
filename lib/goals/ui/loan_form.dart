import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/amount_field.dart';
import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../core/day_time.dart';
import '../../core/db/database.dart' show newId;
import '../../money/rules/categories.dart' show loanCategory;
import '../../money/rules/ledger.dart' show Kind, Side;
import '../../money/rules/money.dart';
import '../../money/rules/repeats.dart';
import '../../money/state.dart';
import '../../money/ui/accounts_form.dart' show DayOfMonthField;
import '../../money/ui/money_form.dart' show Missing, dateLabel;
import '../rules/forecast.dart';
import '../rules/goal.dart';
import '../rules/link.dart';
import '../rules/words.dart';
import '../state.dart';
import 'fields.dart';
import 'saving_form.dart' show freeColour;

/// What the owner wants besides the EMIs.
enum _Sooner { no, month, amount }

/// A loan and its EMI, and what closes it sooner. The EMI is one of the recurring payments that Money has already, or it is set up here
/// once and enters itself there from then on.
class LoanForm extends ConsumerStatefulWidget {
  const LoanForm({super.key, this.editing});
  final Loan? editing;
  @override
  ConsumerState<LoanForm> createState() => _LoanFormState();
}

class _LoanFormState extends ConsumerState<LoanForm> with GoalForm {
  late final Loan? old = widget.editing;
  late final Standing? was = old == null ? null : plan.all.where((s) => s.goal.id == old!.id).firstOrNull;
  late final _id = old?.id ?? newId(), _emiId = newId();

  /// The recurring payments of Money that can be its EMI.
  late final List<Repeat> known = toChoose(book.repeats, book.used, goals.goals, loan: true, mine: old?.repeat, today: today);

  /// The EMI in Money. For a new loan the one that was picked.
  late Repeat? emi = old == null ? null : paymentOf(old!, book.repeats);

  /// Whether it is clear which EMI is meant.
  late bool _picked = old != null || known.isEmpty;

  late String name = old?.name ?? '', emoji = old?.emoji ?? '🏦';
  late int colour = old?.colour ?? freeColour(goals.goals);
  late int? owed = was?.amount, rate = old?.rate;
  late int? monthly = emi?.amount ?? old?.monthly, extra = (old?.extra ?? 0) == 0 ? null : old!.extra;

  /// Whether it should be closed sooner than with the EMIs alone, by which month, and how the money gets to it.
  late _Sooner sooner = old?.by != null ? _Sooner.month : (extra == null ? _Sooner.no : _Sooner.amount);
  late int? by = old?.by, potRate = (old?.potRate ?? 0) == 0 ? null : old!.potRate;
  late PayBy way = old?.payBy ?? PayBy.month;

  /// What is paid into it from the bank account today, when it is new.
  int? now;
  late Day? next = _nextOf(emi);
  late int? askDay = plan.askDay;

  final _wrong = <String>{};
  final _nameKey = GlobalKey(), _owedKey = GlobalKey(), _emiKey = GlobalKey(), _soonerKey = GlobalKey(), _nowKey = GlobalKey();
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
  bool get _asks => goals.askDay == null && sooner != _Sooner.no;
  bool get _noEmi => !_picked || (monthly ?? 0) == 0 || next == null;

  /// The EMI as Money will have it.
  Repeat _repeat() {
    final e = emi, moved = e == null || next != _nextOf(e);
    return Repeat(
      id: e?.id ?? old?.repeat ?? _emiId,
      title: e?.title ?? name.trim(),
      category: e?.category ?? loanCategory,
      kind: Kind.spent,
      side: e?.side ?? Side.debit,
      varies: e?.varies ?? false,
      amount: monthly!,
      dayOfMonth: moved ? next!.dayOfMonth : e.dayOfMonth,
      month: moved ? monthOf(next!) : e.month,
      since: moved ? next! : e.since,
      until: moved ? null : e.until,
      last: moved ? null : e.last,
    );
  }

  /// The loan as the form has it, with [extra] on top of the EMI. What was paid today is in the amount that is owed already.
  Loan _loan(Repeat r, {int extra = 0, PayBy way = PayBy.month}) {
    final o = old, first = next == today && emi == null;
    final rebased = o != null && was != null && (owed != was!.amount || (rate ?? 0) != o.rate || r.id != o.repeat);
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
      extra: extra,
      payBy: way,
      potRate: sooner == _Sooner.no ? o?.potRate ?? 0 : potRate ?? 0,
      later: way == o?.payBy ? o?.later : null,
      by: sooner == _Sooner.month ? by : null,
      rate: rate ?? 0,
      dueDay: o?.dueDay ?? r.dayOfMonth,
      repeat: r.id,
      closed: o?.closed,
    );
    if (o == null ? first : !rebased) return loan;
    return corrected(loan, owed!, paid: paidTo(loan, book.entries), today: today);
  }

  /// The plan with this loan in it, as if it were stored. [paid] goes into it today.
  GoalPlan _with(int extra, PayBy way, {int paid = 0}) {
    final r = _repeat(), loan = _loan(r, extra: extra, way: way).copyWith(monthly: monthly, dueDay: r.dayOfMonth), pays = monthOf(next!);
    final amount = max(0, owed! - paid);
    if (was case final before?) return plan.having(before.as(loan, amount: amount, pays: pays));
    return plan.having(
      Standing(
        loan,
        amount: amount,
        reached: amount == 0 ? today : null,
        grows: dayIn(monthOf(today), r.dayOfMonth) > today ? monthOf(today) : monthOf(today) + 1,
        pays: pays,
      ),
    );
  }

  /// What is needed on top of the EMI each month when it goes this [way]. For a wished month it is worked out, unless nothing that
  /// matters for it was changed. Null when that is not possible.
  int? _extra(PayBy way, {bool share = true}) {
    if (sooner == _Sooner.no) return 0;
    if (sooner == _Sooner.amount) return extra ?? 0;
    if (by == null) return null;
    return _found.putIfAbsent((way, share), () {
      if (share && _same(way) && (plan.forecast().of(_id).reached ?? by! + 1) <= by!) return old!.extra;
      final base = _with(0, way, paid: _now);
      return base.amountFor(base.all.firstWhere((s) => s.goal.id == _id).goal, by!, share: share);
    });
  }

  /// What [_extra] found since the form was last drawn. Nothing changes without drawing it again, and working it out takes a while for a
  /// long loan.
  final _found = <(PayBy, bool), int?>{};

  /// Whether nothing was changed that matters for the amount.
  bool _same(PayBy way) {
    final o = old, e = emi;
    if (o == null || e == null) return false;
    final loan = o.by == by && o.payBy == way && was?.amount == owed && o.rate == (rate ?? 0) && o.potRate == (potRate ?? 0);
    return loan && e.id == o.repeat && e.amount == monthly && _nextOf(e) == next;
  }

  int get _aside => plan.all.where((s) => s.goal.closed == null).fold(0, (sum, s) => sum + s.inside);
  bool get _tooMuch => (now ?? 0) > (freeInBank(ref, aside: _aside) ?? now ?? 0) || (owed != null && (now ?? 0) > owed!);

  /// What can really be paid in today: no more than what is free and what is owed.
  int get _now => min(now ?? 0, min(freeInBank(ref, aside: _aside) ?? now ?? 0, owed ?? 0));
  String? get _soonerProblem => switch (sooner) {
    _Sooner.no => null,
    _Sooner.month when by == null => 'Choose the month it should be closed in',
    // A loan that is late already can still get another name.
    _Sooner.month when _ready && _extra(way) == null && !_same(way) => 'Not possible',
    _Sooner.amount when (extra ?? 0) == 0 && !_wrong.contains('extra') => 'Write how much you can pay on top',
    _ => null,
  };

  /// Whether everything is there that the results need.
  bool get _ready => (owed ?? 0) > 0 && (monthly ?? 0) > 0 && next != null;

  Future<void> _save() async {
    if (saving) return;
    final noName = name.trim().isEmpty, noOwed = owed == null || (old == null && owed == 0);
    if (_wrong.isNotEmpty || noName || noOwed || _noEmi || _soonerProblem != null || _tooMuch || (_asks && askDay == null)) {
      setState(() => _marks = true);
      final first = !_picked || (_noEmi && !noName && !noOwed)
          ? _emiKey
          : noName
          ? _nameKey
          : noOwed
          ? _owedKey
          : _soonerProblem != null
          ? _soonerKey
          : _tooMuch
          ? _nowKey
          : null;
      if (first != null) {
        await Scrollable.ensureVisible(first.currentContext!, alignment: .1, duration: const Duration(milliseconds: 200));
      }
      return;
    }
    saving = true;
    final store = ref.read(goalStore), r = _repeat(), loan = _loan(r, extra: owed == 0 ? 0 : _extra(way) ?? old?.extra ?? 0, way: way);
    final done = await stored(
      () => store.together(() async {
        if (_asks) await store.setDay(askDay!);
        await saveUsual(store);
        await store.save(loan, emi: r);
        if ((now ?? 0) > 0) await store.put(loan, now!, today);
      }),
    );
    saving = false;
    if (!mounted) return;
    done ? Navigator.pop(context) : setState(() => _failed = true);
  }

  /// When the loan ends if nothing but its EMIs is paid.
  Widget _alone() {
    if (owed == null || !_ready && owed != 0) {
      return const Outcome(name: 'alone', main: 'The month of the last EMI will stand here.', good: false);
    }
    if (owed == 0) return const Outcome(name: 'alone', main: 'Nothing is owed any more.', good: false);
    final track = _track(0, PayBy.month);
    if (track.reached == null) {
      final interest = interestOf(owed!, rate ?? 0);
      return Outcome(
        name: 'alone',
        main: interest >= monthly!
            ? 'This never ends. The interest is ${rupees(interest)} a month, and ${rupees(monthly!)} does not cover it.'
            : 'With the EMIs alone this takes more than 50 years.',
        good: false,
        problem: true,
      );
    }
    return Outcome(
      name: 'alone',
      main: 'With the EMIs alone: ${monthLabel(track.reached!)}',
      more: track.interest > 0 ? '${about(track.interest)} of interest is still to come.' : null,
      good: sooner == _Sooner.no && _now == 0,
    );
  }

  Track _track(int extra, PayBy way, {int paid = 0, bool share = false}) => _with(extra, way, paid: paid).forecast(share: share).of(_id);

  /// "₹12,000 less interest"
  static String? _less(Track alone, Track then) =>
      alone.reached == null || alone.interest <= then.interest ? null : '${about(alone.interest - then.interest)} less interest';

  /// The three ways in which the money on top of the EMI can get to the loan.
  List<Widget> _ways() {
    final alone = _track(0, PayBy.month);
    Widget tile(PayBy to, String title) {
      final extra = _extra(to), then = extra == null || extra == 0 ? null : _track(extra, to, paid: _now, share: true);
      final lumps = then?.lumps ?? const <Lump>[];
      final more = [
        if (to == PayBy.year && lumps.length > 1)
          'It goes into the loan every ${monthNames[lumps.first.month % 12]}, about ${about(lumps.first.amount)} the first time.'
        else if (lumps.isNotEmpty)
          'It goes into the loan in ${monthLabel(lumps.last.month)}, about ${about(lumps.last.amount)}.',
        if (then != null)
          if (_less(alone, then) case final less?) '$less.',
        if ((then?.earned ?? 0) > 0) 'The RD earns ${about(then!.earned)}.',
      ];
      return WayTile(
        name: 'way-${to.name}',
        key: ValueKey('way-${to.name}'),
        title: title,
        main: sooner == _Sooner.month
            ? extra == null
                  ? 'Not possible by then'
                  : extra == 0
                  ? 'Nothing on top'
                  : '${rupees(extra)} a month'
            : then == null
            ? 'No date yet'
            : then.reached == null
            ? 'Never'
            : 'Closed in ${monthLabel(then.reached!)}',
        more: more.isEmpty ? null : more.join(' '),
        selected: way == to,
        onTap: () => setState(() => way = to),
      );
    }

    return [
      const FieldLabel('How does it get to the loan?'),
      tile(PayBy.month, 'Every month, straight into the loan'),
      tile(PayBy.year, 'Into an RD, and into the loan once a year'),
      tile(PayBy.end, 'Into an RD, until it covers the rest of the loan'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          'Ask your bank whether it charges something for paying in early. The app does not know that.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
      const SizedBox(height: 14),
    ];
  }

  /// What the wish comes to, together with money that gets free. Null when it is nothing but the EMIs.
  Widget? _result() {
    if (!_ready) return null;
    if (sooner == _Sooner.month && by == null) return const Outcome(main: 'The amount for each month will stand here.', good: false);
    final extra = _extra(way);
    if (extra == null) {
      final base = _with(0, way, paid: _now), goal = base.all.firstWhere((s) => s.goal.id == _id).goal;
      return TooEarly(by: by!, earliest: base.earliest(goal), onTake: (month) => setState(() => by = month));
    }
    final then = _with(extra, way, paid: _now), track = then.forecast().of(_id), alone = _track(0, PayBy.month);
    final own = sooner == _Sooner.month ? _extra(way, share: false) : null;
    final gained = alone.reached == null || track.reached == null ? 0 : alone.reached! - track.reached!;
    if (extra == 0 && _now == 0 && gained == 0) {
      return sooner == _Sooner.month ? Outcome(main: 'The EMIs are enough', more: 'It is closed in ${monthLabel(track.reached!)}.') : null;
    }
    if (track.reached == null) {
      return extra == 0 && _now == 0 ? null : const Outcome(main: 'That is not enough to close it.', good: false, problem: true);
    }
    final less = _less(alone, track), month = 'Closed in ${monthLabel(track.reached!)}', free = extra == 0 ? null : fits(then, track);
    final first = sooner != _Sooner.month
        ? month
        : extra > 0
        ? '${rupees(extra)} a month on top of the EMI'
        : 'Nothing on top is needed';
    final thanks = extra == 0 && _now == 0 ? ', thanks to freed money' : '';
    return Outcome(
      main: first,
      more: [
        if (first != month) '$month${gained > 0 ? ', ${spanLabel(gained)} sooner$thanks' : ''}${less == null ? '' : ', with $less'}.',
        if (first == month && gained > 0) '${spanLabel(gained)} sooner$thanks${less == null ? '' : ', with $less'}.',
        if (own != null && own > extra) 'Without freed money it would be ${rupees(own)}.',
        ?free,
      ].join(' '),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(balancesProvider);
    _found.clear();
    final text = Theme.of(context).textTheme;
    return Panel(
      title: old == null ? 'New loan' : 'Change ${old!.name}',
      problem: _failed ? notStored : null,
      action: 'Save',
      onAction: _save,
      children: [
        if (known.isNotEmpty) ...[
          FieldLabel(key: _emiKey, 'Which recurring payment of Money is its EMI?'),
          PaymentPills(name: 'emi', all: known, none: 'It is not there yet', value: emi, clear: _picked, onChanged: _pick),
          if (_marks && !_picked) const Missing('Choose one, so that nothing is counted twice'),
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
        _alone(),
        if (owed != 0) ...[
          FieldLabel(key: _soonerKey, 'Do you want to close it sooner?'),
          Pills<_Sooner>(
            options: const {_Sooner.no: 'No, EMIs only', _Sooner.month: 'By a month I choose', _Sooner.amount: 'With an amount I choose'},
            value: sooner,
            onChanged: (v) => setState(() {
              // What was worked out so far is a good start for the other way.
              if (v == _Sooner.amount && sooner == _Sooner.month && _ready) extra = _extra(way) ?? extra;
              sooner = v;
            }),
          ),
          if (sooner == _Sooner.month) ...[
            const SizedBox(height: 14),
            FieldButton(
              key: const ValueKey('goal-by'),
              label: 'I want it closed in',
              value: by == null ? 'Choose a month' : monthLabel(by!),
              icon: Icons.calendar_month_rounded,
              onTap: () async {
                final first = monthOf(today) + 1, m = await pickMonth(context, month: by ?? first + 11, first: first);
                if (m != null && mounted) setState(() => by = m);
              },
            ),
          ],
          if (sooner == _Sooner.amount) ...[
            const SizedBox(height: 14),
            AmountField(
              name: 'loan-extra',
              label: 'On top of the EMI each month',
              value: extra,
              onChanged: (v, wrong) => _set('extra', wrong, () => extra = v),
            ),
          ],
          if (_marks && _soonerProblem != null && _soonerProblem != 'Not possible') Missing(_soonerProblem!),
          if (sooner != _Sooner.no) ...[
            ...usualField(_set),
            const SizedBox(height: 14),
            RateField(
              name: 'pot-rate',
              label: 'Interest an RD would earn, a year',
              help: 'Only for the two ways with an RD. Leave it empty if you are not sure.',
              value: potRate,
              onChanged: (v, wrong) => _set('pot-rate', wrong, () => potRate = v),
            ),
            if (_ready && (sooner == _Sooner.month ? by != null && PayBy.values.any((w) => _extra(w) != 0) : (extra ?? 0) > 0)) ..._ways(),
          ],
          if (old == null) ...[
            SizedBox(key: _nowKey, height: 24),
            BankField(
              name: 'loan-now',
              label: 'Pay in today from your bank balance, if you like',
              aside: _aside,
              value: now,
              onChanged: (v, wrong) => _set('now', wrong, () => now = v),
            ),
            if (owed != null && (now ?? 0) > owed!) Missing('Only ${rupees(owed!)} is owed.'),
          ],
          if (_result() case final result?) ...[const SizedBox(height: 14), result, NoSalary(plan)],
        ],
        if (_asks) ...[
          const FieldLabel('Once a month the app asks whether you did it'),
          DayOfMonthField(
            name: 'goals-ask-day',
            label: 'Ask me on day',
            help: 'The day after your salary is a good one. It can be changed later.',
            value: askDay,
            last: true,
            onChanged: (v, wrong) => _set('ask', wrong, () => askDay = v),
          ),
        ],
      ],
    );
  }
}

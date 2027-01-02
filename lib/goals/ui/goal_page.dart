import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/amount_field.dart';
import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/press.dart';
import '../../core/day_time.dart';
import '../../money/rules/ledger.dart';
import '../../money/rules/money.dart';
import '../../money/state.dart';
import '../../money/ui/money_form.dart' show MoneyForm, dateLabel;
import '../../theme/sky.dart';
import '../rules/forecast.dart';
import '../rules/goal.dart';
import '../rules/link.dart';
import '../rules/words.dart';
import '../state.dart';
import '../store.dart';
import 'answers.dart';
import 'fields.dart';
import 'loan_form.dart';
import 'saving_form.dart';

Future<void> openGoal(BuildContext context, String id) => openPanel<void>(context, GoalPage(id));

void changeGoal(BuildContext context, Goal goal) => openPanel<void>(context, switch (goal) {
  final Saving g => SavingForm(editing: g),
  final Loan g => LoanForm(editing: g),
});

/// How far a goal is, as a bar.
class Progress extends StatelessWidget {
  const Progress(this.share, {super.key, this.height = 12});
  final double share, height;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Semantics(
      label: '${(share * 100).floor()} percent',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: s.soft.withValues(alpha: .28)),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                // The first rupee can be seen too.
                widthFactor: share == 0 ? 0 : share.clamp(.015, 1),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: s.tick, borderRadius: BorderRadius.circular(height / 2)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The date of a goal in a few words.
String dateOf(Standing s, Track track) => switch (s) {
  Standing(reached: final day?) =>
    '${s.goal.closed != null && s.left > 0
        ? 'Put away'
        : s.goal is Loan
        ? 'Paid back'
        : 'Reached'} in ${monthLabel(monthOf(day))}',
  _ when track.reached != null => monthLabel(track.reached!),
  _ => s.goal is Loan ? 'Never' : 'No date yet',
};

/// What a goal asks for each month, in a few words.
String? needOf(Goal g) => switch (g) {
  Saving(auto: null, monthly: 0) => null,
  Saving(auto: null) => 'Save ${rupees(g.monthly)} a month',
  Saving(monthly: 0) => '${rupees(g.each)} a month goes by itself',
  Saving(:final auto) => 'Save ${rupees(g.monthly)} a month, and ${rupees(auto!.amount)} goes by itself',
  Loan(extra: 0) => 'EMI ${rupees(g.monthly)}',
  Loan(payBy: PayBy.month) => 'EMI ${rupees(g.monthly)}, and ${rupees(g.extra)} a month on top',
  Loan() => 'EMI ${rupees(g.monthly)}, and ${rupees(g.extra)} a month into an RD',
};

/// Why there is no date.
String? noDate(Standing s, Track track) {
  if (s.reached != null || track.reached != null) return null;
  final g = s.goal;
  if (g is Saving) return g.each == 0 ? 'It waits for freed money.' : 'It takes more than 50 years.';
  final interest = interestOf(s.amount, g.rate);
  return interest >= g.each
      ? 'The interest is ${rupees(interest)} a month. ${rupees(g.each)} does not cover it.'
      : 'It takes more than 50 years.';
}

/// Everything about one goal.
class GoalPage extends ConsumerStatefulWidget {
  const GoalPage(this.id, {super.key});
  final String id;
  @override
  ConsumerState<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends ConsumerState<GoalPage> {
  int? _more;
  bool _all = false, _busy = false;

  /// Nothing is pressed twice while it is being stored.
  Future<void> _once(Future<void> Function() work) async {
    if (_busy) return;
    _busy = true;
    try {
      await work();
    } finally {
      _busy = false;
    }
  }

  Future<void> _store(Future<void> Function() work, {String? told}) => _once(() async {
    final root = lasting(context), ok = await stored(work);
    if (root.mounted && (!ok || told != null)) say(root, ok ? told! : notStored);
  });

  Future<void> _delete(Standing s, GoalPlan plan) => _once(() async {
    final root = lasting(context), store = ref.read(goalStore), g = s.goal;
    final sure = await askChoice(
      context,
      title: 'Delete ${g.name}?',
      body: [
        if (g is Loan) 'What was paid stays in Money, and so does its EMI.',
        if (g is Saving && g.auto != null) 'The payment in Money that goes to it goes on.',
        if (g is Saving && s.inside > 0) '${rupees(s.inside)} is not set aside any more.',
        if (g is Saving && g.elsewhere) 'What was entered in Money stays there.',
        if (s.reached != null && g.each > 0 && plan.all.any((x) => x.reached == null))
          'Its ${rupees(g.each)} a month does not go to other goals any more.',
        'This cannot be undone.',
      ].join(' '),
      answers: const {true: 'Delete it'},
    );
    if (sure != true || !mounted) return;
    final ok = await stored(() => store.remove(g.id));
    if (!root.mounted) return;
    if (!ok) return say(root, notStored);
    if (mounted) Navigator.pop(context);
    say(root, '${g.name} is deleted.');
  });

  /// The money was used, or it is back in the bank account.
  Future<void> _close(Standing s) => _once(() async {
    final root = lasting(context), store = ref.read(goalStore), today = ref.read(dateProvider), g = s.goal;
    var back = 0;
    if (s.amount > 0) {
      final came = await askChoice(
        context,
        title: 'Where did ${rupees(s.amount)} go?',
        body: 'It was kept outside your bank account.',
        answers: const {false: 'I spent it from there', true: 'It is back in my bank account'},
      );
      if (came == null || !mounted) return;
      if (came) back = s.amount;
    }
    Written? done;
    final ok = await stored(() async => done = await store.close(g, today, back: back));
    if (!root.mounted) return;
    if (!ok) return say(root, notStored);
    if (mounted) Navigator.pop(context);
    say(root, '${g.name} is put away. Well done!', undo: () => store.reopen(done!));
  });

  @override
  Widget build(BuildContext context) {
    final plan = ref.watch(goalPlanProvider), now = ref.watch(forecastProvider), alone = ref.watch(aloneProvider);
    final s = plan?.all.where((s) => s.goal.id == widget.id).firstOrNull;
    if (plan == null || now == null || s == null) return const Panel(title: 'Goal', children: []);
    final sky = SkyScope.of(context), text = Theme.of(context).textTheme, g = s.goal, track = now.of(g.id), today = plan.today;
    final book = ref.watch(bookProvider).value!, payment = paymentOf(g, book.repeats), open = s.reached == null;
    final heir = plan.all.where((x) => x.goal.id == track.next).firstOrNull?.goal.name;
    final byItself = alone?.of(g.id).reached, sooner = track.reached == null || byItself == null ? 0 : byItself - track.reached!;
    final away = track.reached == null ? 0 : track.reached! - monthOf(today);
    Widget fact(String label, String value, {String? key}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Wrap(
        spacing: 14,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Text(label, style: anek(18, color: sky.soft, height: 1.25)),
          Text(
            value,
            key: key == null ? null : ValueKey(key),
            style: anek(18, weight: 650, color: sky.ink, height: 1.25),
          ),
        ],
      ),
    );
    final wished = g.by, late_ = open && wished != null && (track.reached ?? wished + 1) > wished;
    final needed = late_ ? plan.amountFor(g, wished) : null, earliest = late_ && needed == null ? plan.earliest(g) : null;
    final last = g is Loan && open ? lastEmi(s, today: today) : null, on = g is Loan ? ' on top of the EMI' : '';
    return Panel(
      title: g.name,
      trailing: IconButton(
        key: const ValueKey('goal-change'),
        onPressed: () => changeGoal(context, g),
        icon: const Icon(Icons.edit_rounded, size: 26),
        tooltip: 'Change',
      ),
      children: [
        Row(
          children: [
            EmojiTile(emoji: g.emoji, colour: g.colour, size: 66),
            const SizedBox(width: 16),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateOf(s, track),
                      key: const ValueKey('goal-date'),
                      style: wholeWords(
                        context,
                        dateOf(s, track),
                        anek(30, weight: 750, width: 110, color: sky.ink, height: 1.1),
                        box.maxWidth,
                      ),
                    ),
                    if (open)
                      Text(
                        noDate(s, track) ?? (away == 0 ? 'This month' : 'In ${spanLabel(away)}'),
                        style: anek(18, color: sky.soft, height: 1.3),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Progress(s.share, height: 16),
        const SizedBox(height: 8),
        Text(
          switch (g) {
            Loan() => '${rupees(s.amount)} is owed, of ${rupees(g.whole)}',
            Saving() => '${rupees(s.there)} of ${rupees(g.target)}',
          },
          key: const ValueKey('goal-far'),
          style: anek(20, weight: 650, color: sky.ink, height: 1.25),
        ),
        const SizedBox(height: 12),
        if (g is Loan && open && payment == null)
          _warning(
            text: 'Its EMI is not in Money any more, so nothing is paid by itself.',
            buttons: {'Put it back': () => _store(() => ref.read(goalStore).save(g, emi: emiFor(g, today)))},
          ),
        if (late_)
          _warning(
            text: [
              track.reached == null ? 'It has no date now.' : '${spanLabel(track.reached! - wished)} later than you wished.',
              if (needed != null)
                'With ${rupees(needed)} a month$on it is still ${monthLabel(wished)}.'
              else ...[
                '${monthLabel(wished)} is not possible with what is left.',
                if (earliest != null) 'The earliest is ${monthLabel(earliest)}.',
              ],
            ].join(' '),
            buttons: {
              if (needed != null)
                'Take that': () =>
                    _store(() => ref.read(goalStore).save(g.asking(needed)), told: '${g.name}: ${rupees(needed)} a month$on from now on.'),
              'Another date': () => changeGoal(context, g),
            },
          ),
        if (!open && g is Saving && g.closed == null)
          _warning(
            text: 'Once you used the money, put the goal away. Then it is not set aside any more.',
            buttons: {'I used it': () => _close(s)},
          ),
        if (!open && payment != null && g is Saving && g.auto != null)
          _warning(
            text:
                '${rupees(payment.amount)} a month still goes to it from Money (${payment.title}). End that, and the next goal can have it.',
            buttons: {'End it': () => _store(() => ref.read(goalStore).stopPayment(g, today), told: '${payment.title} has ended.')},
          ),
        switch (g) {
          Loan() => fact('EMI', '${rupees(g.monthly)} on the ${nth(g.dueDay)}'),
          Saving() => fact('Each month', rupees(g.monthly)),
        },
        if (g is Saving && g.auto != null)
          fact('By itself, ${payment?.title ?? ''}', '${rupees(g.auto!.amount)} on the ${nth(g.auto!.day)}'),
        if (g is Loan && g.extra > 0) fact(g.payBy == PayBy.month ? 'On top each month' : 'Into an RD each month', rupees(g.extra)),
        if (s.pot > 0) fact('In the RD', '${rupees(s.pot)} since ${monthLabel(s.potFrom!)}'),
        if (g is Loan && open && track.lumps.isNotEmpty)
          fact('Into the loan', 'About ${about(track.lumps.first.amount)} in ${monthLabel(track.lumps.first.month)}'),
        if (g is Loan && g.payBy != PayBy.month && g.potRate > 0) fact('Interest on the RD', '${plainRate(g.potRate)}%'),
        if (g is Saving) fact('Kept', g.elsewhere ? 'Outside your bank account' : 'In your bank account'),
        if (g.rate > 0) fact('Interest a year', '${plainRate(g.rate)}%'),
        if (open && track.reached != null && track.interest > 0)
          fact(g is Loan ? 'Interest still to pay' : 'Interest until then', about(track.interest), key: 'goal-interest'),
        if (wished != null) fact('You wished for', monthLabel(wished)),
        if (sooner > 0) fact('Thanks to freed money', '${spanLabel(sooner)} sooner', key: 'goal-sooner'),
        if (last != null && track.reached != monthOf(last.day))
          fact('With the EMIs alone', monthLabel(monthOf(last.day)), key: 'goal-alone'),
        if (last != null && track.reached == monthOf(last.day)) fact('Last EMI', '${rupees(last.amount)} on ${dateLabel(last.day, today)}'),
        if (heir != null && g.each > 0) fact('Afterwards', '${rupees(g.each)} a month goes to $heir', key: 'goal-heir'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if (g is Loan && s.amount > 0)
              FilledButton.icon(
                key: const ValueKey('goal-extra'),
                onPressed: () => putMoney(context, ref, s),
                icon: const Icon(Icons.add_rounded),
                label: const Text('I paid extra'),
              ),
            if (g is Saving && g.closed == null) ...[
              FilledButton.icon(
                key: const ValueKey('goal-add'),
                onPressed: () => putMoney(context, ref, s),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add money'),
              ),
              if (s.there > 0)
                OutlinedButton.icon(
                  key: const ValueKey('goal-out'),
                  onPressed: () => putMoney(context, ref, s, out: true),
                  icon: const Icon(Icons.remove_rounded),
                  label: const Text('Take out'),
                ),
            ],
          ],
        ),
        if (open) ..._whatIf(plan, now, s, track),
        ..._history(s, book.entries, text),
        const SizedBox(height: 18),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('goal-delete'),
            onPressed: () => _delete(s, plan),
            icon: Icon(Icons.delete_rounded, color: Theme.of(context).colorScheme.error),
            label: Text('Delete', style: anek(18, weight: 700, color: Theme.of(context).colorScheme.error)),
          ),
        ),
      ],
    );
  }

  /// Something about this goal that asks for a decision.
  Widget _warning({required String text, required Map<String, VoidCallback> buttons}) =>
      Offer(text: text, buttons: buttons, margin: const EdgeInsets.only(bottom: 10));

  /// Round amounts that would be felt but are not out of reach.
  static List<int> _steps(int each) {
    const nice = [500, 1000, 2000, 5000, 10000, 20000, 50000, 100000, 200000, 500000];
    final first = nice.indexWhere((n) => n * 100 >= each * .07).clamp(0, nice.length - 3);
    return [for (final n in nice.sublist(first, first + 3)) n * 100];
  }

  List<Widget> _whatIf(GoalPlan plan, Forecast now, Standing s, Track track) {
    final g = s.goal, more = _more ?? 0, steps = _steps(g.each);
    final other = switch (g) {
      final Saving x => x.copyWith(monthly: x.monthly + more),
      final Loan x => x.copyWith(extra: x.extra + more),
    };
    final then = plan.trying(other).forecast(), to = then.of(g.id), from = track.reached;
    final gained = to.reached == null || from == null ? 0 : from - to.reached!;
    // Everything else may come sooner too.
    final others = [
      for (final x in plan.all)
        if (x.goal.id != g.id && x.reached == null)
          if ((now.of(x.goal.id).reached, then.of(x.goal.id).reached) case (final a?, final b?) when a > b)
            '${x.goal.name} ${spanLabel(a - b)}',
    ];
    return [
      const FieldLabel('What if I add a little more each month?'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final n in steps)
            PillChoice(
              key: ValueKey('more-${n ~/ 100}'),
              label: '+ ${rupees(n)}',
              selected: _more == n,
              onTap: () => setState(() => _more = _more == n ? null : n),
            ),
        ],
      ),
      const SizedBox(height: 22),
      AmountField(name: 'more-other', label: 'Or another amount', value: _more, last: true, onChanged: (v, _) => setState(() => _more = v)),
      if (more > 0) ...[
        const SizedBox(height: 14),
        Outcome(
          good: to.reached != null,
          main: to.reached == null ? 'Still no date.' : monthLabel(to.reached!),
          more: to.reached == null
              ? null
              : [
                  if (from == null)
                    'Now it has a date.'
                  else if (gained > 0)
                    '${spanLabel(gained)} sooner.'
                  else
                    'That is still the same month.',
                  if (g is Loan && from != null && track.interest > to.interest) '${about(track.interest - to.interest)} less interest.',
                  if (others.isNotEmpty) 'Sooner too: ${namesOf(others)}.',
                ].join(' '),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const ValueKey('more-take'),
          onPressed: () => _store(
            () async {
              final store = ref.read(goalStore);
              await store.together(() async {
                // An extra is asked about, so there has to be a day for it.
                if (ref.read(goalBookProvider).value?.askDay == null) await store.setDay(plan.askDay);
                await store.save(other);
              });
              if (mounted) setState(() => _more = null);
            },
            told: '${g.name}: ${rupees(other is Loan ? other.extra : other.monthly)}${other is Loan ? ' extra' : ''} a month from now on.',
          ),
          child: Text('Add ${rupees(more)} every month from now on'),
        ),
      ],
    ];
  }

  List<Widget> _history(Standing s, List<Entry> entries, TextTheme text) {
    final sky = SkyScope.of(context), g = s.goal, today = ref.read(dateProvider);
    final moves = ref.watch(goalBookProvider).value?.moves[g.id] ?? const <Move>[];
    final lines = <({Day day, String what, int amount, String key, VoidCallback open})>[
      for (final e in entries)
        if (e.goal == g.id || (repeatOf(g) != null && e.repeat == repeatOf(g)))
          (
            day: e.day,
            what: switch (e.kind) {
              _ when e.goal == null => g is Loan ? 'EMI' : 'By itself',
              Kind.taken => g is Loan ? 'Back from the RD' : 'Taken out',
              Kind.saved => g is Loan ? 'Into the RD' : 'Saved',
              _ => 'Extra',
            },
            amount: e.kind == Kind.taken ? -e.amount : e.amount,
            key: 'paid-${e.id}',
            open: () => openPanel<void>(context, MoneyForm.change(e)),
          ),
      for (final m in moves)
        (day: m.day, what: m.amount < 0 ? 'Taken out' : 'Set aside', amount: m.amount, key: 'move-${m.id}', open: () => _changeMove(g, m)),
    ]..sort((a, b) => b.day.compareTo(a.day));
    if (lines.isEmpty) return const [];
    final shown = _all ? lines : lines.take(6);
    return [
      const FieldLabel('What went to it so far'),
      for (final l in shown)
        Press(
          key: ValueKey(l.key),
          onTap: l.open,
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Wrap(
                spacing: 14,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('${dateLabel(l.day, today)}, ${l.what}', style: anek(18, color: sky.ink, height: 1.25)),
                  Text('${l.amount < 0 ? '−' : ''}${rupees(l.amount.abs())}', style: anek(18, weight: 700, color: sky.ink, height: 1.25)),
                ],
              ),
            ),
          ),
        ),
      if (g.from > (lines.last.day) && g is Loan)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
          child: Text('What was paid before ${dateLabel(g.from, today)} is in the amount that was owed then.', style: text.bodySmall),
        ),
      if (!_all && lines.length > 6)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            key: const ValueKey('goal-all'),
            onPressed: () => setState(() => _all = true),
            child: Text('Show all ${lines.length}'),
          ),
        ),
    ];
  }

  Future<void> _changeMove(Goal g, Move m) {
    final store = ref.read(goalStore);
    return openPanel<void>(
      context,
      AmountPanel(
        title: m.amount < 0 ? 'Taken out' : 'Set aside',
        label: 'Amount',
        amount: m.amount.abs(),
        day: m.day,
        save: (amount, day) => store.changeMove(Move(m.id, day, m.amount < 0 ? -amount : amount)),
        remove: () => store.removeMove(m.id),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/amount_field.dart';
import '../../app/controls.dart';
import '../../core/day_time.dart';
import '../../money/rules/money.dart';
import '../../money/state.dart' show dateProvider;
import '../../money/ui/money_form.dart' show Missing;
import '../rules/forecast.dart';
import '../rules/goal.dart';
import '../rules/link.dart' show namesOf;
import '../rules/words.dart';
import '../state.dart';
import '../store.dart';
import 'fields.dart';

/// What became of the date of a goal: "Car stays on November 2029."
String effect(GoalPlan before, GoalPlan after, String id) {
  final goal = after.all.where((s) => s.goal.id == id).firstOrNull, was = before.all.where((s) => s.goal.id == id).firstOrNull;
  if (goal == null) return 'Saved.';
  final name = goal.goal.name, then = after.forecast();
  if (goal.reached != null && was?.reached == null) {
    final next = then.of(id).next, each = goal.goal.each;
    final heir = after.all.where((s) => s.goal.id == next).firstOrNull?.goal.name;
    return '🎉 $name is ${goal.goal is Loan ? 'paid back' : 'reached'}.${heir == null || each == 0 ? '' : ' ${rupees(each)} a month goes on to $heir.'}';
  }
  final to = then.of(id).reached, from = was == null ? null : before.forecast().of(id).reached;
  if (to == null) return 'Saved. $name has no date yet.';
  if (from == null || from == to) return 'Saved. $name ${from == null ? 'comes in' : 'stays on'} ${monthLabel(to)}.';
  return 'Saved. $name moves to ${monthLabel(to)}, ${spanLabel((to - from).abs())} ${to < from ? 'sooner' : 'later'}.';
}

/// Does [work], and says what became of [id], with a way back.
Future<void> doAndTell(BuildContext context, WidgetRef ref, String id, Future<Written?> Function(GoalStore store) work) async {
  final root = lasting(context), store = ref.read(goalStore), today = ref.read(dateProvider), before = ref.read(goalPlanProvider);
  Written? done;
  GoalPlan? after;
  final ok = await stored(() async {
    done = await work(store);
    after = await store.plan(today);
  });
  if (!root.mounted) return;
  if (!ok) return say(root, notStored);
  if (done == null || before == null) return;
  say(root, effect(before, after!, id), undo: () => store.takeBack(done!));
}

/// The same for a form that asked for the amount and stored it already.
Future<void> _tell(BuildContext root, GoalStore store, GoalPlan before, Day today, Written? done) async {
  if (done == null) return;
  final after = await store.plan(today);
  if (root.mounted) say(root, effect(before, after, done.goal), undo: () => store.takeBack(done));
}

/// "Did you save ₹12,500 for Car?"
String question(Ask ask, Day today) {
  final when = ask.month == monthOf(today) ? '' : ' in ${monthNames[ask.month % 12]}', g = ask.goal;
  final ask_ = switch (g) {
    Loan(payBy: PayBy.month) => 'Did you pay ${rupees(ask.amount)} extra on ${g.name}$when?',
    Loan() => 'Did you put ${rupees(ask.amount)} into the RD for ${g.name}$when?',
    Saving() => 'Did you save ${rupees(ask.amount)} for ${g.name}$when?',
  };
  return ask.free > 0
      ? '$ask_ ${ask.free == ask.amount ? 'All' : rupees(ask.free)} of it is freed money.'
      : ask.free < 0
      ? '$ask_ That is all it still needs.'
      : ask_;
}

/// "The RD for Home loan is over, with ₹60,000 in it. Did you pay that into the loan?"
String payInQuestion(PayIn due) => due.amount == 0
    ? '${due.goal.name} is paid back, and ${rupees(due.pot)} is still in its RD. Is that back in your bank account?'
    : due.amount < due.pot
    ? 'The RD for ${due.goal.name} has ${rupees(due.pot)}. ${rupees(due.amount)} of that closes the loan. Did you pay it?'
    : 'The RD for ${due.goal.name} is over, with ${rupees(due.pot)} in it. Did you pay that into the loan?';

/// What waits for an answer. Only the oldest month is shown, because the later ones depend on it.
class Questions extends ConsumerWidget {
  const Questions({super.key});

  Future<void> _all(BuildContext context, WidgetRef ref, List<Ask> asks) async {
    final root = lasting(context), store = ref.read(goalStore), askDay = ref.read(goalPlanProvider)!.askDay;
    var done = const <Written>[];
    final ok = await stored(() async => done = await store.answerAll(asks, askDay: askDay));
    if (!root.mounted) return;
    if (!ok) return say(root, notStored);
    if (done.isEmpty) return;
    final names = {for (final w in done) asks.firstWhere((a) => a.goal.id == w.goal).goal.name};
    say(root, 'Saved for ${namesOf(names)}.', undo: () => store.takeAllBack(done));
  }

  Future<void> _other(BuildContext context, WidgetRef ref, Ask ask) async {
    final root = lasting(context), store = ref.read(goalStore), plan = ref.read(goalPlanProvider)!, today = ref.read(dateProvider);
    Written? done;
    final saved = await openPanel<bool>(
      context,
      AmountPanel(
        title: ask.goal.name,
        note: 'How much was it ${ask.month == monthOf(today) ? 'this month' : 'in ${monthLabel(ask.month)}'}?',
        label: 'Amount',
        amount: ask.amount,
        save: (amount, _) async => done = await store.answer(ask, amount, askDay: plan.askDay),
      ),
    );
    if (saved == true && root.mounted) await _tell(root, store, plan, today, done);
  }

  /// Other amounts than the app worked out, because the bank gave a little more or less.
  Future<void> _otherPayIn(BuildContext context, WidgetRef ref, PayIn due) async {
    final root = lasting(context), store = ref.read(goalStore), plan = ref.read(goalPlanProvider)!, today = ref.read(dateProvider);
    Written? done;
    final saved = await openPanel<bool>(
      context,
      _PayInPanel(
        due,
        save: (back, amount) async => done = await store.payIn(due, back: back, amount: amount),
      ),
    );
    if (saved == true && root.mounted) await _tell(root, store, plan, today, done);
  }

  /// The same question comes again next month.
  Future<void> _wait(BuildContext context, WidgetRef ref, PayIn due) async {
    final root = lasting(context), store = ref.read(goalStore), next = monthOf(ref.read(dateProvider)) + 1;
    final ok = await stored(() => store.wait(due.goal.id, next));
    if (!root.mounted) return;
    if (!ok) return say(root, notStored);
    say(root, 'The app asks again in ${monthNames[next % 12]}.', undo: () => store.wait(due.goal.id, due.goal.later));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asks = ref.watch(asksProvider), payIns = ref.watch(payInsProvider), today = ref.watch(dateProvider);
    if (asks.isEmpty && payIns.isEmpty) return const SizedBox.shrink();
    final month = asks.firstOrNull?.month, askDay = ref.watch(goalPlanProvider)!.askDay;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final due in payIns)
            Offer(
              key: ValueKey('payin-${due.goal.id}'),
              text: '${due.goal.emoji} ${payInQuestion(due)}',
              buttons: {
                'Yes': () => doAndTell(context, ref, due.goal.id, (s) => s.payIn(due, back: due.pot, amount: due.amount)),
                'Other amounts': () => _otherPayIn(context, ref, due),
                'Not yet': () => _wait(context, ref, due),
              },
            ),
          if (asks.length > 1)
            Offer(
              key: const ValueKey('ask-all'),
              text: month == asks.last.month
                  ? '${asks.length} questions about ${monthLabel(month!)}.'
                  : '${asks.length} questions, from ${monthLabel(month!)} on.',
              buttons: {'Yes to all of them': () => _all(context, ref, asks)},
            ),
          for (final ask in asks.where((a) => a.month == month))
            Offer(
              key: ValueKey('ask-${ask.goal.id}-${ask.month}'),
              text: '${ask.goal.emoji} ${question(ask, today)}',
              buttons: {
                'Yes': () => doAndTell(context, ref, ask.goal.id, (s) => s.answer(ask, ask.amount, askDay: askDay)),
                'Another amount': () => _other(context, ref, ask),
                'No': () => doAndTell(context, ref, ask.goal.id, (s) => s.answer(ask, 0, askDay: askDay)),
              },
            ),
        ],
      ),
    );
  }
}

/// Asks what came back from the RD of a loan, and how much of it went into the loan.
class _PayInPanel extends StatefulWidget {
  const _PayInPanel(this.due, {required this.save});
  final PayIn due;
  final Future<void> Function(int back, int amount) save;
  @override
  State<_PayInPanel> createState() => _PayInPanelState();
}

class _PayInPanelState extends State<_PayInPanel> {
  late int? back = widget.due.pot, paid = widget.due.amount;
  final _wrong = <String>{};
  bool _marks = false, saving = false, _failed = false;

  bool get _none => (back ?? 0) == 0;
  bool get _tooMuch => (paid ?? 0) > (back ?? 0);

  Future<void> _save() async {
    if (saving) return;
    if (_wrong.isNotEmpty || _none || _tooMuch) return setState(() => _marks = true);
    saving = true;
    final done = await stored(() => widget.save(back!, paid ?? 0));
    saving = false;
    if (!mounted) return;
    done ? Navigator.pop(context, true) : setState(() => _failed = true);
  }

  void _set(String what, bool wrong, VoidCallback change) => setState(() {
    change();
    wrong ? _wrong.add(what) : _wrong.remove(what);
  });

  @override
  Widget build(BuildContext context) => Panel(
    title: 'The RD for ${widget.due.goal.name}',
    problem: _failed ? notStored : null,
    action: 'Save',
    onAction: _save,
    children: [
      AmountField(
        name: 'back-amount',
        label: 'Came back from the RD',
        value: back,
        big: true,
        onChanged: (v, wrong) => _set('back', wrong, () => back = v),
      ),
      if (_marks && _none && !_wrong.contains('back')) const Missing('Write how much it was.'),
      const SizedBox(height: 14),
      AmountField(
        name: 'paid-amount',
        label: 'Paid into the loan',
        value: paid,
        last: true,
        onChanged: (v, wrong) => _set('paid', wrong, () => paid = v),
      ),
      if (_tooMuch && !_none) const Missing('That is more than came back.'),
      const SizedBox(height: 10),
      Text('Both are entered in Money. The rest stays in your bank account.', style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

/// Adds money to a goal, takes some out, or enters something that was paid on a loan besides its EMI.
Future<void> putMoney(BuildContext context, WidgetRef ref, Standing s, {bool out = false}) async {
  final root = lasting(context),
      store = ref.read(goalStore),
      plan = ref.read(goalPlanProvider)!,
      today = ref.read(dateProvider),
      g = s.goal;
  // Taken out from where the money is, also when it was kept elsewhere before.
  final there = g is Saving && g.elsewhere ? s.amount : s.inside;
  Written? done;
  final saved = await openPanel<bool>(
    context,
    AmountPanel(
      title: g is Loan
          ? 'Paid extra'
          : out
          ? 'Take out'
          : 'Add money',
      note: g is Loan
          ? 'Besides the EMI. It enters itself in Money, paid from your bank account.'
          : g is Saving && g.elsewhere
          ? out
                ? 'It comes back to your bank account.'
                : 'It goes from your bank account to where you keep it.'
          : out
          ? 'It stays in your bank account, but is not set aside any more.'
          : 'It stays in your bank account and is set aside for ${g.name}.',
      label: 'Amount',
      day: today,
      first: g.from < today ? g.from : today,
      most: out ? there : (g is Loan ? s.amount : null),
      tooMuch: out ? 'Only ${rupees(there)} is there.' : 'Only ${rupees(s.amount)} is owed.',
      save: (amount, day) async => done = await store.put(g, out ? -amount : amount, day),
    ),
  );
  if (saved == true && root.mounted) await _tell(root, store, plan, today, done);
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../core/day_time.dart';
import '../../money/rules/money.dart';
import '../../money/state.dart' show dateProvider;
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
  final ask_ = g is Loan
      ? 'Did you pay ${rupees(ask.amount)} extra on ${g.name}$when?'
      : 'Did you save ${rupees(ask.amount)} for ${g.name}$when?';
  return ask.free > 0
      ? '$ask_ ${ask.free == ask.amount ? 'All' : rupees(ask.free)} of it is freed money.'
      : ask.free < 0
      ? '$ask_ That is all it still needs.'
      : ask_;
}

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asks = ref.watch(asksProvider), today = ref.watch(dateProvider);
    if (asks.isEmpty) return const SizedBox.shrink();
    final month = asks.first.month, askDay = ref.watch(goalPlanProvider)!.askDay;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (asks.length > 1)
            Offer(
              key: const ValueKey('ask-all'),
              text: month == asks.last.month
                  ? '${asks.length} questions about ${monthLabel(month)}.'
                  : '${asks.length} questions, from ${monthLabel(month)} on.',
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

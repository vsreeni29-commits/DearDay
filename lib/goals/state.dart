import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/state.dart';
import '../money/state.dart';
import 'rules/forecast.dart';
import 'rules/goal.dart';
import 'rules/link.dart';
import 'rules/room.dart';
import 'store.dart';

final goalStore = Provider((ref) => GoalStore(ref.watch(platformProvider).db));
final goalBookProvider = StreamProvider<GoalBook>((ref) => ref.watch(goalStore).watch());

/// Where every goal stands today. Null until everything is read.
final goalPlanProvider = Provider<GoalPlan?>((ref) {
  final goals = ref.watch(goalBookProvider).value, book = ref.watch(bookProvider).value;
  return goals == null || book == null ? null : goals.plan(book, ref.watch(dateProvider));
});
final forecastProvider = Provider<Forecast?>((ref) => ref.watch(goalPlanProvider)?.forecast());

/// The same if nothing that gets free went to another goal.
final aloneProvider = Provider<Forecast?>((ref) => ref.watch(goalPlanProvider)?.forecast(share: false));
final asksProvider = Provider<List<Ask>>((ref) => ref.watch(goalPlanProvider)?.asks ?? const []);

/// The RDs that are over and wait to be paid into their loans.
final payInsProvider = Provider<List<PayIn>>((ref) => ref.watch(goalPlanProvider)?.payIns ?? const []);

/// Whether anything waits for an answer.
final goalsAskProvider = Provider<bool>((ref) => ref.watch(asksProvider).isNotEmpty || ref.watch(payInsProvider).isNotEmpty);

/// What life costs in a month besides everything that repeats, and where that number is from.
final everydayProvider = Provider<Everyday?>((ref) {
  final goals = ref.watch(goalBookProvider).value, book = ref.watch(bookProvider).value;
  return goals == null || book == null ? null : goals.everyday(book, ref.watch(dateProvider));
});

/// Keeps loans and their EMIs in Money in step. It runs when the app opens, comes back on screen or something changes.
/// Never in the background.
final goalKeeper = Provider<void>((ref) {
  final goals = ref.watch(goalBookProvider).value, plan = ref.watch(goalPlanProvider), book = ref.watch(bookProvider).value;
  if (goals == null || plan == null || book == null) return;
  final all = upkeep(goals.goals, plan, entries: book.entries, repeats: book.repeats, used: book.used);
  if (all.loans.isEmpty && all.repeats.isEmpty) return;
  ref.read(goalStore).keep(plan.today).then((_) {}, onError: (Object e) => debugPrint('Goals and Money could not be kept in step: $e'));
});

/// How much of what is in the bank account is set aside for goals. Money shows it.
final setAsideProvider = Provider<int>((ref) {
  final all = ref.watch(goalPlanProvider)?.all ?? const <Standing>[];
  return all.where((s) => s.goal.closed == null).fold(0, (sum, s) => sum + s.inside);
});

/// The goal that a recurring payment of Money belongs to, by the number of the payment.
final goalOfPayment = Provider<Map<String, Goal>>(
  (ref) => {for (final g in ref.watch(goalBookProvider).value?.goals ?? const <Goal>[]) ?repeatOf(g): g},
);

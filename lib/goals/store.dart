import 'package:drift/drift.dart';

import '../core/day_time.dart';
import '../core/db/database.dart';
import '../core/settings.dart';
import '../money/rules/ledger.dart';
import '../money/rules/repeats.dart';
import '../money/store.dart';
import 'rules/forecast.dart';
import 'rules/goal.dart';
import 'rules/link.dart';

/// Money set aside inside the bank account, or taken back.
class Move {
  const Move(this.id, this.day, this.amount);
  final String id;
  final Day day;
  final int amount;
}

/// Everything Goals keeps, read at one moment.
class GoalBook {
  const GoalBook({
    this.goals = const [],
    this.moves = const {},
    this.answered = const {},
    this.promised = const {},
    this.askDay,
    this.reminds = false,
  });

  /// In the owner's order.
  final List<Goal> goals;

  /// The newest first.
  final Map<String, List<Move>> moves;
  final Map<String, Set<int>> answered;
  final Map<int, int> promised;

  /// The day of the month the owner wants to be asked. Null until it was chosen.
  final int? askDay;
  final bool reminds;

  GoalPlan plan(Iterable<Entry> entries, Iterable<Repeat> repeats, Map<String, Set<int>> used, Day today) => planOf(
    goals: goals,
    moves: {
      for (final MapEntry(:key, :value) in moves.entries) key: [for (final m in value) (day: m.day, amount: m.amount)],
    },
    answered: answered,
    promised: promised,
    askDay: askDay ?? usualDay(repeats),
    entries: entries,
    repeats: repeats,
    used: used,
    today: today,
  );
}

/// The payday, where Money knows it. Otherwise the first of the month.
int usualDay(Iterable<Repeat> repeats) {
  final pay = [
    for (final r in repeats)
      if (r.kind == Kind.income && r.every == 1) r,
  ]..sort((a, b) => b.amount.compareTo(a.amount));
  return pay.firstOrNull?.dayOfMonth ?? 1;
}

/// What was written, so that it can be taken back.
typedef Written = ({String goal, int? month, String? entry, String? move});

/// The only code that touches the tables for goals. What concerns the bank account goes through [MoneyStore].
class GoalStore {
  GoalStore(this.db);
  final AppDatabase db;
  late final _settings = SettingsStore(db);
  late final _money = MoneyStore(db);

  static const _askDay = 'goals_ask_day', _reminds = 'goals_reminder';

  Stream<GoalBook> watch() => db.onChange({db.goals, db.goalMoves, db.goalMonths, db.settings}).asyncMap((_) => read());

  Future<GoalBook> read() => db.transaction(() async {
    final values = await _settings.read();
    final rows = await (db.select(db.goals)..orderBy([(t) => OrderingTerm.asc(t.position), (t) => OrderingTerm.asc(t.rowId)])).get();
    final moves = <String, List<Move>>{}, answered = <String, Set<int>>{}, promised = <int, int>{};
    for (final r in await (db.select(db.goalMoves)..orderBy([(t) => OrderingTerm.desc(t.day), (t) => OrderingTerm.desc(t.rowId)])).get()) {
      (moves[r.goalId] ??= []).add(Move(r.id, Day(r.day), r.amount));
    }
    for (final r in await db.select(db.goalMonths).get()) {
      (answered[r.goalId] ??= {}).add(r.period);
      promised[r.period] = (promised[r.period] ?? 0) + r.free;
    }
    return GoalBook(
      goals: [for (final r in rows) _goal(r)],
      moves: moves,
      answered: answered,
      promised: promised,
      askDay: int.tryParse(values[_askDay] ?? ''),
      reminds: values[_reminds] == '1',
    );
  });

  /// Where every goal stands, read afresh together with what Money knows.
  Future<GoalPlan> plan(Day today) => db.transaction(() async {
    final goals = await read(), book = await _money.read();
    return goals.plan(book.entries, book.repeats, book.used, today);
  });

  /// Several changes that belong together. Either all of them are stored or none.
  Future<void> together(Future<void> Function() work) => db.transaction(work);

  static Goal _goal(GoalRow r) {
    final from = Day(r.fromDay), closed = r.closed == null ? null : Day(r.closed!);
    return r.kind == 'loan'
        ? Loan(
            id: r.id,
            name: r.name,
            emoji: r.emoji,
            colour: r.colour,
            from: from,
            start: r.start,
            whole: r.whole,
            rate: r.rate,
            monthly: r.monthly,
            extra: r.extra,
            dueDay: r.dueDay ?? 1,
            repeat: r.repeat,
            closed: closed,
          )
        : Saving(
            id: r.id,
            name: r.name,
            emoji: r.emoji,
            colour: r.colour,
            from: from,
            start: r.start,
            target: r.whole,
            rate: r.rate,
            monthly: r.monthly,
            elsewhere: r.elsewhere,
            by: r.wished,
            closed: closed,
          );
  }

  static GoalsCompanion _row(Goal g) => GoalsCompanion(
    id: Value(g.id),
    name: Value(g.name),
    emoji: Value(g.emoji),
    colour: Value(g.colour),
    kind: Value(g is Loan ? 'loan' : 'saving'),
    fromDay: Value(g.from.number),
    start: Value(g.start),
    whole: Value(switch (g) {
      final Loan l => l.whole,
      final Saving s => s.target,
    }),
    rate: Value(g.rate),
    monthly: Value(g.monthly),
    extra: Value(g is Loan ? g.extra : 0),
    wished: Value(g is Saving ? g.by : null),
    elsewhere: Value(g is Saving && g.elsewhere),
    dueDay: Value(g is Loan ? g.dueDay : null),
    repeat: Value(g is Loan ? g.repeat : null),
    closed: Value(g.closed?.number),
  );

  /// Adds [goal] at the end of the list, or changes the one with its number. [emi] is written into Money with it.
  Future<void> save(Goal goal, {Repeat? emi}) => db.transaction(() async {
    if (emi != null) await _money.saveRepeat(emi);
    final found = await (db.update(
      db.goals,
    )..where((t) => t.id.equals(goal.id))).write(_row(goal).copyWith(updatedAt: Value(DateTime.now())));
    if (found > 0) return;
    final last = await db.customSelect('SELECT max(position) AS p FROM goals').getSingle();
    await db.into(db.goals).insert(_row(goal).copyWith(position: Value((last.read<int?>('p') ?? -1) + 1)));
  });

  Future<void> order(List<String> ids) => db.transaction(() async {
    for (final (i, id) in ids.indexed) {
      await (db.update(db.goals)..where((t) => t.id.equals(id) & t.position.equals(i).not())).write(
        GoalsCompanion(position: Value(i), updatedAt: Value(DateTime.now())),
      );
    }
  });

  /// Its entries in Money stay.
  Future<void> remove(String id) => (db.delete(db.goals)..where((t) => t.id.equals(id))).go();

  /// Settles the month of [ask] with what really went to the goal. Null when it was settled before.
  Future<Written?> answer(Ask ask, int amount, {required int askDay}) => db.transaction(() async {
    final row = GoalMonthsCompanion.insert(goalId: ask.goal.id, period: ask.month, free: ask.free);
    if (await db.into(db.goalMonths).insertReturningOrNull(row, mode: InsertMode.insertOrIgnore) == null) return null;
    final to = await _write(ask.goal, amount, dayIn(ask.month, askDay));
    return (goal: ask.goal.id, month: ask.month, entry: to.entry, move: to.move);
  });

  /// Answers all of them with yes.
  Future<List<Written>> answerAll(List<Ask> asks, {required int askDay}) =>
      db.transaction(() async => [for (final ask in asks) ?await answer(ask, ask.amount, askDay: askDay)]);

  Future<void> takeAllBack(List<Written> all) => db.transaction(() async {
    for (final w in all.reversed) {
      await takeBack(w);
    }
  });

  /// Adds [amount] to a goal, or takes it out when it is below zero.
  Future<Written> put(Goal goal, int amount, Day day, {int? minute}) => db.transaction(() => _write(goal, amount, day, minute: minute));

  Future<Written> _write(Goal goal, int amount, Day day, {int? minute}) async {
    if (amount == 0) return (goal: goal.id, month: null, entry: null, move: null);
    final id = newId(), entry = entryFor(goal, amount, day, id: id, minute: minute);
    if (entry != null) {
      await _money.save(entry);
      return (goal: goal.id, month: null, entry: id, move: null);
    }
    await db.into(db.goalMoves).insert(GoalMovesCompanion.insert(id: Value(id), goalId: goal.id, day: day.number, amount: amount));
    return (goal: goal.id, month: null, entry: null, move: id);
  }

  /// Changes what is set aside inside the bank account by [amount], wherever [goal] keeps its money otherwise.
  Future<void> setAside(Goal goal, int amount, Day day) =>
      db.into(db.goalMoves).insert(GoalMovesCompanion.insert(goalId: goal.id, day: day.number, amount: amount));

  Future<void> takeBack(Written w) => db.transaction(() async {
    if (w.month case final m?) await (db.delete(db.goalMonths)..where((t) => t.goalId.equals(w.goal) & t.period.equals(m))).go();
    if (w.entry case final id?) await _money.remove(id);
    if (w.move case final id?) await removeMove(id);
  });

  Future<void> removeMove(String id) => (db.delete(db.goalMoves)..where((t) => t.id.equals(id))).go();
  Future<void> changeMove(Move m) => (db.update(db.goalMoves)..where((t) => t.id.equals(m.id))).write(
    GoalMovesCompanion(day: Value(m.day.number), amount: Value(m.amount), updatedAt: Value(DateTime.now())),
  );

  /// Brings [amount] from where the money of [goal] was kept before to where it is kept now.
  Future<void> carry(Saving goal, int amount, Day day) => db.transaction(() async {
    final sum = goal.elsewhere ? amount : -amount;
    await _money.save(entryFor(_elsewhere(goal), sum, day, id: newId())!);
    await setAside(goal, -sum, day);
  });

  static Saving _elsewhere(Saving g) =>
      Saving(id: g.id, name: g.name, emoji: g.emoji, from: g.from, monthly: g.monthly, target: g.target, elsewhere: true);

  /// Puts a goal away. [back] is what came back to the bank account from elsewhere.
  Future<Written> close(Goal goal, Day day, {int back = 0}) => db.transaction(() async {
    final w = await _write(goal, -back, day);
    await _setClosed(goal.id, day);
    return w;
  });

  Future<void> reopen(Written w) => db.transaction(() async {
    await takeBack(w);
    await _setClosed(w.goal, null);
  });

  Future<void> _setClosed(String id, Day? day) => (db.update(
    db.goals,
  )..where((t) => t.id.equals(id))).write(GoalsCompanion(closed: Value(day?.number), updatedAt: Value(DateTime.now())));

  /// Writes what [upkeep] finds. It reads everything itself, so nothing that was changed meanwhile is written over.
  Future<void> keep(Day today) => db.transaction(() async {
    final goals = await read(), book = await _money.read();
    final all = upkeep(
      goals.goals,
      goals.plan(book.entries, book.repeats, book.used, today),
      entries: book.entries,
      repeats: book.repeats,
      used: book.used,
    );
    for (final l in all.loans) {
      await save(l);
    }
    for (final r in all.repeats) {
      await _money.saveRepeat(r);
    }
  });

  Future<void> setDay(int day) => _settings.write({_askDay: '$day'});
  Future<void> setReminder(bool on) => _settings.write({_reminds: on ? '1' : '0'});
}

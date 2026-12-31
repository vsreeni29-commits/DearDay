import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/day_time.dart';
import '../core/db/database.dart';
import '../core/settings.dart';
import 'rules/categories.dart';
import 'rules/ledger.dart';
import 'rules/repeats.dart';

/// Everything the Expense pages show, read at one moment.
class Book {
  const Book({
    this.accounts = const Accounts(),
    this.entries = const [],
    this.repeats = const [],
    this.used = const {},
    this.categories = standardCategories,
  });
  final Accounts accounts;

  /// The newest first.
  final List<Entry> entries;
  final List<Repeat> repeats;

  /// The settled months of each repeat.
  final Map<String, Set<int>> used;
  final List<Category> categories;

  Set<int> usedOf(Repeat r) => used[r.id] ?? const {};
  Due? next(Repeat r, Day today) => nextDue(r, usedOf(r), today);

  /// Bills whose amount only the owner knows, the oldest first.
  List<Due> waiting(Day today) => [
    for (final r in repeats)
      if (r.varies) ...dueBy(r, usedOf(r), today),
  ]..sort((a, b) => a.day.compareTo(b.day));

  Category category(String id) => categories.where((c) => c.id == id).firstOrNull ?? categories.firstWhere((c) => c.id == otherCategory);

  /// The category each wording had last time.
  Map<String, String> get known => {
    for (final e in entries.reversed)
      if (e.title.isNotEmpty && e.kind != Kind.bill && !e.kind.forGoal) e.title.toLowerCase(): e.category,
  };
}

/// The only code that touches the tables for money.
class MoneyStore {
  MoneyStore(this.db);
  final AppDatabase db;
  late final _settings = SettingsStore(db);

  static const _from = 'money_from', _bank = 'money_bank', _owed = 'money_owed', _limit = 'money_limit', _dueDay = 'money_due_day';
  static const _categories = 'money_categories';

  /// The whole book, again after every change.
  Stream<Book> watch() => db.onChange({db.moneyEntries, db.moneyRepeats, db.moneyDues, db.settings}).asyncMap((_) => read());

  Stream<bool> watchAny() => db
      .customSelect(
        'SELECT EXISTS(SELECT 1 FROM money_entries) OR EXISTS(SELECT 1 FROM money_repeats) AS found',
        readsFrom: {db.moneyEntries, db.moneyRepeats},
      )
      .watchSingle()
      .map((r) => r.read<bool>('found'));

  Future<Book> read() => db.transaction(() async {
    final values = await _settings.read();
    final entries =
        await (db.select(db.moneyEntries)..orderBy([
              (t) => OrderingTerm.desc(t.day),
              (t) => OrderingTerm.desc(t.minute),
              (t) => OrderingTerm.desc(t.createdAt),
              // Within one second they stay as they were entered. The closing balances follow this order.
              (t) => OrderingTerm.desc(t.rowId),
            ]))
            .get();
    final used = <String, Set<int>>{};
    for (final d in await db.select(db.moneyDues).get()) {
      (used[d.repeatId] ??= {}).add(d.period);
    }
    return Book(
      accounts: _accounts(values),
      entries: [for (final r in entries) _entry(r)],
      repeats: await _repeats(),
      used: used,
      categories: _allCategories(values[_categories]),
    );
  });

  static Accounts _accounts(Map<String, String> values) {
    int? of(String key) => int.tryParse(values[key] ?? '');
    final from = of(_from);
    return Accounts(from: from == null ? null : Day(from), bank: of(_bank), owed: of(_owed), limit: of(_limit), dueDay: of(_dueDay));
  }

  Future<void> saveAccounts(Accounts a) => db.transaction(() async {
    final values = {_from: a.from?.number, _bank: a.bank, _owed: a.owed, _limit: a.limit, _dueDay: a.dueDay};
    await _settings.forget(values.keys);
    await _settings.write({
      for (final MapEntry(:key, :value) in values.entries)
        if (value != null) key: '$value',
    });
  });

  static Entry _entry(MoneyRow r) => Entry(
    id: r.id,
    day: Day(r.day),
    minute: r.minute,
    kind: Kind.values.byName(r.kind),
    amount: r.amount,
    side: Side.values.byName(r.side),
    category: r.category,
    title: r.title,
    repeat: r.repeat,
    goal: r.goal,
  );

  static MoneyEntriesCompanion row(Entry e) => MoneyEntriesCompanion.insert(
    id: Value(e.id),
    day: e.day.number,
    minute: Value(e.minute),
    kind: e.kind.name,
    side: e.side.name,
    amount: e.amount,
    category: e.category,
    title: e.title,
    repeat: Value(e.repeat),
    goal: Value(e.goal),
  );

  /// Adds [e], or changes the one with its number.
  Future<void> save(Entry e) => db.transaction(() async {
    final found = await (db.update(
      db.moneyEntries,
    )..where((t) => t.id.equals(e.id))).write(row(e).copyWith(updatedAt: Value(DateTime.now())));
    if (found == 0) await db.into(db.moneyEntries).insert(row(e));
  });

  Future<void> remove(String id) => (db.delete(db.moneyEntries)..where((t) => t.id.equals(id))).go();

  Future<List<Repeat>> _repeats() async => [
    for (final r in await (db.select(db.moneyRepeats)..orderBy([(t) => OrderingTerm(expression: t.title.collate(Collate.noCase))])).get())
      Repeat(
        id: r.id,
        title: r.title,
        category: r.category,
        kind: Kind.values.byName(r.kind),
        side: Side.values.byName(r.side),
        amount: r.amount,
        dayOfMonth: r.dayOfMonth,
        every: r.every,
        month: r.month,
        since: Day(r.since),
        until: r.until == null ? null : Day(r.until!),
        last: r.last,
        varies: r.varies,
      ),
  ];

  /// Changing one never changes what it entered already. [there] names entries that were made by hand for some of its dates.
  Future<void> saveRepeat(Repeat r, {Map<Due, String> there = const {}}) => db.transaction(() async {
    final row = MoneyRepeatsCompanion.insert(
      id: Value(r.id),
      title: r.title,
      category: r.category,
      kind: r.kind.name,
      side: r.side.name,
      amount: r.amount,
      dayOfMonth: r.dayOfMonth,
      every: r.every,
      month: r.month,
      since: r.since.number,
      until: Value(r.until?.number),
      last: Value(r.last),
      varies: r.varies,
    );
    final found = await (db.update(db.moneyRepeats)..where((t) => t.id.equals(r.id))).write(row.copyWith(updatedAt: Value(DateTime.now())));
    if (found == 0) await db.into(db.moneyRepeats).insert(row);
    for (final MapEntry(key: due, value: id) in there.entries) {
      if (!await _settle(due, null)) continue;
      await (db.update(db.moneyEntries)..where((t) => t.id.equals(id))).write(MoneyEntriesCompanion(repeat: Value(r.id)));
    }
  });

  /// What it entered stays.
  Future<void> removeRepeat(String id) => (db.delete(db.moneyRepeats)..where((t) => t.id.equals(id))).go();

  /// Enters everything that came due by [today]. Each month of a repeat is entered at most once, ever.
  Future<List<Entry>> enterDue(Day today) => db.transaction(() async {
    final entered = <Entry>[], used = <String, Set<int>>{};
    for (final d in await db.select(db.moneyDues).get()) {
      (used[d.repeatId] ??= {}).add(d.period);
    }
    for (final r in await _repeats()) {
      if (r.varies) continue;
      for (final due in dueBy(r, used[r.id] ?? const {}, today)) {
        final e = due.entry(newId());
        if (await _settle(due, e)) entered.add(e);
      }
    }
    return entered;
  });

  Future<bool> _settle(Due due, Entry? e) async {
    final row = MoneyDuesCompanion.insert(repeatId: due.repeat.id, period: due.period);
    if (await db.into(db.moneyDues).insertReturningOrNull(row, mode: InsertMode.insertOrIgnore) == null) return false;
    if (e != null) await db.into(db.moneyEntries).insert(MoneyStore.row(e));
    return true;
  }

  /// Settles one month with [e], or leaves it out. False when it was settled before.
  Future<bool> settle(Due due, Entry? e) => db.transaction(() async {
    if (!await _settle(due, e)) return false;
    if (e != null && due.repeat.varies) {
      await (db.update(db.moneyRepeats)..where((t) => t.id.equals(due.repeat.id))).write(MoneyRepeatsCompanion(amount: Value(e.amount)));
    }
    return true;
  });

  /// Lets a month that was left out wait again.
  Future<void> unsettle(Due due) =>
      (db.delete(db.moneyDues)..where((t) => t.repeatId.equals(due.repeat.id) & t.period.equals(due.period))).go();

  static List<Category> _allCategories(String? text) {
    final saved = {
      if (text != null)
        for (final c in (jsonDecode(text) as List).cast<Map<String, Object?>>()) c['id']! as String: c,
    };
    Category of(Map<String, Object?> c, Category? standard) => Category(
      c['id']! as String,
      c['emoji']! as String,
      c['name']! as String,
      words: standard?.words ?? '',
      income: standard?.income ?? c['income'] == true,
      hidden: c['hidden'] == true,
    );
    return [
      for (final s in standardCategories)
        if (saved.remove(s.id) case final c?) of(c, s) else s,
      for (final c in saved.values) of(c, null),
    ];
  }

  Future<void> saveCategories(List<Category> all) => _settings.write({
    _categories: jsonEncode([
      for (final c in all)
        if (!standardCategories.contains(c))
          {'id': c.id, 'emoji': c.emoji, 'name': c.name, if (c.income) 'income': true, if (c.hidden) 'hidden': true},
    ]),
  });
}

import 'package:flutter/foundation.dart';

import '../../core/day_time.dart';

/// What something was paid with.
enum Side {
  debit('Debit'),
  card('Credit card');

  const Side(this.label);
  final String label;
}

/// Whether money came or went.
enum Way {
  into('Money in'),
  out('Money out');

  const Way(this.label);
  final String label;
}

enum Kind {
  spent('Spent'),
  income('Income'),
  refund('Money back'),
  bill('Card bill paid'),

  /// Money that went to a goal which is kept elsewhere, such as a fixed deposit, and money that came back from it.
  /// It still belongs to the owner, so it is neither money in nor money out.
  saved('Saved for a goal'),
  taken('Back from a goal');

  const Kind(this.label);
  final String label;

  /// Whether the owner chooses between debit and credit. The others always belong to the bank.
  bool get hasSide => this == spent || this == refund;

  bool get forGoal => this == saved || this == taken;

  Way? get way => switch (this) {
    income || refund => Way.into,
    spent || bill => Way.out,
    saved || taken => null,
  };
}

/// One thing that happened to the money. Amounts are in paise and never below zero.
@immutable
class Entry {
  const Entry({
    required this.id,
    required this.day,
    this.minute,
    required this.kind,
    required this.amount,
    Side side = Side.debit,
    this.category = '',
    this.title = '',
    this.repeat,
    this.goal,
  }) : side = kind == Kind.spent || kind == Kind.refund ? side : Side.debit;

  final String id;

  /// The calendar date, as on a bank statement.
  final Day day;

  /// The clock time, when it is known.
  final int? minute;
  final Kind kind;
  final int amount;
  final Side side;
  final String category, title;

  /// The repeat that entered it.
  final String? repeat;

  /// The goal it went to, or came back from.
  final String? goal;

  bool get onCard => side == Side.card;

  int get bankChange => switch (kind) {
    Kind.spent => onCard ? 0 : -amount,
    Kind.refund => onCard ? 0 : amount,
    Kind.income || Kind.taken => amount,
    Kind.bill || Kind.saved => -amount,
  };

  int get owedChange => switch (kind) {
    Kind.spent => onCard ? amount : 0,
    Kind.refund => onCard ? -amount : 0,
    Kind.income || Kind.saved || Kind.taken => 0,
    Kind.bill => -amount,
  };
}

/// What there was when the owner began, and what the card allows. Null where nothing was given.
/// With a [limit] and no [owed], nothing was owed.
@immutable
class Accounts {
  const Accounts({this.from, this.bank, this.owed, this.limit, this.dueDay});

  /// Entries from this day on change the balances. Earlier ones are already in [bank] and [owed].
  final Day? from;
  final int? bank, owed, limit;

  /// The day of the month the card bill is due.
  final int? dueDay;

  /// The same accounts with [available] and [owed] as they really are today. The entries stay as they are.
  Accounts corrected(Iterable<Entry> entries, Day today, {required int? available, required int? owed}) {
    final base = Accounts(from: from ?? today, bank: 0, owed: 0), changed = balancesOn(base, entries, today);
    return Accounts(
      from: base.from,
      bank: available == null ? null : available - changed.available!,
      owed: owed == null ? null : owed - changed.owed!,
      limit: limit,
      dueDay: dueDay,
    );
  }

  Accounts withCard({required int? limit, required int? dueDay}) =>
      Accounts(from: from, bank: bank, owed: owed, limit: limit, dueDay: dueDay);
}

/// The card as its numbers say it now. With only one of them, nothing was owed when it was written.
({int? limit, int? owed}) cardFrom({required int? available, required int? limit}) {
  final all = limit ?? available;
  return (limit: all, owed: all == null ? null : all - (available ?? all));
}

/// What is there and what is owed. Null where the owner gave no first balance.
typedef Balances = ({int? available, int? owed, int? credit});

/// Added up anew every time, so a balance can never disagree with the entries.
Balances balancesOn(Accounts accounts, Iterable<Entry> entries, Day today) {
  final from = accounts.from;
  if (from == null) return (available: null, owed: null, credit: null);
  var bank = 0, card = 0;
  for (final e in entries) {
    if (e.day < from || e.day > today) continue;
    bank += e.bankChange;
    card += e.owedChange;
  }
  // A card with only its limit written had nothing owed at the start. It counts all the same.
  final first = accounts.owed ?? (accounts.limit == null ? null : 0), owed = first == null ? null : first + card;
  return (
    available: accounts.bank == null ? null : accounts.bank! + bank,
    owed: owed,
    credit: accounts.limit == null || owed == null ? null : accounts.limit! - owed,
  );
}

/// A balance before and after one entry.
typedef Moved = ({int before, int after});

/// What one entry did to the bank, and to what is available on the card. Null for the one it did not touch.
typedef Closing = ({Moved? bank, Moved? card});

/// The steps of every entry that changed a balance, by its number. [entries] are the newest first, and nothing here is stored,
/// so the newest step always ends with the balance of now.
Map<String, Closing> closingsOf(Accounts accounts, List<Entry> entries, Day today) {
  final from = accounts.from, all = <String, Closing>{};
  if (from == null) return all;
  final start = balancesOn(accounts, const [], today);
  var bank = start.available, card = start.credit;
  Moved? step(int? before, int change) => before == null || change == 0 ? null : (before: before, after: before + change);
  for (final e in entries.reversed) {
    if (e.day < from || e.day > today) continue;
    final Closing now = (bank: step(bank, e.bankChange), card: step(card, -e.owedChange));
    if (now.bank == null && now.card == null) continue;
    all[e.id] = now;
    bank = now.bank?.after ?? bank;
    card = now.card?.after ?? card;
  }
  return all;
}

/// How much was used, usually in one month.
@immutable
class Use {
  const Use({this.bank = 0, this.bills = 0, this.credit = 0, this.income = 0, this.back = 0, this.backToCard = 0});

  factory Use.of(Iterable<Entry> entries) => entries.fold(const Use(), (u, e) => u.and(e));

  /// Spent by debit, without card bills.
  final int bank;

  /// Card bills paid.
  final int bills;

  /// Spent by credit card.
  final int credit;
  final int income;

  /// What came back, to the bank or the card. [bank] and [credit] are without it.
  final int back;

  /// The part of [back] that went to the card.
  final int backToCard;

  /// Everything that left the bank, card bills included.
  int get debit => bank + bills;

  /// Everything that was bought. A card bill only pays for purchases that were counted already.
  int get all => bank + credit;

  int get moneyIn => income + back;

  /// Everything that was bought, also what came back later.
  int get moneyOut => outByDebit + outByCard;

  /// The two parts of [moneyOut].
  int get outByDebit => bank + back - backToCard;
  int get outByCard => credit + backToCard;

  Use and(Entry e) {
    final spent = switch (e.kind) {
      Kind.spent => e.amount,
      Kind.refund => -e.amount,
      _ => 0,
    };
    return Use(
      bank: bank + (e.onCard ? 0 : spent),
      credit: credit + (e.onCard ? spent : 0),
      bills: bills + (e.kind == Kind.bill ? e.amount : 0),
      income: income + (e.kind == Kind.income ? e.amount : 0),
      back: back + (e.kind == Kind.refund ? e.amount : 0),
      backToCard: backToCard + (e.kind == Kind.refund && e.onCard ? e.amount : 0),
    );
  }
}

/// The use of every month that has entries, by its first day.
Map<Day, Use> useByMonth(Iterable<Entry> entries, Day today) {
  final months = <Day, Use>{};
  for (final e in entries) {
    if (e.day > today) continue;
    final month = e.day.firstOfMonth;
    months[month] = (months[month] ?? const Use()).and(e);
  }
  return months;
}

import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/day_time.dart';
import '../../core/reminders.dart';
import 'ledger.dart';
import 'money.dart';

/// Months counted from the year 0, so they can be compared and added.
int monthOf(Day day) => day.year * 12 + day.month - 1;

/// Day 31 of a shorter month is its last day.
Day dayIn(int month, int dayOfMonth) {
  final first = Day.ymd(month ~/ 12, month % 12 + 1, 1), length = first.monthsLater(1).number - first.number;
  return first.add(min(dayOfMonth, length) - 1);
}

/// Something that comes again, such as a salary, an EMI or a subscription.
@immutable
class Repeat {
  const Repeat({
    required this.id,
    required this.title,
    required this.category,
    required this.kind,
    required this.amount,
    this.side = Side.debit,
    required this.dayOfMonth,
    this.every = 1,
    required this.month,
    required this.since,
    this.until,
    this.varies = false,
  });

  final String id, title, category;

  /// Either spent or money in.
  final Kind kind;

  /// In paise. When the amount [varies], the last one that was paid.
  final int amount;
  final Side side;
  final int dayOfMonth;

  /// Every how many months, counted from [month].
  final int every, month;

  /// Its dates count from here on. A change of the date starts here too, so the past stays as it was.
  final Day since;

  /// The last day it can come.
  final Day? until;

  /// Waits for the owner to say how much it was.
  final bool varies;
}

/// One date of a repeat.
@immutable
class Due {
  const Due(this.repeat, this.day, this.period);
  final Repeat repeat;
  final Day day;

  /// The month it belongs to, which stays the same when it is moved to another day.
  final int period;

  Entry entry(String id, {Day? on, int? amount, int? minute}) => Entry(
    id: id,
    day: on ?? day,
    minute: minute,
    kind: repeat.kind,
    amount: amount ?? repeat.amount,
    side: repeat.side,
    category: repeat.category,
    title: repeat.title,
    repeat: repeat.id,
  );
}

Iterable<Due> _dates(Repeat r, Set<int> used) sync* {
  final begin = monthOf(r.since), behind = (begin - r.month) % r.every;
  for (var m = behind == 0 ? begin : begin + r.every - behind; ; m += r.every) {
    final day = dayIn(m, r.dayOfMonth);
    if (r.until case final until? when day > until) return;
    if (day >= r.since && !used.contains(m)) yield Due(r, day, m);
  }
}

/// Everything due up to and including [today] whose month is not in [used].
List<Due> dueBy(Repeat repeat, Set<int> used, Day today) => [..._dates(repeat, used).takeWhile((d) => d.day <= today)];

/// The next date from [today] on, or null when there is none any more.
Due? nextDue(Repeat repeat, Set<int> used, Day today) {
  for (final due in _dates(repeat, used)) {
    if (due.day >= today) return due;
  }
  return null;
}

/// A bill can be paid this long before its due date. What is paid earlier belongs to the bill before.
const _billDays = 20;

/// When the card bill has to be paid next. One that was not paid stays due for about ten days.
Day? billDue(Accounts accounts, Iterable<Entry> entries, Day today) {
  final from = accounts.from, dueDay = accounts.dueDay;
  if (from == null || dueDay == null) return null;
  final payments = [
    for (final e in entries)
      if (e.kind == Kind.bill) e.day,
  ];
  Day begins(int month) => dayIn(month, dueDay).add(-_billDays);
  var month = monthOf(today) - 1;
  while (begins(month + 1) <= today) {
    month++;
  }
  bool settled(int m) => dayIn(m, dueDay) < from || payments.any((p) => p >= begins(m) && p < begins(m + 1));
  while (settled(month)) {
    month++;
  }
  return dayIn(month, dueDay);
}

/// Three days before the bill is due, at nine in the morning, while something is owed.
Reminder? billReminder(Accounts accounts, Iterable<Entry> entries, DateTime now) {
  final today = Day.of(now), owed = balancesOn(accounts, entries, today).owed;
  var due = billDue(accounts, entries, today);
  if (due == null || owed == null || owed <= 0) return null;
  DateTime at(Day d) => d.add(-3).at(9 * 60);
  while (!at(due!).isAfter(now)) {
    due = dayIn(monthOf(due) + 1, accounts.dueDay!);
  }
  final title = '💳 Credit card bill due on ${due.label}';
  final body = '${rupees(owed)} is owed. After paying it, press "I paid the bill" in Dear Day.';
  return Reminder(id: reminderId('bill|${due.number}|$body'), at: at(due), title: title, body: body);
}

bool _near(Day a, Day b) => (a.number - b.number).abs() <= 7;
bool _similar(int amount, int other) => (amount - other).abs() * 10 <= other;
Set<String> _words(String t) => {
  for (final w in t.toLowerCase().split(RegExp('[^a-z0-9]+')))
    if (w.length > 2) w,
};

/// Whether [e] is what [r] stands for.
bool _isOne(Entry e, Repeat r) =>
    r.kind == e.kind &&
    r.side == e.side &&
    r.category == e.category &&
    (r.varies ? _words(r.title).intersection(_words(e.title)).isNotEmpty : _similar(e.amount, r.amount));

/// The entry that the owner made by hand for [due], before it was set up to repeat.
Entry? madeByHand(Due due, Iterable<Entry> entries) =>
    entries.where((e) => e.repeat == null && _near(e.day, due.day) && _isOne(e, due.repeat)).firstOrNull;

/// What a new entry may be the same as: one that is there, or one that is about to enter itself.
typedef Twin = ({Entry? entry, Due? due});

/// Salary can be spoken as well as enter itself. This finds such a pair, so the owner can be asked.
Twin? twinOf(Entry e, Iterable<Entry> entries, Iterable<({Repeat repeat, Set<int> used})> repeats, Day today) {
  for (final old in entries) {
    if (old.id == e.id || old.kind != e.kind || old.side != e.side || old.category != e.category) continue;
    if (old.repeat != null && e.repeat == null && _near(old.day, e.day) && _similar(e.amount, old.amount)) return (entry: old, due: null);
    final same = old.day == e.day && old.minute == e.minute && old.amount == e.amount;
    if (same && old.title.toLowerCase() == e.title.toLowerCase()) return (entry: old, due: null);
  }
  if (e.repeat != null) return null;
  for (final (:repeat, :used) in repeats) {
    if (!_isOne(e, repeat)) continue;
    for (final due in dueBy(repeat, used, e.day.add(7)).reversed) {
      if (_near(due.day, e.day)) return (entry: null, due: due);
    }
  }
  return null;
}

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/state.dart';
import '../core/day_time.dart';
import 'rules/ledger.dart';
import 'rules/repeats.dart';
import 'rules/search.dart';
import 'store.dart';

final moneyStore = Provider((ref) => MoneyStore(ref.watch(platformProvider).db));
final bookProvider = StreamProvider<Book>((ref) => ref.watch(moneyStore).watch());
final anyMoney = StreamProvider<bool>((ref) => ref.watch(moneyStore).watchAny());

/// The calendar date, as on a bank statement. The app's own day ends later, in the morning.
final dateProvider = Provider<Day>((ref) => Day.of(ref.watch(clockProvider)));

/// Enters what came due. It runs when the app opens, comes back on screen, a new day begins or something changes.
/// Never in the background.
final moneyKeeper = Provider<void>((ref) {
  final today = ref.watch(dateProvider), book = ref.watch(bookProvider).value;
  if (book == null || !book.repeats.any((r) => !r.varies && dueBy(r, book.usedOf(r), today).isNotEmpty)) return;
  ref.read(moneyStore).enterDue(today).then((_) {}, onError: (Object e) => debugPrint('What was due could not be entered: $e'));
});

final balancesProvider = Provider<Balances>((ref) {
  final book = ref.watch(bookProvider).value ?? const Book();
  return balancesOn(book.accounts, book.entries, ref.watch(dateProvider));
});

/// The balance before and after each entry.
final closingsProvider = Provider<Map<String, Closing>>((ref) {
  final book = ref.watch(bookProvider).value ?? const Book();
  return closingsOf(book.accounts, book.entries, ref.watch(dateProvider));
});
final usesProvider = Provider<Map<Day, Use>>(
  (ref) => useByMonth((ref.watch(bookProvider).value ?? const Book()).entries, ref.watch(dateProvider)),
);

/// The month that was chosen. None means this month, also after midnight on the last day.
class MonthNotifier extends Notifier<Day?> {
  @override
  Day? build() => null;
  void show(Day? month) => state = month?.firstOfMonth == ref.read(dateProvider).firstOfMonth ? null : month?.firstOfMonth;
}

final monthProvider = NotifierProvider<MonthNotifier, Day?>(MonthNotifier.new);
final shownMonth = Provider<Day>((ref) => ref.watch(monthProvider) ?? ref.watch(dateProvider).firstOfMonth);

class SearchNotifier extends Notifier<Search> {
  @override
  Search build() => const Search();
  void look(Search search) => state = search;
}

final searchProvider = NotifierProvider<SearchNotifier, Search>(SearchNotifier.new);

/// Whether the list shows only what came in or only what went out. None shows both.
class WayNotifier extends Notifier<Way?> {
  @override
  Way? build() => null;
  void show(Way? way) => state = way;

  /// Shows both again if what went this [way] would be hidden.
  void reveal(Way? way) {
    if (state != null && state != way) state = null;
  }
}

final wayProvider = NotifierProvider<WayNotifier, Way?>(WayNotifier.new);

/// What the list shows: the month, or everything that was looked for in any month, as far as the switch allows.
final shownEntries = Provider<List<Entry>>((ref) {
  final way = ref.watch(wayProvider), all = ref.watch(_foundEntries);
  return way == null
      ? all
      : [
          for (final e in all)
            if (e.kind.way == way) e,
        ];
});
final _foundEntries = Provider<List<Entry>>((ref) {
  final book = ref.watch(bookProvider).value ?? const Book(), search = ref.watch(searchProvider);
  if (search.active) {
    final names = {for (final c in book.categories) c.id: c.name};
    return [
      for (final e in book.entries)
        if (search.matches(e, names[e.category] ?? '')) e,
    ];
  }
  final month = ref.watch(shownMonth), next = month.monthsLater(1);
  return [
    for (final e in book.entries)
      if (e.day >= month && e.day < next) e,
  ];
});

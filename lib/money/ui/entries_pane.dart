import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/press.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/ledger.dart';
import '../rules/money.dart';
import '../rules/repeats.dart';
import '../rules/search.dart';
import '../state.dart';
import '../store.dart';
import 'categories_panel.dart' show colourOf;
import 'filter_panel.dart';
import 'money_form.dart';
import 'summary.dart';

/// Bills whose amount only the owner knows.
class WaitingBills extends ConsumerWidget {
  const WaitingBills({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(bookProvider).value ?? const Book(), today = ref.watch(dateProvider);
    Future<void> leaveOut(Due due) async {
      final store = ref.read(moneyStore);
      var left = false;
      final ok = await stored(() async => left = await store.settle(due, null));
      if (!context.mounted) return;
      if (!ok) return say(context, notStored);
      if (!left) return;
      say(context, '${due.repeat.title} on ${due.day.label} is left out.', undo: () => store.unsettle(due));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final due in book.waiting(today))
          Offer(
            key: ValueKey('due-${due.repeat.id}-${due.period}'),
            text: '${due.repeat.title}, ${dateLabel(due.day, today)}. How much was it?',
            buttons: {
              due.repeat.kind == Kind.income ? 'It came' : 'Paid': () => openPanel<void>(context, MoneyForm.due(due)),
              'Not this time': () => leaveOut(due),
            },
          ),
      ],
    );
  }
}

/// "Closing balance ₹19,000, was ₹20,000", of the bank or of what is available on the card. A card bill moves both.
String? closingLine(Closing? c) {
  if (c == null) return null;
  String step(String name, Moved s) => '$name ${rupees(s.after)}, was ${rupees(s.before)}';
  final bill = c.bank != null && c.card != null;
  return [
    if (c.bank case final bank?) step('Closing balance', bank),
    if (c.card case final card?) step(bill ? 'Available on the card' : 'Closing balance', card),
  ].join('\n');
}

/// The search field with its limits, and what the shown entries come to.
class EntriesTop extends ConsumerStatefulWidget {
  const EntriesTop({super.key});
  @override
  ConsumerState<EntriesTop> createState() => _EntriesTopState();
}

class _EntriesTopState extends ConsumerState<EntriesTop> {
  late final _words = TextEditingController(text: ref.read(searchProvider).words);

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  void _look(Search search) => ref.read(searchProvider.notifier).look(search);

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), search = ref.watch(searchProvider), shown = ref.watch(shownEntries), month = ref.watch(shownMonth);
    final found = shown.length == 1 ? '1 entry' : '${shown.length} entries',
        limits = search.count == 1 ? '1 limit' : '${search.count} limits';
    final way = ref.watch(wayProvider), today = ref.watch(dateProvider);
    final use = Use.of(shown.where((e) => e.day <= today)), later = shown.any((e) => e.day > today);
    Widget sum(String key, String text, {Color? colour}) => Text(
      text,
      key: ValueKey(key),
      style: anek(17, weight: 700, color: colour ?? s.ink, height: 1.25),
    );
    Widget only(String key, Way? to) => PillChoice(
      key: ValueKey(key),
      label: to?.label ?? 'All',
      semanticLabel: 'Show ${(to?.label ?? 'All').toLowerCase()}',
      selected: way == to,
      onTap: () => ref.read(wayProvider.notifier).show(to),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Named(
                  'Search all months',
                  child: TextField(
                    stylusHandwritingEnabled: false, // PenWriting does this
                    key: const ValueKey('money-search'),
                    controller: _words,
                    textInputAction: TextInputAction.search,
                    style: anek(19, weight: 600, color: s.ink),
                    decoration: InputDecoration(
                      hint: const Hint('Search all months'),
                      prefixIcon: Icon(Icons.search_rounded, color: s.soft),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onChanged: (t) => _look(search.withWords(t)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                key: const ValueKey('money-filter'),
                onPressed: () => openPanel<void>(context, const FilterPanel()),
                icon: const Icon(Icons.tune_rounded, size: 26),
                tooltip: 'Show only some',
                style: IconButton.styleFrom(
                  minimumSize: const Size(54, 54),
                  backgroundColor: search.count > 0 ? s.gold : s.action,
                  foregroundColor: search.count > 0 ? s.goldInk : s.actionInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    search.active ? found : month.monthName,
                    style: anek(28, weight: 700, width: 112, color: s.ink, height: 1.05),
                  ),
                ),
                Wrap(spacing: 8, runSpacing: 8, children: [only('show-all', null), only('show-in', Way.into), only('show-out', Way.out)]),
                if (search.active)
                  TextButton(
                    key: const ValueKey('clear-search'),
                    onPressed: () {
                      _words.clear();
                      _look(const Search());
                    },
                    child: const Text('Show the month again'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Wrap(
              spacing: 16,
              runSpacing: 2,
              children: [
                if (way != Way.out) sum('sum-in', 'Money in ${rupees(use.moneyIn)}', colour: inColour(s)),
                if (way != Way.into) sum('sum-out', 'Money out ${rupees(use.moneyOut)}'),
                if (use.bills > 0) sum('sum-bill', 'Card bill ${rupees(use.bills)}', colour: s.soft),
              ],
            ),
          ),
          if (search.count > 0 || later)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 3, 6, 0),
              child: Text(
                [if (search.count > 0) limits, if (later) 'What is to come is not counted yet'].join('. '),
                style: anek(16, color: s.soft, height: 1.25),
              ),
            ),
        ],
      ),
    );
  }
}

/// The entries by day, the newest first.
class EntriesList extends ConsumerWidget {
  const EntriesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), shown = ref.watch(shownEntries), search = ref.watch(searchProvider), today = ref.watch(dateProvider);
    final book = ref.watch(bookProvider).value ?? const Book(), closings = ref.watch(closingsProvider);
    final way = ref.watch(wayProvider), month = ref.watch(shownMonth);
    if (shown.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          child: Text(
            search.active
                ? 'Nothing fits. Try other words, or fewer limits.'
                : way != null
                ? 'No money ${way == Way.into ? 'came in' : 'went out'} during ${month.monthName}.'
                : 'Nothing entered yet. Say or write one, such as “250 for lunch by debit card”.',
            style: anek(18, color: s.ink, height: 1.35),
          ),
        ),
      );
    }
    final rows = <Object>[];
    for (final e in shown) {
      if (rows.isEmpty || (rows.last as Entry).day != e.day) rows.add(e.day);
      rows.add(e);
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 28),
      sliver: SliverList.builder(
        itemCount: rows.length,
        itemBuilder: (context, i) => switch (rows[i]) {
          final Day day => Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 4),
            child: Semantics(
              header: true,
              child: Text(
                day == today
                    ? 'Today'
                    : day == today.add(-1)
                    ? 'Yesterday'
                    : day.year == today.year
                    ? '${day.weekdayName} ${day.label}'
                    : '${day.weekdayName} ${day.label} ${day.year}',
                style: anek(19, weight: 700, color: s.ink),
              ),
            ),
          ),
          final Entry e => _row(context, book, e, today, closings[e.id]),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }

  Widget _row(BuildContext context, Book book, Entry e, Day today, Closing? closing) {
    final category = book.category(e.category), comes = e.kind.way == Way.into || e.kind == Kind.taken;
    final name = e.title.isEmpty ? (e.kind == Kind.bill ? e.kind.label : category.name) : e.title;
    final itself = e.repeat != null && e.minute == null && !book.repeats.any((r) => r.id == e.repeat && r.varies);
    final below = [
      if (e.day > today) 'To come',
      if (e.kind.forGoal)
        e.kind == Kind.saved ? 'Kept outside this account' : 'Back in this account'
      else if (name != category.name && e.kind != Kind.bill)
        category.name,
      if (e.kind == Kind.refund) 'money back',
      if (e.kind.hasSide) e.side.label else if (e.kind == Kind.bill) 'From the bank',
      if (itself) 'entered itself' else if (e.minute != null) clock(e.minute!),
    ].join(', ');
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: Press(
        key: ValueKey('entry-${e.id}'),
        borderRadius: BorderRadius.circular(20),
        onTap: () => openPanel<void>(context, MoneyForm.change(e)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: MoneyLine(
            emoji: category.emoji,
            colour: colourOf(category.id),
            title: name,
            below: below.isEmpty ? e.kind.label : '${below[0].toUpperCase()}${below.substring(1)}',
            amount: '${comes ? '+' : '−'}${rupees(e.amount)}',
            amountColour: comes && !e.kind.forGoal ? inColour(SkyScope.of(context)) : null,
            closing: closingLine(closing),
            closingKey: ValueKey('closing-${e.id}'),
          ),
        ),
      ),
    );
  }
}

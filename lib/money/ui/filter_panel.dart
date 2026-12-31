import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/amount_field.dart';
import '../../app/controls.dart';
import '../../core/day_time.dart';
import '../rules/categories.dart';
import '../rules/ledger.dart';
import '../rules/search.dart';
import '../state.dart';
import 'money_form.dart' show dateLabel;

/// Limits what the list shows. Everything that is not set matches.
class FilterPanel extends ConsumerStatefulWidget {
  const FilterPanel({super.key});
  @override
  ConsumerState<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends ConsumerState<FilterPanel> {
  late final Search first = ref.read(searchProvider);
  late Day? from = first.from, to = first.to;
  late int? min = first.min, max = first.max;
  late Side? side = first.side;
  late final categories = {...first.categories};
  late final kinds = {...first.kinds};

  /// Counts up to give the amount fields a fresh start.
  int _fresh = 0;

  void _show() {
    // Written the wrong way round, they mean the same.
    final days = [?from, ?to]..sort((a, b) => a.compareTo(b)), amounts = [?min, ?max]..sort();
    ref
        .read(searchProvider.notifier)
        .look(
          Search(
            words: first.words,
            from: from == null ? null : days.first,
            to: to == null ? null : days.last,
            min: min == null ? null : amounts.first,
            max: max == null ? null : amounts.last,
            categories: {...categories},
            side: side,
            kinds: {...kinds},
          ),
        );
    Navigator.pop(context);
  }

  void _clear() => setState(() {
    from = to = null;
    min = max = null;
    side = null;
    categories.clear();
    kinds.clear();
    _fresh++;
  });

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(dateProvider), book = ref.watch(bookProvider).value, all = book?.categories ?? standardCategories;
    // Only of use once money went to a goal.
    final goals = book?.entries.any((e) => e.kind.forGoal) ?? false;
    void toggle<T>(Set<T> set, T what) => setState(() => set.contains(what) ? set.remove(what) : set.add(what));
    Widget day(String key, String label, Day? value, ValueChanged<Day?> onChanged) => FieldButton(
      key: ValueKey(key),
      label: label,
      value: value == null ? 'Any day' : dateLabel(value, today),
      icon: Icons.calendar_today_rounded,
      onTap: () async {
        final d = await pickDay(context, value ?? today);
        if (d != null && mounted) setState(() => onChanged(d));
      },
    );
    return Panel(
      title: 'Show only',
      trailing: TextButton(onPressed: _clear, child: const Text('Clear')),
      action: 'Show',
      onAction: _show,
      children: [
        const FieldLabel('Paid with'),
        Pills<Side?>(
          options: {null: 'Both', for (final x in Side.values) x: x.label},
          value: side,
          onChanged: (x) => setState(() => side = x),
        ),
        const FieldLabel('Amount'),
        Pair(
          AmountField(key: ValueKey('min-$_fresh'), name: 'at-least', label: 'At least', value: min, onChanged: (v, _) => min = v),
          AmountField(
            key: ValueKey('max-$_fresh'),
            name: 'at-most',
            label: 'At most',
            value: max,
            last: true,
            onChanged: (v, _) => max = v,
          ),
        ),
        const FieldLabel('Dates'),
        Pair(day('from-day', 'From', from, (d) => from = d), day('to-day', 'To', to, (d) => to = d)),
        const FieldLabel('What it was'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in Kind.values)
              if (!k.forGoal || goals) PillChoice(label: k.label, selected: kinds.contains(k), onTap: () => toggle(kinds, k)),
          ],
        ),
        const FieldLabel('Category'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in all)
              if (c.id != goalCategory || goals)
                PillChoice(
                  key: ValueKey('show-${c.id}'),
                  emoji: c.emoji,
                  label: c.name,
                  selected: categories.contains(c.id),
                  onTap: () => toggle(categories, c.id),
                ),
          ],
        ),
      ],
    );
  }
}

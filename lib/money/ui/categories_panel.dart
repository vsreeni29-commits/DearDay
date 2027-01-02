import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/press.dart';
import '../../core/db/database.dart' show newId;
import '../../theme/sky.dart';
import '../rules/categories.dart';
import '../rules/ledger.dart';
import '../state.dart';
import 'money_form.dart' show Missing;

/// The categories to choose from, with a way to change them at the end.
class CategoryPills extends StatelessWidget {
  const CategoryPills({super.key, required this.categories, required this.kind, required this.value, required this.onChanged});
  final List<Category> categories;
  final Kind kind;
  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final c in categories)
          if (fits(c, kind) && (!c.hidden || c.id == value))
            PillChoice(
              key: ValueKey('category-${c.id}'),
              emoji: c.emoji,
              label: c.name,
              selected: c.id == value,
              onTap: () => onChanged(c.id),
            ),
        TextButton.icon(
          key: const ValueKey('change-categories'),
          onPressed: () => openPanel<void>(context, const CategoriesPanel()),
          icon: Icon(Icons.edit_rounded, size: 20, color: s.ink),
          label: const Text('Change these'),
        ),
      ],
    );
  }
}

class CategoriesPanel extends ConsumerWidget {
  const CategoriesPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context),
        text = Theme.of(context).textTheme,
        all = ref.watch(bookProvider).value?.categories ?? standardCategories;
    return Panel(
      title: 'Categories',
      trailing: PillButton(
        key: const ValueKey('new-category'),
        label: 'Add',
        icon: Icons.add_rounded,
        onTap: () => openPanel<void>(context, const _CategoryForm()),
        fill: s.action,
        ink: s.actionInk,
      ),
      children: [
        for (final c in all)
          if (c.id != billCategory && c.id != goalCategory)
            Material(
              color: Colors.transparent,
              child: Press(
                key: ValueKey('edit-category-${c.id}'),
                borderRadius: BorderRadius.circular(20),
                onTap: () => openPanel<void>(context, _CategoryForm(editing: c)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Row(
                    children: [
                      EmojiTile(emoji: c.emoji, colour: colourOf(c.id), size: 46, faded: c.hidden),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name, style: text.titleMedium),
                            if (c.hidden || c.income)
                              Text(
                                c.hidden
                                    ? 'Put away'
                                    : c.id == otherCategory
                                    ? ''
                                    : 'For money that comes in',
                                style: text.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      Icon(Icons.edit_rounded, color: s.soft, size: 22),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

/// Each category keeps its card colour, whatever else is added.
int colourOf(String category) {
  final at = standardCategories.indexWhere((c) => c.id == category);
  return (at >= 0 ? at : category.codeUnits.fold(0, (a, b) => a + b)) % cardColours.length;
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({this.editing});
  final Category? editing;
  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  late final _name = TextEditingController(text: widget.editing?.name ?? '');
  late String emoji = widget.editing?.emoji ?? defaultEmoji;
  bool income = false, saving = false, _failed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save({bool? hidden}) async {
    if (saving) return;
    saving = true;
    final all = ref.read(bookProvider).value?.categories ?? standardCategories, old = widget.editing, name = _name.text.trim();
    final done = await stored(
      () => ref.read(moneyStore).saveCategories([
        for (final c in all) c.id == old?.id ? c.copyWith(name: name, emoji: emoji, hidden: hidden) : c,
        if (old == null) Category(newId(), emoji, name, income: income),
      ]),
    );
    saving = false;
    if (!mounted) return;
    if (done) return Navigator.pop(context);
    setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), old = widget.editing;
    return Panel(
      title: old == null ? 'New category' : 'Change category',
      children: [
        Row(
          children: [
            Semantics(
              label: 'Emoji. Press to change',
              child: Press(
                borderRadius: BorderRadius.circular(23),
                onTap: () async {
                  final e = await pickEmoji(context);
                  if (e != null && mounted) setState(() => emoji = e);
                },
                child: EmojiTile(emoji: emoji, colour: colourOf(old?.id ?? ''), size: 66),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Named(
                'Name',
                child: TextField(
                  stylusHandwritingEnabled: false, // PenWriting does this
                  key: const ValueKey('category-name'),
                  controller: _name,
                  autofocus: old == null,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: [LengthLimitingTextInputFormatter(30)],
                  style: anek(21, weight: 650, color: s.ink),
                  decoration: const InputDecoration(hint: Hint('Name')),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
          ],
        ),
        if (old == null) ...[
          const FieldLabel('What is it for?'),
          Pills<bool>(
            options: const {false: 'Money spent', true: 'Money that comes in'},
            value: income,
            onChanged: (v) => setState(() => income = v),
          ),
        ],
        if (_failed) const Missing(notStored),
        const SizedBox(height: 24),
        FilledButton(
          key: const ValueKey('save-category'),
          onPressed: _name.text.trim().isEmpty ? null : _save,
          child: const Text('Save category'),
        ),
        if (old != null && old.id != otherCategory && old.id != cashCategory) ...[
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _name.text.trim().isEmpty ? null : () => _save(hidden: !old.hidden),
            child: Text(old.hidden ? 'Offer it again' : 'Put away'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text('One that is put away is no longer offered. Its entries keep it.', style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ],
    );
  }
}

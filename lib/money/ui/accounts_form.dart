import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/amount_field.dart';
import '../../app/controls.dart';
import '../../app/pen.dart';
import '../../core/day_time.dart';
import '../../core/db/database.dart' show newId;
import '../../theme/sky.dart';
import '../rules/categories.dart';
import '../rules/ledger.dart';
import '../rules/money.dart';
import '../rules/repeats.dart';
import '../state.dart';
import '../store.dart';
import 'money_form.dart';

/// What the bank and the card show now. The first time it asks for the salary too.
class AccountsForm extends ConsumerStatefulWidget {
  const AccountsForm({super.key});
  @override
  ConsumerState<AccountsForm> createState() => _AccountsFormState();
}

class _AccountsFormState extends ConsumerState<AccountsForm> {
  late final Day today = ref.read(dateProvider);
  late final Book book = ref.read(bookProvider).value ?? const Book();
  late final bool first = book.accounts.from == null;
  late final Balances now = ref.read(balancesProvider);
  late int? available = now.available, onCard = now.credit, limit = book.accounts.limit;
  late int? dueDay = book.accounts.dueDay;
  int? salary, payday;
  final _wrong = <String>{};
  bool _marks = false, saving = false, _failed = false;

  bool get _halfSalary => (salary ?? 0) > 0 && payday == null;

  void _set(String what, bool wrong, VoidCallback change) => setState(() {
    change();
    wrong ? _wrong.add(what) : _wrong.remove(what);
  });

  ({int? limit, int? owed}) get _card {
    final card = cardFrom(available: onCard, limit: limit);
    // Of an older card perhaps only the owed amount is known. It is not lost for want of a limit.
    return card.limit == null && book.accounts.limit == null ? (limit: null, owed: now.owed) : card;
  }

  /// What the two numbers of the card mean, so a mistake shows before it is saved.
  String? get _cardSays {
    final owed = _card.owed;
    if (owed == null || _card.limit == null) return null;
    if (onCard == null || limit == null) return 'Dear Day starts with nothing owed on the card. If something is owed, write both numbers.';
    if (owed < 0) return 'Available is ${rupees(-owed)} more than the limit. Is that right?';
    return owed == 0 ? 'Nothing is owed on the card.' : '${rupees(owed)} is owed on the card.';
  }

  /// Pressed again after a failure, it is still the same salary.
  final _salaryId = newId();

  Future<void> _save() async {
    if (saving) return;
    if (_wrong.isNotEmpty || _halfSalary) return setState(() => _marks = true);
    saving = true;
    final store = ref.read(moneyStore);
    final done = await stored(() async {
      await store.saveAccounts(
        book.accounts.corrected(book.entries, today, available: available, owed: _card.owed).withCard(limit: _card.limit, dueDay: dueDay),
      );
      if ((salary ?? 0) > 0) {
        // One that came earlier this month is in the balance already.
        await store.saveRepeat(
          Repeat(
            id: _salaryId,
            title: 'Salary',
            category: salaryCategory,
            kind: Kind.income,
            amount: salary!,
            dayOfMonth: payday!,
            month: monthOf(today),
            since: today.add(1),
          ),
        );
      }
    });
    saving = false;
    if (!mounted) return;
    if (!done) return setState(() => _failed = true);
    if (dueDay != null && mounted) await askForReminders(context, ref);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget amount(String name, String label, int? value, ValueChanged<int?> onChanged, {bool last = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AmountField(
        name: name,
        label: label,
        value: value,
        last: last,
        onChanged: (v, wrong) => _set(name, wrong, () => onChanged(v)),
      ),
    );
    return Panel(
      title: 'Bank and card',
      problem: _failed ? notStored : null,
      action: 'Save',
      onAction: _save,
      children: [
        Text(
          first
              ? 'Write what your bank and your card show now. From here on Dear Day counts by itself. Everything can be left out and changed later.'
              : 'Write what your bank and your card show now. Your entries stay as they are.',
          style: text.bodyLarge,
        ),
        const FieldLabel('Bank account'),
        amount('bank-now', 'Available now', available, (v) => available = v),
        const FieldLabel('Credit card'),
        amount('card-now', 'Available now', onCard, (v) => onCard = v),
        amount('card-limit', 'Limit', limit, (v) => limit = v),
        if (_cardSays case final says?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
            child: Semantics(liveRegion: true, child: Text(says, style: text.bodyMedium)),
          ),
        DayOfMonthField(
          name: 'card-due-day',
          label: 'The bill is due on day',
          help: 'You are reminded 3 days before, when something is owed.',
          value: dueDay,
          onChanged: (v, wrong) => _set('card-due-day', wrong, () => dueDay = v),
        ),
        if (first) ...[
          const FieldLabel('Salary'),
          amount('salary', 'Each month', salary, (v) => salary = v),
          DayOfMonthField(
            name: 'payday',
            label: 'It comes on day',
            help: 'It enters itself on that day, from the next one on.',
            value: payday,
            last: true,
            onChanged: (v, wrong) => _set('payday', wrong, () => payday = v),
          ),
          if (_marks && _halfSalary) const Missing('Write the day the salary comes'),
          const SizedBox(height: 14),
          Text('EMIs, rent and subscriptions can be added on the page afterwards.', style: text.bodyMedium),
        ],
      ],
    );
  }
}

/// A day from 1 to 31, to type or to write by hand.
class DayOfMonthField extends StatefulWidget {
  const DayOfMonthField({
    super.key,
    required this.name,
    required this.label,
    this.help,
    required this.value,
    required this.onChanged,
    this.last = false,
  });
  final String name, label;
  final String? help;
  final int? value;
  final void Function(int? value, bool wrong) onChanged;
  final bool last;

  @override
  State<DayOfMonthField> createState() => _DayOfMonthFieldState();
}

class _DayOfMonthFieldState extends State<DayOfMonthField> {
  late final _text = TextEditingController(text: widget.value?.toString() ?? '');
  bool _wrong = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _typed(String text) {
    final match = RegExp(r'^\s*(\d{1,2})\s*(st|nd|rd|th)?\s*$', caseSensitive: false).firstMatch(text);
    final day = match == null ? null : int.parse(match[1]!), good = day != null && day >= 1 && day <= 31;
    setState(() => _wrong = !good && text.trim().isNotEmpty);
    widget.onChanged(good ? day : null, _wrong);
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          stylusHandwritingEnabled: false, // PenWriting does this
          key: ValueKey(widget.name),
          controller: _text,
          keyboardType: const NumberOrPen(),
          inputFormatters: [LengthLimitingTextInputFormatter(6)],
          selectAllOnFocus: true,
          textInputAction: widget.last ? TextInputAction.done : TextInputAction.next,
          style: anek(21, weight: 650, color: s.ink),
          decoration: InputDecoration(labelText: widget.label, floatingLabelBehavior: FloatingLabelBehavior.always, hintText: '1 to 31'),
          onChanged: _typed,
        ),
        if (_wrong)
          const Missing('Write a day from 1 to 31.')
        else if (widget.help case final help?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(help, style: text.bodySmall),
          ),
      ],
    );
  }
}

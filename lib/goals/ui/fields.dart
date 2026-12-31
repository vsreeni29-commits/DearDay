import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/amount_field.dart';
import '../../app/controls.dart';
import '../../app/pen.dart';
import '../../core/day_time.dart';
import '../../money/state.dart' show dateProvider;
import '../../money/ui/money_form.dart' show Missing, dateLabel;
import '../../theme/sky.dart';
import '../rules/forecast.dart' show mostMonths;
import '../rules/words.dart';

/// Interest a year, to type or to write by hand: "8.5".
class RateField extends StatefulWidget {
  const RateField({super.key, required this.label, required this.value, required this.onChanged, this.help});
  final String label;
  final String? help;

  /// In thousandths of a percent.
  final int? value;
  final void Function(int? value, bool wrong) onChanged;

  @override
  State<RateField> createState() => _RateFieldState();
}

class _RateFieldState extends State<RateField> {
  late final _text = TextEditingController(text: widget.value == null ? '' : plainRate(widget.value!));
  bool _wrong = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), style = anek(21, weight: 650, color: s.ink);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          stylusHandwritingEnabled: false, // PenWriting does this
          key: const ValueKey('rate'),
          controller: _text,
          keyboardType: const NumberOrPen(decimal: true),
          inputFormatters: [LengthLimitingTextInputFormatter(10)],
          selectAllOnFocus: true,
          textInputAction: TextInputAction.next,
          style: style,
          decoration: InputDecoration(
            labelText: widget.label,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            suffixText: '%',
            suffixStyle: style.copyWith(color: s.soft),
          ),
          onChanged: (text) {
            final rate = parseRate(text);
            setState(() => _wrong = rate == null && text.trim().isNotEmpty);
            widget.onChanged(rate, _wrong);
          },
        ),
        if (_wrong)
          const Missing('Write a rate from 0 to 60, such as 8.5.')
        else if (widget.help case final help?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(help, style: Theme.of(context).textTheme.bodySmall),
          ),
      ],
    );
  }
}

/// Lets the owner choose a month from [first] on. Returns null when closed.
Future<int?> pickMonth(BuildContext context, {required int month, required int first}) {
  endTyping();
  return showDialog<int>(
    context: context,
    builder: (context) => _MonthPicker(month: month, first: first),
  );
}

class _MonthPicker extends StatefulWidget {
  const _MonthPicker({required this.month, required this.first});
  final int month, first;
  @override
  State<_MonthPicker> createState() => _MonthPickerState();
}

class _MonthPickerState extends State<_MonthPicker> {
  late int year = widget.month ~/ 12;

  @override
  Widget build(BuildContext context) {
    final last = widget.first + mostMonths - 1;
    Widget step(String key, String label, IconData icon, int by) {
      final to = year + by, there = to >= widget.first ~/ 12 && to <= last ~/ 12;
      return IconButton(
        key: ValueKey(key),
        onPressed: there ? () => setState(() => year = to) : null,
        icon: Icon(icon, size: 30),
        tooltip: label,
      );
    }

    return AlertDialog(
      scrollable: true,
      title: Row(
        children: [
          step('year-before', 'The year before', Icons.chevron_left_rounded, -1),
          Expanded(child: Text('$year', textAlign: TextAlign.center)),
          step('year-after', 'The year after', Icons.chevron_right_rounded, 1),
        ],
      ),
      content: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (var m = year * 12; m < (year + 1) * 12; m++)
            if (m >= widget.first && m <= last)
              PillChoice(
                key: ValueKey('pick-month-$m'),
                label: monthNames[m % 12].substring(0, 3),
                semanticLabel: monthLabel(m),
                selected: m == widget.month,
                onTap: () => Navigator.pop(context, m),
              ),
        ],
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
    );
  }
}

/// Asks for one amount, and for its day when there is one. It stays open until the amount is stored.
class AmountPanel extends ConsumerStatefulWidget {
  const AmountPanel({
    super.key,
    required this.title,
    required this.label,
    required this.save,
    this.note,
    this.amount,
    this.day,
    this.first,
    this.most,
    this.tooMuch,
    this.remove,
  });
  final String title, label;
  final String? note;
  final int? amount;

  /// The day that is proposed. Without one no day is asked for.
  final Day? day;

  /// Nothing before this day would count.
  final Day? first;

  /// More than this cannot be, and [tooMuch] says why.
  final int? most;
  final String? tooMuch;
  final Future<void> Function(int amount, Day day) save;

  /// Takes it away again, for something that is there already.
  final Future<void> Function()? remove;

  @override
  ConsumerState<AmountPanel> createState() => _AmountPanelState();
}

class _AmountPanelState extends ConsumerState<AmountPanel> {
  late int? amount = widget.amount;
  late final Day today = ref.read(dateProvider);
  late Day day = widget.day ?? today;
  bool _wrong = false, _marks = false, saving = false, _failed = false;

  bool get _none => _wrong || (amount ?? 0) == 0;
  bool get _tooMuch => widget.most != null && (amount ?? 0) > widget.most!;

  Future<void> _do(Future<void> Function() work) async {
    // Pressed twice, it would save twice and close what is under the form.
    if (saving) return;
    saving = true;
    final done = await stored(work);
    saving = false;
    if (!mounted) return;
    done ? Navigator.pop(context, true) : setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Panel(
      title: widget.title,
      problem: _failed ? notStored : null,
      action: 'Save',
      onAction: () => _none || _tooMuch ? setState(() => _marks = true) : _do(() => widget.save(amount!, day)),
      children: [
        if (widget.note case final note?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
            child: Text(note, style: text.bodyLarge),
          ),
        AmountField(
          name: 'goal-amount',
          label: widget.label,
          value: amount,
          big: true,
          last: true,
          onChanged: (v, wrong) => setState(() {
            amount = v;
            _wrong = wrong;
          }),
        ),
        if (_marks && _none && !_wrong) const Missing('Write how much it was.'),
        if (_tooMuch) Missing(widget.tooMuch ?? ''),
        if (widget.day != null) ...[
          const SizedBox(height: 14),
          FieldButton(
            key: const ValueKey('goal-day'),
            label: 'Day',
            value: day == today ? 'Today, ${dateLabel(day, today)}' : '${day.weekdayName} ${dateLabel(day, today)}',
            icon: Icons.calendar_today_rounded,
            onTap: () async {
              final d = await pickDay(context, day, first: widget.first, last: today);
              if (d != null && mounted) setState(() => day = d);
            },
          ),
        ],
        if (widget.remove case final remove?) ...[
          const SizedBox(height: 14),
          TextButton.icon(
            key: const ValueKey('goal-amount-remove'),
            onPressed: () => _do(remove),
            icon: Icon(Icons.delete_rounded, color: Theme.of(context).colorScheme.error),
            label: Text('Delete', style: anek(18, weight: 700, color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ],
    );
  }
}

/// What a form works out while it is filled in, or what is still wrong.
class Outcome extends StatelessWidget {
  const Outcome({super.key, required this.main, this.more, this.good = true, this.problem = false});
  final String main;
  final String? more;

  /// Whether there is a result to be glad about.
  final bool good, problem;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), ink = good ? s.goldInk : s.ink;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: good ? s.gold : null,
          border: good ? null : Border.all(color: problem ? Theme.of(context).colorScheme.error : s.soft, width: 2),
          borderRadius: BorderRadius.circular(24),
        ),
        child: LayoutBuilder(
          builder: (context, box) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                main,
                key: const ValueKey('outcome'),
                style: wholeWords(
                  context,
                  main,
                  good ? anek(26, weight: 750, width: 108, color: ink, height: 1.1) : anek(18, weight: 600, color: ink, height: 1.3),
                  box.maxWidth,
                ),
              ),
              if (more case final words?) ...[
                const SizedBox(height: 4),
                Text(
                  words,
                  key: const ValueKey('outcome-more'),
                  style: anek(17, weight: 500, color: ink, height: 1.3),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

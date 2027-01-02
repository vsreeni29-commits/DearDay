import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/amount_field.dart';
import '../../app/controls.dart';
import '../../app/pen.dart';
import '../../app/press.dart';
import '../../core/day_time.dart';
import '../../money/rules/money.dart';
import '../../money/rules/repeats.dart' show Repeat;
import '../../money/state.dart' show balancesProvider, bookProvider, dateProvider;
import '../../money/store.dart' show Book;
import '../../money/ui/money_form.dart' show Missing, dateLabel;
import '../../theme/sky.dart';
import '../rules/forecast.dart';
import '../rules/link.dart' show eachMonth;
import '../rules/words.dart';
import '../state.dart';
import '../store.dart';

/// Interest a year, to type or to write by hand: "8.5".
class RateField extends StatefulWidget {
  const RateField({super.key, this.name = 'rate', required this.label, required this.value, required this.onChanged, this.help});

  /// The key of the field itself.
  final String name;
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
          key: ValueKey(widget.name),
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
  const Outcome({super.key, this.name = 'outcome', required this.main, this.more, this.good = true, this.problem = false});

  /// The key of the words.
  final String name;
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
                key: ValueKey(name),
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
                  key: ValueKey('$name-more'),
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

/// Says that a month is too early, and offers the first one that is possible.
class TooEarly extends StatelessWidget {
  const TooEarly({super.key, required this.by, required this.earliest, required this.onTake});
  final int by;
  final int? earliest;
  final ValueChanged<int> onTake;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Outcome(
        main: '${monthLabel(by)} is not possible with what is left.',
        more: earliest == null ? 'Nothing is left for it at the moment.' : 'With all of that, ${monthLabel(earliest!)} is the earliest.',
        good: false,
        problem: true,
      ),
      if (earliest case final month?) ...[
        const SizedBox(height: 10),
        OutlinedButton(key: const ValueKey('take-earliest'), onPressed: () => onTake(month), child: Text('Take ${monthLabel(month)}')),
      ],
    ],
  );
}

/// What a goal means for the money that is left: "₹5,000 a month is still free after that." Null when Money knows of no salary.
String? fits(GoalPlan plan, Track track) {
  if (!(plan.room?.known ?? false)) return null;
  final next = monthNames[(monthOf(plan.today) + 1) % 12];
  if (track.tight case final left?) {
    return '${left == 0 ? 'In $next nothing is left for it.' : 'In $next only ${rupees(left)} is left for it.'} That is counted in.';
  }
  final free = eachMonth(plan).free;
  return free > 0
      ? '${rupees(free)} a month is still free after that.'
      : free == 0
      ? 'That is all that is left each month.'
      : null;
}

/// What the forms of goals and loans have in common: what is known when they open, and what everyday life costs.
mixin GoalForm<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  late final Day today = ref.read(dateProvider);
  late final Book book = ref.read(bookProvider).value ?? const Book();
  late final GoalBook goals = ref.read(goalBookProvider).value ?? const GoalBook();
  late GoalPlan plan = ref.read(goalPlanProvider) ?? goals.plan(book, today);

  /// Until Money knows a whole month, only the owner can say what everyday life costs. Without it too much would be promised.
  late final bool _unknown = goals.rough == null && (plan.room?.known ?? false) && goals.everyday(book, today).average == null;
  int? _usual;

  Future<void> saveUsual(GoalStore store) async {
    if (_usual != null) await store.setEveryday(_usual);
  }

  /// Asks for it once. [set] is how the form takes a change.
  List<Widget> usualField(void Function(String what, bool wrong, VoidCallback change) set) => [
    if (_unknown) ...[
      const FieldLabel('What do you usually spend in a month?'),
      AmountField(
        name: 'goal-usual',
        label: 'Besides recurring payments',
        value: _usual,
        onChanged: (v, wrong) => set('usual', wrong, () {
          _usual = v;
          plan = goals.guessing(v).plan(book, today);
        }),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
        child: Text(
          'Food, petrol, shopping and everything else that does not repeat, also by credit card. A guess is enough. '
          'Once Money knows a whole month, the app takes what you really spent.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    ],
  ];
}

/// Without a salary the app cannot know how much is left.
class NoSalary extends StatelessWidget {
  const NoSalary(this.plan, {super.key});
  final GoalPlan plan;

  @override
  Widget build(BuildContext context) => plan.room?.known ?? false
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(
            'Money does not know your salary yet. Add it there, and the app checks whether that much is left.',
            key: const ValueKey('no-salary'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        );
}

/// The recurring payments of Money, to choose the one that belongs to a goal.
class PaymentPills extends StatefulWidget {
  const PaymentPills({
    super.key,
    required this.name,
    required this.all,
    required this.none,
    required this.value,
    required this.clear,
    required this.onChanged,
  });

  /// The keys are this name with the number of the payment behind it.
  final String name;
  final List<Repeat> all;

  /// What it is called when it is none of them.
  final String none;
  final Repeat? value;

  /// Whether it is clear what is meant, so that no payment means none.
  final bool clear;
  final ValueChanged<Repeat?> onChanged;

  @override
  State<PaymentPills> createState() => _PaymentPillsState();
}

class _PaymentPillsState extends State<PaymentPills> {
  static const _few = 6;
  late bool _more = widget.all.length <= _few + 1 || widget.all.indexWhere((r) => r.id == widget.value?.id) >= _few;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final r in _more ? widget.all : widget.all.take(_few))
        PillChoice(
          key: ValueKey('${widget.name}-${r.id}'),
          label: '${r.title}, ${rupees(r.amount)}',
          selected: widget.value?.id == r.id,
          onTap: () => widget.onChanged(r),
        ),
      if (!_more)
        PillChoice(
          key: ValueKey('${widget.name}-more'),
          label: '${widget.all.length - _few} more',
          selected: false,
          onTap: () => setState(() => _more = true),
        ),
      PillChoice(
        key: ValueKey('${widget.name}-new'),
        label: widget.none,
        selected: widget.clear && widget.value == null,
        onTap: () => widget.onChanged(null),
      ),
    ],
  );
}

/// How much of the bank account can go to a goal. Null when Money does not know what is in it.
int? freeInBank(WidgetRef ref, {required int aside}) {
  final available = ref.read(balancesProvider).available;
  return available == null ? null : (available - aside).clamp(0, available < 0 ? 0 : available);
}

/// Asks how much of the bank account goes to a goal today.
class BankField extends ConsumerWidget {
  const BankField({super.key, required this.name, required this.label, required this.aside, required this.value, required this.onChanged});
  final String name, label;

  /// What is set aside for other goals.
  final int aside;
  final int? value;
  final void Function(int? value, bool wrong) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = ref.watch(balancesProvider).available, free = freeInBank(ref, aside: aside);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmountField(name: name, label: label, value: value, onChanged: onChanged),
        if (free != null && (value ?? 0) > free) Missing('Only ${rupees(free)} is free.'),
        if (free != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              aside == 0
                  ? '${rupees(free)} is in your bank account. Take as much of it as you like.'
                  : '${rupees(available!)} is in your bank account, and ${rupees(aside)} of it is set aside for other goals. '
                        '${rupees(free)} is free.',
              key: const ValueKey('bank-free'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// One of several ways, with what it leads to.
class WayTile extends StatelessWidget {
  const WayTile({
    super.key,
    required this.name,
    required this.title,
    required this.main,
    this.more,
    required this.selected,
    required this.onTap,
  });

  /// The key of the words.
  final String name;
  final String title, main;
  final String? more;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), ink = selected ? s.goldInk : s.ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MergeSemantics(
        child: Semantics(
          selected: selected,
          child: Material(
            color: selected ? s.gold : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: selected ? s.gold : s.soft, width: 2),
            ),
            child: Press(
              onTap: onTap,
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1, right: 12),
                      child: Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, size: 24, color: ink),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: anek(18, weight: selected ? 650 : 550, color: ink, height: 1.25),
                          ),
                          Text(
                            main,
                            key: ValueKey('$name-main'),
                            style: anek(21, weight: 750, color: ink, height: 1.25),
                          ),
                          if (more case final words?)
                            Text(
                              words,
                              key: ValueKey('$name-more'),
                              style: anek(16, weight: 500, color: ink, height: 1.3),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/amount_field.dart';
import '../../app/controls.dart';
import '../../app/press.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../core/db/database.dart' show newId;
import '../../goals/rules/goal.dart' show Goal, Loan;
import '../../goals/state.dart' show goalOfPayment;
import '../../theme/sky.dart';
import '../rules/categories.dart';
import '../rules/ledger.dart';
import '../rules/money.dart';
import '../rules/repeats.dart';
import '../rules/sentence.dart';
import '../state.dart';
import '../store.dart';
import 'categories_panel.dart';

/// "5 January", with the year when it is another one.
String dateLabel(Day day, Day today) => day.year == today.year ? day.label : '${day.label} ${day.year}';

const _often = {0: 'Once', 1: 'Every month', 3: 'Every 3 months', 6: 'Every 6 months', 12: 'Every year'};

/// "Every month on the 5th"
String oftenLabel(Repeat r) {
  final d = r.dayOfMonth, end = d >= 29 ? ', or on the last day of a shorter month' : '';
  final th = d % 10 == 1 && d != 11
      ? 'st'
      : d % 10 == 2 && d != 12
      ? 'nd'
      : d % 10 == 3 && d != 13
      ? 'rd'
      : 'th';
  return '${_often[r.every]} on the $d$th$end';
}

/// One form for everything that can happen to the money, so what was spoken, typed or came due is always checked the same way.
/// Returns true when the owner wants to say it again.
class MoneyForm extends ConsumerStatefulWidget {
  const MoneyForm.add({super.key, this.every = 0, this.way = Way.out})
    : editing = null,
      repeat = null,
      due = null,
      draft = null,
      sentence = null,
      bill = null;
  const MoneyForm.check(Draft this.draft, String this.sentence, {super.key})
    : every = 0,
      editing = null,
      repeat = null,
      due = null,
      bill = null,
      way = null;
  const MoneyForm.change(Entry this.editing, {super.key})
    : every = 0,
      repeat = null,
      due = null,
      draft = null,
      sentence = null,
      bill = null,
      way = null;

  /// One date of a repeat, with an amount or a day that only the owner knows.
  const MoneyForm.due(Due this.due, {super.key})
    : every = 0,
      editing = null,
      repeat = null,
      draft = null,
      sentence = null,
      bill = null,
      way = null;
  MoneyForm.repeat(Repeat this.repeat, {super.key})
    : every = repeat.every,
      editing = null,
      due = null,
      draft = null,
      sentence = null,
      bill = null,
      way = null;

  /// The card bill, with what is owed.
  const MoneyForm.bill(int this.bill, {super.key})
    : every = 0,
      editing = null,
      repeat = null,
      due = null,
      draft = null,
      sentence = null,
      way = null;

  final int every;

  /// Which way a new entry goes. It can be changed in the form.
  final Way? way;
  final Entry? editing;
  final Repeat? repeat;
  final Due? due;
  final Draft? draft;
  final String? sentence;
  final int? bill;

  @override
  ConsumerState<MoneyForm> createState() => _MoneyFormState();
}

class _MoneyFormState extends ConsumerState<MoneyForm> {
  late final Day today = ref.read(dateProvider);
  late final Book book = ref.read(bookProvider).value ?? const Book();
  late final DateTime _now = ref.read(nowSource)();
  late final _title = TextEditingController(text: title);
  final _amountKey = GlobalKey(), _sideKey = GlobalKey(), _categoryKey = GlobalKey();

  Repeat? get _model => widget.repeat ?? widget.due?.repeat;

  /// The next date of the repeat being changed, as it is without a change.
  late final Due? _next = widget.repeat == null ? null : book.next(widget.repeat!, today);

  late int? amount = widget.bill ?? widget.editing?.amount ?? _model?.amount ?? widget.draft?.amount;
  late Kind kind = widget.bill != null ? Kind.bill : widget.editing?.kind ?? _model?.kind ?? widget.draft?.kind ?? _usual(widget.way);
  late Side? side = widget.editing?.side ?? _model?.side ?? widget.draft?.side;
  late String title = widget.editing?.title ?? _model?.title ?? widget.draft?.title ?? '';

  /// What the owner chose, and what the words speak of until then.
  late String? _chosen = widget.editing?.category ?? _model?.category;
  late String? _guess = widget.draft?.category;
  late Day day =
      widget.editing?.day ??
      widget.draft?.day ??
      _next?.day ??
      (widget.due == null || !widget.due!.repeat.varies || widget.due!.day > today ? today : widget.due!.day);
  late int? minute = widget.editing != null
      ? widget.editing!.minute
      : widget.draft != null
      ? widget.draft!.minute
      : widget.due != null && day != today
      ? null
      : _now.hour * 60 + _now.minute;
  late bool _timeChosen = widget.editing != null || widget.draft?.isNow == false;
  late int every = widget.every;
  late Day? until = widget.repeat?.until;
  late bool varies = widget.repeat?.varies ?? false;

  /// Says what is missing. From the start for a sentence, otherwise once the owner wanted to save.
  late bool _marks = widget.draft != null;
  bool _wrong = false, saving = false, _failed = false;

  static Kind _usual(Way? way) => way == Way.into ? Kind.income : Kind.spent;

  bool get _repeats => every > 0;

  /// The goal that this recurring payment belongs to, and its name when it is a loan. Then the loan says when the last EMI is.
  Goal? get _goal => ref.read(goalOfPayment)[widget.repeat?.id];
  String? get _loan => switch (_goal) {
    Loan(:final name) => name,
    _ => null,
  };

  /// Belongs to a goal, so only how much and when can change here.
  bool get _forGoal => widget.editing?.goal != null;
  String? get category => kind == Kind.bill ? billCategory : _chosen ?? _guess;
  bool get _noAmount => _wrong || amount == null || amount == 0;
  bool get _noSide => kind.hasSide && side == null;
  bool get _noCategory => category == null;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _typed(String text) => setState(() {
    title = text;
    final words = text.trim().toLowerCase(), known = book.known[words];
    final before = known != null && book.categories.any((c) => c.id == known && fits(c, kind)) ? known : null;
    _guess = before ?? categoryFor(text, kind, book.categories);
  });

  void _setKind(Kind to) => setState(() {
    kind = to;
    if (to == Kind.bill || to == Kind.refund) every = 0;
    bool stays(String? id) => id != null && book.categories.any((c) => c.id == id && fits(c, to));
    if (!stays(_chosen)) _chosen = null;
    if (!stays(_guess)) _guess = categoryFor(title, to, book.categories);
  });

  Entry _entry(String id) => Entry(
    id: id,
    day: day,
    minute: minute,
    kind: kind,
    amount: amount!,
    side: side ?? Side.debit,
    category: category!,
    title: title.trim(),
    repeat: widget.editing?.repeat ?? widget.due?.repeat.id,
    goal: widget.editing?.goal,
  );

  late final _id = widget.repeat?.id ?? widget.editing?.id ?? newId();

  /// The repeat as it stands in the form.
  Repeat get _repeat {
    final old = widget.repeat;
    // A new date counts from the day it was chosen for. Everything before stays as it was.
    final moved = old == null || every != old.every || day != _next?.day;
    return Repeat(
      id: _id,
      title: title.trim().isEmpty ? (category == null ? '' : book.category(category!).name) : title.trim(),
      category: category ?? otherCategory,
      kind: kind,
      amount: amount ?? 0,
      side: kind.hasSide ? side ?? Side.debit : Side.debit,
      dayOfMonth: moved ? day.dayOfMonth : old.dayOfMonth,
      every: every,
      month: moved ? monthOf(day) : old.month,
      since: !moved
          ? old.since
          : old != null && day < today
          ? today
          : day,
      until: until,
      last: until == old?.until ? old?.last : null,
      varies: varies,
    );
  }

  Future<void> _save() async {
    // Pressed twice, it would save twice and close what is under the form.
    if (saving) return;
    if (_noAmount || _noSide || _noCategory) {
      setState(() => _marks = true);
      final first = _noAmount
          ? _amountKey
          : _noSide
          ? _sideKey
          : _categoryKey;
      await Scrollable.ensureVisible(first.currentContext!, alignment: .2, duration: const Duration(milliseconds: 200));
      return;
    }
    saving = true;
    var done = false;
    final ok = await stored(() async => done = _repeats ? await _saveRepeat() : await _saveEntry());
    saving = false;
    if (!mounted) return;
    if (ok && done) {
      // What was just saved is to be seen.
      ref.read(wayProvider.notifier).reveal(kind.way);
      return Navigator.pop(context);
    }
    setState(() => _failed = !ok);
  }

  static const _same = {true: 'It is the same', false: 'It is another one'};

  Future<bool?> _askSame(Entry there, String body) => askChoice(
    context,
    title: 'Is this the same?',
    body: '${there.title.isEmpty ? there.kind.label : there.title}, ${rupees(there.amount)}, $body',
    answers: _same,
  );

  /// False when the owner went back to the form.
  Future<bool> _saveEntry() async {
    final store = ref.read(moneyStore), e = _entry(_id);
    if (widget.due case final due?) {
      await store.settle(due, e);
      return true;
    }
    if (widget.editing == null) {
      final twin = twinOf(e, book.entries, [for (final r in book.repeats) (repeat: r, used: book.usedOf(r))], today);
      if (twin != null) {
        final root = Navigator.of(context).context, old = twin.entry, due = twin.due;
        final same = old != null
            ? await _askSame(old, 'is there already, on ${old.day.shortLabel}.')
            : await _askSame(due!.entry(''), 'enters itself on ${due.day.shortLabel}.');
        if (same == null) return false;
        if (same && old != null) {
          await store.save(_with(old, amount: e.amount));
          if (root.mounted) say(root, 'Kept once, with ${rupees(e.amount)}.');
          return true;
        }
        if (same) {
          await store.settle(due!, _with(e, repeat: due.repeat.id));
          return true;
        }
      }
    }
    await store.save(e);
    return true;
  }

  static Entry _with(Entry e, {int? amount, String? repeat}) => Entry(
    id: e.id,
    day: e.day,
    minute: e.minute,
    kind: e.kind,
    amount: amount ?? e.amount,
    side: e.side,
    category: e.category,
    title: e.title,
    repeat: repeat ?? e.repeat,
    goal: e.goal,
  );

  Future<bool> _saveRepeat() async {
    final store = ref.read(moneyStore), r = _repeat, there = <Due, String>{};
    if (widget.repeat == null) {
      for (final due in dueBy(r, const {}, today)) {
        final made = madeByHand(due, book.entries.where((e) => !there.containsValue(e.id)));
        if (made == null) continue;
        final same = await _askSame(made, 'is there already, on ${made.day.shortLabel}. Is it the one for ${due.day.shortLabel}?');
        if (same == null) return false;
        if (same) there[due] = made.id;
      }
    }
    await store.saveRepeat(r, there: there);
    await store.enterDue(today);
    return true;
  }

  Future<void> _delete() async {
    if (saving) return;
    saving = true;
    final root = Navigator.of(context).context, store = ref.read(moneyStore), e = widget.editing!;
    final gone = await stored(() => store.remove(e.id));
    saving = false;
    if (!mounted || !root.mounted) return;
    if (!gone) return setState(() => _failed = true);
    Navigator.pop(context);
    say(root, 'Deleted: ${e.title.isEmpty ? e.kind.label : e.title}, ${rupees(e.amount)}', undo: () => store.save(e));
  }

  Future<void> _leaveOut(Due due) async {
    if (saving) return;
    saving = true;
    final root = Navigator.of(context).context, store = ref.read(moneyStore);
    final left = await stored(() => store.settle(due, null));
    saving = false;
    if (!mounted || !root.mounted) return;
    if (!left) return setState(() => _failed = true);
    Navigator.pop(context);
    say(root, '${due.repeat.title} on ${due.day.label} is left out.', undo: () => store.unsettle(due));
  }

  Future<void> _end() async {
    final r = widget.repeat!, root = Navigator.of(context).context;
    final sure = await askChoice(
      context,
      title: 'End ${r.title}?',
      body: switch (_goal) {
        null => 'It will not enter itself any more.',
        Loan(:final name) => 'It will not enter itself any more. $name stays in Goals, but no EMI is counted until you put it back there.',
        Goal(:final name) => 'It will not enter itself any more. $name stays in Goals, but nothing goes to it by itself any more.',
      },
      answers: const {true: 'End it, keep its entries'},
    );
    if (sure != true || saving) return;
    saving = true;
    final ended = await stored(() => ref.read(moneyStore).removeRepeat(r.id));
    saving = false;
    if (!mounted || !root.mounted) return;
    if (!ended) return setState(() => _failed = true);
    Navigator.pop(context);
    say(root, '${r.title} has ended.');
  }

  /// Closes this form and opens [next] in its place.
  void _instead(Widget next) {
    final root = Navigator.of(context).context;
    Navigator.pop(context);
    openPanel<void>(root, next);
  }

  Future<void> _pickDay() async {
    final d = await pickDay(context, day);
    if (d == null || !mounted) return;
    setState(() {
      day = d;
      // The time of now does not belong to another day.
      if (!_timeChosen) minute = d == today ? _now.hour * 60 + _now.minute : null;
    });
  }

  Future<void> _pickMinute() async {
    final m = await pickTime(context, minute ?? _now.hour * 60 + _now.minute, help: 'When was it?');
    if (m == null || !mounted) return;
    setState(() {
      minute = m;
      _timeChosen = true;
    });
  }

  String _when() {
    if (minute == null) return 'Not known';
    if (!_timeChosen && day == today) return 'Now, ${clock(minute!)}';
    return clock(minute!);
  }

  String _dayName(Day d) {
    final name = d == today
        ? 'Today, '
        : d == today.add(-1)
        ? 'Yesterday, '
        : '${d.weekdayName} ';
    return '$name${dateLabel(d, today)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), text = Theme.of(context).textTheme, draft = widget.draft, old = widget.repeat;
    final fresh = widget.editing == null && widget.due == null && old == null && widget.bill == null;
    // Set up anew when categories were changed on the way.
    final all = (ref.watch(bookProvider).value ?? book).categories;
    final kinds = [
      for (final k in Kind.values)
        if (k.way == kind.way && (!_repeats || k == Kind.spent || k == Kind.income)) k,
    ];
    return Panel(
      title: old != null
          ? old.title
          : widget.due != null
          ? widget.due!.repeat.title
          : widget.bill != null
          ? 'Card bill paid'
          : draft != null
          ? 'Is this right?'
          : _repeats
          ? 'What repeats'
          : widget.editing == null
          ? 'New entry'
          : _forGoal
          ? title
          : 'Change entry',
      trailing: draft == null
          ? null
          : IconButton(
              key: const ValueKey('say-again'),
              onPressed: () => Navigator.pop(context, true),
              icon: Icon(ref.watch(platformProvider).speech.available ? Icons.mic_rounded : Icons.edit_rounded, size: 26),
              tooltip: ref.watch(platformProvider).speech.available ? 'Say it again' : 'Write it again',
            ),
      problem: _failed ? notStored : null,
      action: 'Save',
      onAction: _save,
      children: [
        if (widget.sentence case final words?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
            child: Text('“$words”', style: text.bodyLarge!.copyWith(color: s.soft)),
          ),
        if (_forGoal)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
            child: Text('It belongs to Goals. What you change here counts there too.', style: text.bodyLarge),
          )
        else if (widget.due == null && widget.bill == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final w in Way.values)
                  PillChoice(
                    key: ValueKey('way-${w.name}'),
                    label: w.label,
                    selected: kind.way == w,
                    onTap: () => kind.way == w ? null : _setKind(_usual(w)),
                  ),
              ],
            ),
          ),
        AmountField(
          key: _amountKey,
          name: 'amount',
          label: 'Amount',
          big: true,
          value: amount,
          onChanged: (v, wrong) => setState(() {
            amount = v;
            _wrong = wrong;
          }),
        ),
        if (draft != null && draft.amounts.length > 1 && amount == null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Pills<int>(
              options: {for (final a in draft.amounts) a: rupees(a)},
              value: null,
              onChanged: (a) => setState(() => amount = a),
            ),
          ),
        if (_marks && _noAmount && !_wrong) const Missing('Write the amount'),
        if (varies)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text('What it was last time.', style: text.bodySmall),
          ),
        if (widget.due == null && widget.bill == null && !_forGoal && kinds.length > 1) ...[
          const FieldLabel('What was it?'),
          Pills<Kind>(options: {for (final k in kinds) k: k.label}, value: kind, onChanged: _setKind),
        ],
        if (kind.hasSide && !_forGoal) ...[
          FieldLabel(kind == Kind.refund ? 'Where did it go back to?' : 'Paid with', key: _sideKey),
          Pills<Side>(options: {for (final x in Side.values) x: x.label}, value: side, onChanged: (x) => setState(() => side = x)),
          if (draft?.cash ?? false)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Cash was counted when you took it from the bank, as Cash. Save this only if it was not.',
                style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          if (_marks && _noSide) const Missing('Choose debit or credit card'),
        ],
        if (kind != Kind.bill && !_forGoal) ...[
          FieldLabel(kind == Kind.income ? 'Where is it from?' : 'What for?'),
          Named(
            kind == Kind.income ? 'Where is it from?' : 'What for?',
            child: TextField(
              stylusHandwritingEnabled: false, // PenWriting does this
              key: const ValueKey('what-for'),
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(80)],
              style: anek(21, weight: 650, color: s.ink),
              decoration: InputDecoration(hint: Hint(kind == Kind.income ? 'Salary' : 'Lunch, petrol, new shoes')),
              onChanged: _typed,
            ),
          ),
          SizedBox(key: _categoryKey, height: 12),
          CategoryPills(categories: all, kind: kind, value: category, onChanged: (id) => setState(() => _chosen = id)),
          if (_marks && _noCategory) const Missing('Choose what kind it is'),
        ],
        const SizedBox(height: 22),
        if (_repeats)
          FieldButton(
            key: const ValueKey('money-day'),
            label: old == null ? 'First on' : 'Next on',
            value: _dayName(day),
            icon: Icons.calendar_today_rounded,
            onTap: _pickDay,
          )
        else
          Pair(
            FieldButton(
              key: const ValueKey('money-day'),
              label: 'Day',
              value: _dayName(day),
              icon: Icons.calendar_today_rounded,
              onTap: _pickDay,
            ),
            FieldButton(key: const ValueKey('money-time'), label: 'Time', value: _when(), icon: Icons.schedule_rounded, onTap: _pickMinute),
          ),
        if ((draft?.halfUnsaid ?? false) && minute == draft!.minute)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('You did not say am or pm. Press the time to change it.', style: text.bodyMedium),
          ),
        if ((fresh || old != null) && (kind == Kind.spent || kind == Kind.income)) ...[
          const FieldLabel('How often?'),
          Pills<int>(
            options: {
              for (final MapEntry(:key, :value) in _often.entries)
                if (old == null || key > 0) key: value,
            },
            value: every,
            onChanged: (n) => setState(() => every = n),
          ),
        ],
        if (_repeats) ..._repeatFields(context),
        if (widget.editing case final e?) ...[
          const SizedBox(height: 18),
          if (book.repeats.where((r) => r.id == e.repeat).firstOrNull case final r?) ...[
            Text('This entered itself. What you change here changes only this one.', style: text.bodyMedium),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _instead(MoneyForm.repeat(r)),
              icon: const Icon(Icons.autorenew_rounded),
              label: const Text('Change every one from now on'),
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton.icon(onPressed: _delete, icon: const Icon(Icons.delete_outline_rounded), label: const Text('Delete')),
        ],
      ],
    );
  }

  List<Widget> _repeatFields(BuildContext context) {
    final text = Theme.of(context).textTheme, old = widget.repeat, r = _repeat;
    final used = old == null ? const <int>{} : book.usedOf(old);
    final now = varies || amount == null ? const <Due>[] : dueBy(r, used, today), next = nextDue(r, used, today.add(1));
    final waits = varies
        ? 'Each time it waits at the top of the page until you say how much it was.'
        : 'It enters itself, you need not do anything.';
    return [
      const SizedBox(height: 14),
      SwitchListTile(
        key: const ValueKey('varies'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        title: Text('The amount changes each time', style: text.titleMedium),
        subtitle: Text('Such as electricity', style: text.bodySmall),
        value: varies,
        onChanged: (v) => setState(() => varies = v),
      ),
      const SizedBox(height: 10),
      if (_loan case final loan?)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Text(
            old?.until == null || old?.last == null
                ? 'It pays $loan in Goals.'
                : 'It pays $loan in Goals and ends with it: the last one is ${rupees(old!.last!)} on ${dateLabel(old.until!, today)}.',
            key: const ValueKey('until-goal'),
            style: text.bodyLarge,
          ),
        )
      else ...[
        if (_goal case final goal?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
            child: Text('It goes to ${goal.name} in Goals.', key: const ValueKey('goes-to'), style: text.bodyLarge),
          ),
        FieldButton(
          key: const ValueKey('money-until'),
          label: 'Last on',
          value: until == null ? 'It goes on' : dateLabel(until!, today),
          icon: Icons.event_busy_rounded,
          onTap: () async {
            final d = await pickDay(context, until ?? day, first: day);
            if (d != null && mounted) setState(() => until = d);
          },
        ),
      ],
      if (until != null && _loan == null)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(onPressed: () => setState(() => until = null), child: const Text('No last day')),
        ),
      const SizedBox(height: 14),
      Semantics(
        liveRegion: true,
        child: Text(
          [
            '${oftenLabel(r)}. $waits',
            if (now.length == 1) 'Saving enters the one for ${dateLabel(now.single.day, today)}.',
            if (now.length > 1)
              'Saving enters ${now.length}, from ${dateLabel(now.first.day, today)} to ${dateLabel(now.last.day, today)}.',
            next == null ? 'None comes after that.' : 'Next on ${dateLabel(next.day, today)}.',
          ].join(' '),
          style: text.bodyMedium,
        ),
      ),
      if (old != null) ...[
        const SizedBox(height: 18),
        if (_next case final due?) ...[
          FieldLabel('Only the one on ${dateLabel(due.day, today)}'),
          OutlinedButton.icon(
            onPressed: () => _instead(MoneyForm.due(due)),
            icon: const Icon(Icons.event_available_rounded),
            label: const Text('It came on another day'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _leaveOut(due),
            icon: const Icon(Icons.event_busy_rounded),
            label: const Text('Leave this one out'),
          ),
        ],
        const FieldLabel('All of them'),
        OutlinedButton.icon(onPressed: _end, icon: const Icon(Icons.stop_circle_outlined), label: const Text('End it')),
      ],
    ];
  }
}

/// Something that has to be filled in before saving.
class Missing extends StatelessWidget {
  const Missing(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Text(text, style: anek(18, weight: 650, color: Theme.of(context).colorScheme.error)),
    ),
  );
}

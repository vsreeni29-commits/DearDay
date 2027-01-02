import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/press.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/model.dart';
import '../rules/schedule.dart';
import 'details_form.dart';

/// "Every day", "Monday to Friday", or "Mon, Wed and Fri".
String weekdaysLabel(int weekdays) {
  if (weekdays == Repeat.everyDay) return 'Every day';
  if (weekdays == Repeat.mondayToFriday) return 'Monday to Friday';
  if (weekdays == Repeat.weekend) return 'Saturday and Sunday';
  final names = [
    for (var i = 0; i < 7; i++)
      if (weekdays & 1 << i != 0) weekdayNames[i],
  ];
  if (names.isEmpty) return 'No days';
  if (names.length == 1) return 'Every ${names.single}';
  final short = [for (final n in names) n.substring(0, 3)];
  return '${short.take(short.length - 1).join(', ')} and ${short.last}';
}

/// "Monday to Friday until 31 January"
String repeatLabel(Repeat r, Day today) => [
  weekdaysLabel(r.weekdays),
  if (r.from > today) 'from ${r.from.shortLabel}',
  if (r.until != null) 'until ${r.until!.shortLabel}',
].join(' ');

/// Makes a new routine, or changes [routine].
class RoutineEditor extends ConsumerStatefulWidget {
  const RoutineEditor({super.key, this.routine, this.first, this.from});
  final Routine? routine;

  /// An activity to start a new routine with.
  final Details? first;
  final Day? from;

  @override
  ConsumerState<RoutineEditor> createState() => _RoutineEditorState();
}

class _RoutineEditorState extends ConsumerState<RoutineEditor> {
  late final today = ref.read(todayProvider);
  late final _name = TextEditingController(text: widget.routine?.name);
  late String emoji = widget.routine?.emoji ?? '🔁';
  late Repeat repeat = widget.routine?.spans.lastOrNull ?? Repeat(from: widget.from ?? today, weekdays: Repeat.everyDay);
  late final Repeat before = repeat;
  late bool _ownEmoji = widget.routine != null;
  late final _days = TextEditingController(text: _daysLeft);

  /// Activities of a routine that is not saved yet.
  late final drafts = [?widget.first];
  bool saving = false;

  Routine? get routine => widget.routine;
  bool get isNew => routine == null;

  late final started = !isNew && routine!.spans.any((r) => r.from < today);

  /// Days are counted from the first day, or from today once the routine has started.
  Day get _countFrom => started ? today : repeat.from;
  String get _daysLeft => repeat.until == null || repeat.until! < _countFrom ? '' : '${repeat.until!.number - _countFrom.number + 1}';

  void _setDates({Day? from, required Day? until}) {
    setState(() => repeat = Repeat(from: from ?? repeat.from, until: until, weekdays: repeat.weekdays));
    if (_days.text != _daysLeft) _days.text = _daysLeft;
  }

  @override
  void dispose() {
    _name.dispose();
    _days.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final store = ref.read(activityStore);
    final name = _name.text.trim();
    var choices = const <String, bool>{};
    if (isNew || repeat != before) {
      final data = await store.read(today, today);
      final others = [
        for (final r in data.routines)
          if (r.spans.isNotEmpty) r,
      ];
      // A changed schedule starts today, so only days from today on can clash.
      final ahead = repeat.from < today ? Repeat(from: today, until: repeat.until, weekdays: repeat.weekdays) : repeat;
      final clashes = findClashes(ahead, others, self: routine?.id);
      if (clashes.isNotEmpty) {
        if (!mounted) return;
        final answer = await openPanel<Map<String, bool>>(
          context,
          _ClashQuestion(
            name: name,
            clashes: clashes,
            chosen: {
              for (final t in data.takeovers)
                if (t.winner == routine?.id) t.loser: true,
            },
          ),
        );
        if (answer == null) return;
        choices = answer;
      }
    }
    setState(() => saving = true);
    final String id;
    if (isNew) {
      id = await store.createRoutine(name: name, emoji: emoji, repeat: repeat, items: drafts);
    } else {
      id = routine!.id;
      if (repeat == before) {
        await store.renameRoutine(id, name: name, emoji: emoji);
      } else {
        await store.updateRoutine(id, name: name, emoji: emoji, repeat: repeat, today: today);
      }
    }
    for (final MapEntry(:key, :value) in choices.entries) {
      await store.setTakeover(winner: id, loser: key, on: value);
    }
    if (drafts.any((d) => d.lead != null) && mounted) await askForReminders(context, ref);
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _editItem(Details? d, {RoutineItem? item, int? draft}) async {
    final result = await openPanel<Details>(
      context,
      _ItemEditor(
        value:
            d ??
            Details(
              name: '',
              emoji: defaultEmoji,
              colour: drafts.length % activityColours,
              start: drafts.isEmpty ? 480 : drafts.map((x) => x.end).reduce((a, b) => a > b ? a : b),
              length: 30,
            ),
        isNew: d == null,
      ),
    );
    if (result == null) return;
    final store = ref.read(activityStore);
    if (item != null) {
      await store.editSeries(item, result, from: _changesFrom(item));
    } else if (!isNew) {
      await store.addToRoutine(routine!.id, result, from: today);
    } else {
      setState(() => draft == null ? drafts.add(result) : drafts[draft] = result);
      return;
    }
    if (result.lead != null && mounted) await askForReminders(context, ref);
  }

  Day _changesFrom(RoutineItem item) => item.from != null && item.from! > today ? item.from! : today;

  Future<void> _end() async {
    final answer = await askChoice(
      context,
      title: 'Stop ${routine!.name}?',
      body: 'It will not appear from today on. Earlier days and what you marked on them stay.',
      answers: {true: 'Stop it from today'},
    );
    if (answer != true) return;
    await ref.read(activityStore).endRoutine(routine!.id, today: today);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final answer = await askChoice(
      context,
      title: 'Delete ${routine!.name} and its history?',
      body: 'Its activities disappear from every day, also from days that have passed. This cannot be undone.',
      answers: {true: 'Delete everything in it'},
    );
    if (answer != true) return;
    await ref.read(activityStore).deleteRoutine(routine!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), text = Theme.of(context).textTheme;
    final data = ref.watch(scheduleProvider(windowFor(today))).value?.data;
    final items = [
      for (final i in data?.items ?? const <RoutineItem>[])
        if (i.routineId == routine?.id &&
            (i.until == null || i.until! >= today) &&
            (i.from == null || i.from! <= today || _isNext(i, data!.items)))
          i,
    ]..sort((a, b) => a.details.start.compareTo(b.details.start));
    return Panel(
      title: isNew ? 'New routine' : 'Change routine',
      action: isNew ? 'Save routine' : 'Save',
      onAction: _name.text.trim().isEmpty || repeat.weekdays == 0 || saving ? null : _save,
      children: [
        Row(
          children: [
            Semantics(
              label: 'Emoji. Press to change',
              child: Press(
                borderRadius: BorderRadius.circular(23),
                onTap: () async {
                  final e = await pickEmoji(context);
                  if (e != null) {
                    setState(() {
                      _ownEmoji = true;
                      emoji = e;
                    });
                  }
                },
                child: EmojiTile(emoji: emoji, colour: 3, size: 66),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Named(
                'Name',
                child: TextField(
                  stylusHandwritingEnabled: false, // PenWriting does this
                  key: const ValueKey('routine-name'),
                  controller: _name,
                  maxLength: 40,
                  buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
                  textCapitalization: TextCapitalization.sentences,
                  style: anek(21, weight: 650, color: s.ink),
                  decoration: const InputDecoration(hint: Hint('Name, such as Office days')),
                  onChanged: (t) => setState(() {
                    if (!_ownEmoji) emoji = ref.read(emojiIndex).value?.suggest(t).firstOrNull ?? '🔁';
                  }),
                ),
              ),
            ),
          ],
        ),
        const FieldLabel('On these days'),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: _WeekdayButton(
                  index: i,
                  on: repeat.weekdays & 1 << i != 0,
                  onTap: () => setState(() => repeat = Repeat(from: repeat.from, until: repeat.until, weekdays: repeat.weekdays ^ 1 << i)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Pills(
          options: const {Repeat.everyDay: 'Every day', Repeat.mondayToFriday: 'Mon to Fri', Repeat.weekend: 'Sat and Sun'},
          value: repeat.weekdays,
          onChanged: (w) => setState(() => repeat = Repeat(from: repeat.from, until: repeat.until, weekdays: w)),
        ),
        const FieldLabel('Dates'),
        if (!started) ...[
          FieldButton(
            key: const ValueKey('from'),
            label: 'First day',
            value: '${repeat.from.weekdayName} ${repeat.from.label}',
            icon: Icons.calendar_today_rounded,
            onTap: () async {
              final d = await pickDay(context, repeat.from);
              if (d == null) return;
              // It still runs for as many days.
              _setDates(from: d, until: repeat.until?.add(d.number - repeat.from.number));
            },
          ),
          const SizedBox(height: 10),
        ],
        TextField(
          stylusHandwritingEnabled: false, // PenWriting does this
          key: const ValueKey('days'),
          controller: _days,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
          style: anek(20, weight: 650, color: s.ink),
          decoration: InputDecoration(
            labelText: started ? 'Number of days from today' : 'Number of days',
            labelStyle: anek(20, color: s.soft),
            floatingLabelBehavior: FloatingLabelBehavior.always,
            hintText: 'No end',
            hintStyle: anek(20, weight: 650, color: s.ink),
            contentPadding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            border: UnderlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
            focusedBorder: UnderlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: s.action, width: 2.5),
            ),
          ),
          onChanged: (t) {
            final n = int.tryParse(t) ?? 0;
            setState(() => repeat = Repeat(from: repeat.from, until: n < 1 ? null : _countFrom.add(n - 1), weekdays: repeat.weekdays));
          },
        ),
        const SizedBox(height: 10),
        FieldButton(
          key: const ValueKey('until'),
          label: 'Last day',
          value: repeat.until == null ? 'No end' : '${repeat.until!.weekdayName} ${repeat.until!.label}',
          icon: Icons.calendar_today_rounded,
          onTap: () async {
            final d = await pickDay(context, repeat.until ?? repeat.from.add(6), first: started ? today : repeat.from);
            if (d != null) _setDates(until: d);
          },
        ),
        if (repeat.until != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(onPressed: () => _setDates(until: null), child: const Text('Remove the last day')),
          ),
        const FieldLabel('Activities'),
        if (!isNew)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('Changes here are saved right away and start today. Earlier days stay as they were.', style: text.bodySmall),
          ),
        if (isNew)
          for (final (i, d) in drafts.indexed)
            _ItemLine(
              d,
              onTap: () => _editItem(d, draft: i),
              onRemove: () => setState(() => drafts.removeAt(i)),
            )
        else
          for (final i in items)
            _ItemLine(
              i.details,
              from: i.from != null && i.from! > today ? i.from : null,
              onTap: () => _editItem(i.details, item: i),
              onRemove: () async {
                final yes = await askChoice(
                  context,
                  title: 'Remove ${i.details.name}?',
                  body: 'It leaves this routine from today on. Earlier days stay as they were.',
                  answers: {true: 'Remove it'},
                );
                if (yes == true) await ref.read(activityStore).removeSeries(i.seriesId, from: _changesFrom(i));
              },
            ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('add-item'),
          onPressed: () => _editItem(null),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add an activity'),
        ),
        if (!isNew) ...[
          for (final t in data?.takeovers ?? const <Takeover>[])
            if (t.winner == routine!.id || t.loser == routine!.id) _TakeoverLine(t, data!.routines, routine!.id),
          const FieldLabel('Stop or delete'),
          if (started && (repeat.until == null || repeat.until! >= today))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton(onPressed: _end, child: const Text('Stop from today')),
            ),
          OutlinedButton(
            onPressed: _delete,
            child: Text('Delete with its history', style: anek(18, weight: 700, color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ],
    );
  }

  /// Whether [i] is the first version of its series that is still to come.
  bool _isNext(RoutineItem i, List<RoutineItem> all) => !all.any(
    (o) => o.seriesId == i.seriesId && o.id != i.id && (o.until == null || o.until! >= today) && (o.from == null || o.from! < i.from!),
  );
}

class _WeekdayButton extends StatelessWidget {
  const _WeekdayButton({required this.index, required this.on, required this.onTap});
  final int index;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Semantics(
      button: true,
      selected: on,
      label: weekdayNames[index],
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        key: ValueKey('weekday-$index'),
        onTap: onTap,
        child: Container(
          height: 48,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? s.gold : null,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: on ? s.gold : s.soft, width: 2),
          ),
          child: Text(
            weekdayNames[index][0],
            textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
            style: anek(19, weight: 700, color: on ? s.goldInk : s.ink),
          ),
        ),
      ),
    );
  }
}

class _ItemLine extends StatelessWidget {
  const _ItemLine(this.d, {required this.onTap, required this.onRemove, this.from});
  final Details d;
  final Day? from;
  final VoidCallback onTap, onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Press(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            EmojiTile(emoji: d.emoji, colour: d.colour),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.name, style: text.titleMedium),
                  Text([clockRange(d.start, d.end), if (from != null) 'from ${from!.shortLabel}'].join(', '), style: text.bodySmall),
                ],
              ),
            ),
            IconButton(onPressed: onRemove, icon: const Icon(Icons.delete_rounded), tooltip: 'Remove ${d.name}'),
          ],
        ),
      ),
    );
  }
}

class _TakeoverLine extends ConsumerWidget {
  const _TakeoverLine(this.t, this.routines, this.me);
  final Takeover t;
  final List<Routine> routines;
  final String me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String name(String id) => routines.where((r) => r.id == id).firstOrNull?.name ?? '';
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.winner == me
                ? 'Takes over from ${name(t.loser)} on the days they share.'
                : '${name(t.winner)} takes over from this routine on the days they share.',
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => ref.read(activityStore).setTakeover(winner: t.winner, loser: t.loser, on: false),
            child: const Text('Show both instead'),
          ),
        ],
      ),
    );
  }
}

/// Asks what to do on days that already have another routine.
class _ClashQuestion extends StatefulWidget {
  const _ClashQuestion({required this.name, required this.clashes, required this.chosen});
  final String name;
  final List<Clash> clashes;
  final Map<String, bool> chosen;
  @override
  State<_ClashQuestion> createState() => _ClashQuestionState();
}

class _ClashQuestionState extends State<_ClashQuestion> {
  late final answers = {
    for (final c in widget.clashes)
      if (widget.chosen[c.routine.id] ?? false) c.routine.id: true,
  };

  static String daysLine(Clash c) {
    final shown = c.days.take(4).map((d) => d.shortLabel).join(', ');
    final more = c.days.length - 4;
    if (c.goesOn) return '$shown, and so on';
    return more <= 0 ? shown : '$shown and $more more ${more == 1 ? 'day' : 'days'}';
  }

  @override
  Widget build(BuildContext context) => Panel(
    title: 'Some days already have a routine',
    action: 'Save',
    onAction: answers.length < widget.clashes.length ? null : () => Navigator.pop(context, answers),
    children: [
      for (final c in widget.clashes) ...[
        FieldLabel('${c.routine.emoji} ${c.routine.name}'.trim()),
        Text(daysLine(c)),
        const SizedBox(height: 12),
        Pills<bool>(
          options: {true: '${widget.name} takes over', false: 'Show both'},
          value: answers[c.routine.id],
          onChanged: (v) => setState(() => answers[c.routine.id] = v),
        ),
        if (answers[c.routine.id] ?? false)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('${c.routine.name} is hidden on the shared days and comes back by itself afterwards.'),
          ),
      ],
    ],
  );
}

/// The form for one activity inside a routine. Returns the result to the routine.
class _ItemEditor extends StatefulWidget {
  const _ItemEditor({required this.value, required this.isNew});
  final Details value;
  final bool isNew;
  @override
  State<_ItemEditor> createState() => _ItemEditorState();
}

class _ItemEditorState extends State<_ItemEditor> {
  late Details value = widget.value;
  @override
  Widget build(BuildContext context) => Panel(
    title: widget.isNew ? 'Add to the routine' : 'Change activity',
    action: widget.isNew ? 'Add' : 'Save',
    onAction: value.name.trim().isEmpty
        ? null
        : () => Navigator.pop(context, Changes(name: value.name.trim(), note: value.note.trim()).applyTo(value)),
    children: [DetailsForm(value: value, onChanged: (v) => setState(() => value = v))],
  );
}

/// All routines, with the ones that have ended at the bottom.
class RoutinesPage extends ConsumerWidget {
  const RoutinesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider), text = Theme.of(context).textTheme;
    final data = ref.watch(scheduleProvider(windowFor(today))).value?.data;
    final all = data?.routines ?? const <Routine>[];
    bool ended(Routine r) => r.spans.isEmpty || (r.latest.until != null && r.latest.until! < today);
    Widget line(Routine r) {
      final emojis = [
        for (final i in data!.items)
          if (i.routineId == r.id && (i.until == null || i.until! >= today)) i,
      ]..sort((a, b) => a.details.start.compareTo(b.details.start));
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Press(
          key: ValueKey('routine-${r.name}'),
          borderRadius: BorderRadius.circular(24),
          onTap: () => openPanel<void>(context, RoutineEditor(routine: r)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                EmojiTile(emoji: r.emoji, colour: all.indexOf(r)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.name, style: text.titleMedium),
                      Text(
                        ended(r) ? (r.spans.isEmpty ? 'Stopped' : 'Ended ${r.latest.until!.shortLabel}') : repeatLabel(r.latest, today),
                        style: text.bodySmall,
                      ),
                      if (emojis.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: ExcludeSemantics(
                            child: Wrap(
                              spacing: 5,
                              runSpacing: 2,
                              children: [
                                for (final i in emojis) Text(i.details.emoji, style: emojiStyle(19), textScaler: TextScaler.noScaling),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      );
    }

    final running = [
          for (final r in all)
            if (!ended(r)) r,
        ],
        past = [
          for (final r in all)
            if (ended(r)) r,
        ];
    return Panel(
      title: 'Routines',
      action: 'New routine',
      onAction: () => openPanel<void>(context, const RoutineEditor()),
      children: [
        if (data != null && all.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              'A routine is a set of activities that comes back by itself on the days you choose. '
              'You can have several, such as one for office days and one for a holiday week.',
            ),
          ),
        for (final r in running) line(r),
        if (past.isNotEmpty) const FieldLabel('Ended'),
        for (final r in past) line(r),
      ],
    );
  }
}

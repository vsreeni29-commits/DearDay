import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../rules/model.dart';
import '../rules/schedule.dart';
import '../store.dart';
import 'details_form.dart';
import 'routine_editor.dart';

/// Opens the form for a new activity on [day], starting in [part] if it is given.
Future<void> addActivity(BuildContext context, WidgetRef ref, Day day, {DayPart? part}) async {
  final schedule = await ref.read(scheduleProvider(windowFor(day)).future);
  if (!context.mounted) return;
  final start = suggestStart(schedule, day, part ?? ref.read(currentPart), now: ref.read(clockProvider));
  final count = schedule.on(day).length;
  await openPanel<void>(
    context,
    ActivityEditor(
      day: day,
      value: Details(name: '', emoji: defaultEmoji, colour: count % activityColours, start: start, length: 30),
    ),
  );
}

/// The first moment in [part] with [length] free minutes, and not in the past.
int suggestStart(Schedule schedule, Day day, DayPart part, {required DateTime now, int length = 30}) {
  final parts = schedule.parts;
  final from = parts.startOf(part);
  final next = part == DayPart.night ? parts.morning + minutesInDay : parts.startOf(DayPart.values[part.index + 1]);
  var start = from;
  if (parts.dayOf(now) == day) {
    final minute = Day.of(now).number * minutesInDay + now.hour * 60 + now.minute - day.number * minutesInDay;
    if (minute > from && minute < next) start = (minute / 15).ceil() * 15;
  }
  final earliest = start;
  for (final o in schedule.on(day)) {
    final begin = o.from - day.number * minutesInDay, end = o.to - day.number * minutesInDay;
    if (begin < start + length && end > start) start = end;
  }
  return start < next ? start : earliest;
}

class ActivityEditor extends ConsumerStatefulWidget {
  const ActivityEditor({super.key, required this.day, required this.value, this.editing});
  final Day day;
  final Details value;

  /// The activity being changed, or null for a new one.
  final Occurrence? editing;

  @override
  ConsumerState<ActivityEditor> createState() => _ActivityEditorState();
}

class _ActivityEditorState extends ConsumerState<ActivityEditor> {
  late Details value = widget.value;
  late Day day = widget.day;

  /// Null means only this day.
  String? routineId;
  bool saving = false;

  Occurrence? get editing => widget.editing;

  /// One-off activities are stored under the day they show on, others keep their date.
  int get _offset => editing != null && editing!.repeats ? (widget.day.number - editing!.anchor.number) * minutesInDay : 0;

  Future<void> _save() async {
    final d = Details(
      name: value.name.trim(),
      emoji: value.emoji,
      colour: value.colour,
      start: value.start,
      length: value.length,
      note: value.note.trim(),
      lead: value.lead,
    );
    final store = ref.read(activityStore);
    var scope = Scope.thisDay;
    if (editing != null && editing!.repeats) {
      if (d == editing!.details) return Navigator.pop(context);
      final answer = await askScope(context, title: 'Change which days?', day: day);
      if (answer == null || !mounted) return;
      scope = answer;
    }
    setState(() => saving = true);
    if (editing != null) {
      await store.edit(editing!, d, scope, moveTo: day);
    } else if (routineId != null) {
      await store.addToRoutine(routineId!, d, from: day);
    } else {
      await store.addOneOff(day, d);
    }
    if (d.lead != null && mounted) await askForReminders(context, ref);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _newRoutine() async {
    final made = await openPanel<bool>(context, RoutineEditor(first: value.name.trim().isEmpty ? null : value, from: day));
    if (made == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(scheduleProvider(windowFor(day))).value;
    final me = Occurrence(oneOffId: 'new', anchor: editing?.repeats ?? false ? editing!.anchor : day, details: value);
    final clashes = [
      for (final o in schedule?.between(day.add(-1), day.add(1)) ?? const <Occurrence>[])
        if (o.key != editing?.key && o.mark != Mark.skipped && o.overlaps(me)) o,
    ];
    final running = [
      for (final r in schedule?.data.routines ?? const <Routine>[])
        if (r.spans.isNotEmpty && (r.latest.until == null || r.latest.until! >= day)) r,
    ];
    return Panel(
      title: editing == null ? 'New activity' : 'Change activity',
      action: editing == null ? 'Add activity' : 'Save',
      onAction: value.name.trim().isEmpty || saving ? null : _save,
      children: [
        DetailsForm(
          value: value,
          offset: _offset,
          onChanged: (v) => setState(() => value = v),
          warning: clashes.isEmpty
              ? null
              : 'Overlaps ${clashes.map((o) => '${o.details.name}, ${clockRange(o.details.start, o.details.end)}').join(' and ')}. You can still save it.',
          afterName: editing?.repeats ?? false
              ? null
              : Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: FieldButton(
                    key: const ValueKey('date'),
                    label: 'Day',
                    value: '${day.weekdayName} ${day.label}',
                    icon: Icons.calendar_today_rounded,
                    onTap: () async {
                      final d = await pickDay(context, day);
                      if (d != null) setState(() => day = d);
                    },
                  ),
                ),
        ),
        if (editing == null) ...[
          const FieldLabel('Repeats'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PillChoice(label: 'Only on ${day.shortLabel}', selected: routineId == null, onTap: () => setState(() => routineId = null)),
              for (final r in running)
                PillChoice(label: 'With ${r.name}', selected: routineId == r.id, onTap: () => setState(() => routineId = r.id)),
              PillChoice(label: 'In a new routine', selected: false, onTap: _newRoutine),
            ],
          ),
          if (routineId != null)
            Padding(padding: const EdgeInsets.only(top: 10), child: Text('Added to the routine from ${day.shortLabel} onwards.')),
        ],
      ],
    );
  }
}

Future<Scope?> askScope(BuildContext context, {required String title, required Day day}) => askChoice(
  context,
  title: title,
  body: 'This activity belongs to a routine.',
  answers: {Scope.thisDay: 'Only ${day.shortLabel}', Scope.onwards: '${day.shortLabel} and later', Scope.allDays: 'All days'},
);

/// Asks for permission the first time a reminder is wanted.
Future<void> askForReminders(BuildContext context, WidgetRef ref) async {
  final device = ref.read(platformProvider).reminders;
  if (!device.available || await device.allowed() || await device.ask()) return;
  if (context.mounted) {
    say(context, 'Saved, but this device blocks reminders from Dear Day. Allow notifications for Dear Day in the device settings.');
  }
}

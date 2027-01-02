import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../activity/rules/model.dart';
import '../core/day_time.dart';
import '../core/db/database.dart' show newId;
import '../food/rules/meals.dart';
import '../food/ui/find_food.dart';
import '../food/ui/plate.dart';
import '../reflect/rules/reflection.dart';
import '../reflect/rules/span.dart';
import '../reflect/state.dart';
import '../reflect/ui/writing_page.dart';
import '../time/rules/plan.dart';
import 'controls.dart';
import 'state.dart';

/// Minutes from the midnight of [day], where the times of an activity are counted from its own day.
int _on(Day day, Occurrence o, int minute) => (o.anchor.number - day.number) * minutesInDay + minute;

/// When an activity took place, the time that was entered afterwards first, and then the planned one.
List<Span> spansOf(Occurrence o, Day day) => [
  if (o.actualStart case final start?) Span(_on(day, o, start), _on(day, o, start + (o.actualLength ?? o.details.length))),
  Span(_on(day, o, o.details.start), _on(day, o, o.details.end)),
];

/// The same for a task that stands at [slot]. A finished one can have a shorter place than it took.
List<Span> spansOfTask(Task t, Slot slot) => [
  if (t.done && t.realLength != null) Span(slot.from, slot.from + t.realLength!),
  Span(slot.from, slot.to > slot.from ? slot.to : slot.from + t.length),
];

/// Closes the sheet this stands in and goes on at the page below. Null when it was pressed already.
BuildContext? _leave(BuildContext sheet) {
  if (ModalRoute.of(sheet)?.isCurrent != true) return null;
  final root = lasting(sheet);
  Navigator.pop(sheet);
  return root;
}

/// Opens a page about the time of an activity or a task, or what was written about it already. Nothing before it has begun.
class WriteAbout extends ConsumerWidget {
  const WriteAbout({super.key, required this.day, required this.spans, required this.done});
  final Day day;

  /// A new page is about the first one.
  final List<Span> spans;
  final bool done;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final begun = done || !day.at(spans.first.from).isAfter(ref.watch(clockProvider));
    final written = ref.watch(dayReflections(day)).value;
    if (!begun || written == null) return const SizedBox.shrink();
    final there = [for (final s in spans) ...written.where((r) => r.span == s)].firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: OutlinedButton.icon(
        key: const ValueKey('write-about'),
        onPressed: () {
          final root = _leave(context);
          if (root != null) openReflection(root, there ?? Reflection(id: newId(), day: day, span: spans.first));
        },
        icon: const Icon(Icons.edit_note_rounded),
        label: Text(there == null ? 'Write about it' : 'Read what you wrote'),
      ),
    );
  }
}

/// Opens the food log at the time of a meal. Nothing for other activities, and on a day to come.
class LogFood extends ConsumerWidget {
  const LogFood({super.key, required this.day, required this.meal});
  final Day day;
  final Occurrence meal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (day > ref.watch(todayProvider) || !isMeal(meal.details.name, meal.details.emoji)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: OutlinedButton.icon(
        key: const ValueKey('log-food'),
        onPressed: () => _log(context, ref),
        icon: const Icon(Icons.restaurant_rounded),
        label: const Text('Log food'),
      ),
    );
  }

  /// The first food ticks the meal. When all of it is taken back again, so is the tick.
  Future<void> _log(BuildContext context, WidgetRef ref) async {
    final store = ref.read(activityStore), planned = spansOf(meal, day).first.from, before = meal.mark;
    final now = day == ref.read(todayProvider) ? minuteOn(day, ref.read(nowSource)()) : null;
    final minute = now == null ? planned : math.min(planned, now);
    final plate = Plate(day: day, minute: minute, part: ref.read(partsProvider).partAt(minute));
    final root = _leave(context);
    if (root == null) return;
    var ticked = false, saving = Future<void>.value();
    void tick(bool yes) => saving = saving.then((_) async {
      if (before == Mark.done || yes == ticked) return;
      if (await stored(() => store.mark(meal, yes ? Mark.done : before))) ticked = yes;
    });

    void follow() => tick(plate.added.isNotEmpty);
    plate.addListener(follow);
    await openFinder(root, plate);
    plate.removeListener(follow);
    await saving;
    if (ticked && root.mounted) say(root, '${meal.details.name} is ticked as done.', undo: () => tick(false));
  }
}

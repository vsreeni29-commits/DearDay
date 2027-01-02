import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../activity/rules/agenda.dart';
import '../activity/rules/model.dart';
import '../activity/ui/activity_sheet.dart';
import '../core/day_time.dart';
import '../time/agenda.dart';
import '../time/rules/plan.dart';
import '../time/state.dart';
import '../time/ui/task_sheet.dart';
import 'state.dart';

/// The activities and the tasks of Time between two days. Null while either is loading.
final agendaProvider = Provider.autoDispose.family<Agenda?, (Day, Day)>((ref, range) {
  final schedule = ref.watch(scheduleProvider(range)).value, tasks = ref.watch(taskDays(range)).value;
  return schedule == null || tasks == null ? null : Agenda(schedule, tasksAmong(tasks, schedule, ref.read(nowSource)()));
});

/// The same for the days around [day], once it is there.
Future<Agenda> agendaAround(WidgetRef ref, Day day) async {
  final range = windowFor(day), now = ref.read(nowSource)();
  final (schedule, tasks) = await (ref.read(scheduleProvider(range).future), ref.read(taskDays(range).future)).wait;
  return Agenda(schedule, tasksAmong(tasks, schedule, now));
}

final shownAgenda = Provider.autoDispose<Agenda?>((ref) => ref.watch(agendaProvider(windowFor(ref.watch(shownDay)))));

/// The stored task that [o] stands for.
Task? _taskOf(WidgetRef ref, Occurrence o) =>
    ref.read(taskDays(windowFor(ref.read(shownDay)))).value?[o.anchor]?.tasks.where((t) => t.id == o.taskId).firstOrNull;

/// Shows an activity, or a task in the sheet of Time.
Future<void> openOccurrence(BuildContext context, WidgetRef ref, Occurrence o) async {
  if (!o.isTask) return openActivity(context, ref, o);
  if (_taskOf(ref, o) case final task?) await openTask(context, task);
}

/// Ticks an activity or a task, or takes the tick away.
void toggleDone(WidgetRef ref, Occurrence o) {
  if (!o.isTask) {
    ref.read(activityStore).mark(o, o.mark == Mark.done ? Mark.open : Mark.done);
  } else if (_taskOf(ref, o) case final task?) {
    toggleTask(ref, task);
  }
}

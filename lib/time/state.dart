import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../activity/busy.dart';
import '../app/state.dart';
import '../core/busy.dart';
import '../core/day_time.dart';
import 'rules/plan.dart';
import 'store.dart';

final timeStore = Provider((ref) => TimeStore(ref.watch(platformProvider).db));
final dayTasks = StreamProvider.autoDispose.family<DayTasks, Day>((ref, day) => ref.watch(timeStore).watch(day));
final leftovers = StreamProvider.autoDispose<List<Task>>((ref) => ref.watch(timeStore).watchLeftovers(ref.watch(todayProvider)));
final anyTasks = StreamProvider<bool>((ref) => ref.watch(timeStore).watchAny());

/// What the Time page shows when there is no room for both.
enum TimeView {
  tasks('Tasks'),
  plan('Plan');

  const TimeView(this.label);
  final String label;
}

class TimeViewNotifier extends Notifier<TimeView> {
  @override
  TimeView build() => TimeView.tasks;
  void show(TimeView view) => state = view;
}

final timeViewProvider = NotifierProvider<TimeViewNotifier, TimeView>(TimeViewNotifier.new);

/// One day's tasks with their places in the day.
@immutable
class DayPlan {
  const DayPlan({required this.day, required this.tasks, required this.setup, required this.busy, required this.plan, this.now, this.rest});
  final Day day;

  /// The most important first.
  final List<Task> tasks;
  final PlanDay setup;
  final List<Busy> busy;
  final Plan plan;

  /// This minute, counted from the day's midnight. Only for today.
  final int? now;

  /// What planning the rest from now would do, when it is worth offering.
  final Rest? rest;

  Slot? slotOf(Task t) => plan.slots.where((s) => s.task.id == t.id).firstOrNull;
  bool isNow(Slot s) => now != null && !s.task.done && s.from <= now! && now! < s.to;

  /// The activities going on at the same time as [s].
  List<Busy> besides(Slot s) => [
    for (final b in busy)
      if (b.from < s.to && s.from < b.to) b,
  ];
}

/// Null while it is loading.
final dayPlan = Provider.autoDispose.family<DayPlan?, Day>((ref, day) {
  final saved = ref.watch(dayTasks(day)).value, schedule = ref.watch(scheduleProvider(windowFor(day))).value;
  if (saved == null || schedule == null) return null;
  final parts = ref.watch(partsProvider), clock = ref.watch(clockProvider);
  final now = day == ref.watch(todayProvider) ? minuteOn(day, clock) : null;
  final setup = saved.setup ?? PlanDay(start: firstStart(day, clock, parts));
  final busy = busyFrom(schedule, day), limit = 2 * minutesInDay + parts.morning;
  return DayPlan(
    day: day,
    tasks: saved.tasks,
    setup: setup,
    busy: busy,
    plan: layOut(tasks: saved.tasks, setup: setup, busy: busy, limit: limit),
    now: now,
    rest: now == null ? null : restFromNow(tasks: saved.tasks, setup: setup, busy: busy, limit: limit, now: now),
  );
});

/// "9:00 to 9:35 am", with the day's name when that is no longer the plan's own day.
String slotTimes(Day day, int from, int to) =>
    from >= minutesInDay ? '${day.add(from ~/ minutesInDay).weekdayName}, ${clockRange(from, to)}' : clockRange(from, to);

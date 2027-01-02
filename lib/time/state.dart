import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/state.dart';
import '../core/day_time.dart';
import 'planner.dart';
import 'rules/day_plan.dart';
import 'rules/plan.dart';
import 'store.dart';

final timeStore = Provider((ref) => TimeStore(ref.watch(platformProvider).db));
final dayTasks = StreamProvider.autoDispose.family<DayTasks, Day>((ref, day) => ref.watch(timeStore).watch(day));
final taskDays = StreamProvider.autoDispose.family<Map<Day, DayTasks>, (Day, Day)>(
  (ref, range) => ref.watch(timeStore).watchDays(range.$1, range.$2),
);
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

final planner = Provider(
  (ref) => Planner(ref.watch(timeStore), ref.watch(activityStore), now: () => ref.read(nowSource)(), parts: () => ref.read(partsProvider)),
);

/// Null while it is loading.
final dayPlan = Provider.autoDispose.family<DayPlan?, Day>((ref, day) {
  final saved = ref.watch(dayTasks(day)).value, schedule = ref.watch(scheduleProvider(windowFor(day))).value;
  return saved == null || schedule == null ? null : planFor(day, saved, schedule, ref.watch(clockProvider));
});

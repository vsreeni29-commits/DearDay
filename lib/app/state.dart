import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../activity/rules/schedule.dart';
import '../activity/store.dart';
import '../core/day_time.dart';
import '../core/settings.dart';
import '../theme/sky.dart';
import 'platform.dart';

final platformProvider = Provider<AppPlatform>((_) => throw UnimplementedError('Set when the app starts'));
final activityStore = Provider((ref) => ActivityStore(ref.watch(platformProvider).db));
final settingsStore = Provider((ref) => SettingsStore(ref.watch(platformProvider).db));
final settingsProvider = StreamProvider((ref) => ref.watch(settingsStore).watch());
final partsProvider = Provider<DayParts>((ref) => SettingsStore.partsFrom(ref.watch(settingsProvider).value ?? const {}));

/// Where the time comes from, so tests can choose it.
final nowSource = Provider<DateTime Function()>((_) => DateTime.now);

/// The time, updated once a minute and only while the app is on screen.
class Clock extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    final life = AppLifecycleListener(onShow: _tick, onHide: () => _timer?.cancel());
    ref.onDispose(() {
      _timer?.cancel();
      life.dispose();
    });
    final now = ref.watch(nowSource)();
    _wait(now);
    return now;
  }

  void _tick() {
    state = ref.read(nowSource)();
    _wait(state);
  }

  void _wait(DateTime now) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: 60050 - now.second * 1000 - now.millisecond), _tick);
  }
}

final clockProvider = NotifierProvider<Clock, DateTime>(Clock.new);
final todayProvider = Provider<Day>((ref) => ref.watch(partsProvider).dayOf(ref.watch(clockProvider)));
final currentPart = Provider<DayPart>((ref) => ref.watch(partsProvider).partOf(ref.watch(clockProvider)));

/// What is planned between two days.
final scheduleProvider = StreamProvider.autoDispose.family<Schedule, (Day, Day)>((ref, range) {
  final parts = ref.watch(partsProvider);
  return ref.watch(activityStore).watch(range.$1, range.$2).map((data) => Schedule(data, parts));
});

/// The parts of the app that are built so far.
enum Module {
  activity('Activity', Icons.calendar_today_rounded),
  time('Time', Icons.hourglass_top_rounded),
  reflect('Reflect', Icons.auto_stories_rounded),
  money('Money', Icons.account_balance_wallet_rounded),
  goals('Goals', Icons.flag_rounded),
  food('Food', Icons.restaurant_rounded);

  const Module(this.label, this.icon);
  final String label;
  final IconData icon;
}

class ModuleNotifier extends Notifier<Module> {
  @override
  Module build() => Module.activity;
  void open(Module module) => state = module;
}

final moduleProvider = NotifierProvider<ModuleNotifier, Module>(ModuleNotifier.new);

enum HomeView {
  day('Day'),
  week('Week'),
  month('Month');

  const HomeView(this.label);
  final String label;
}

/// Where the owner is looking. No [day] means today, no [part] means now.
@immutable
class Place {
  const Place({this.view = HomeView.day, this.day, this.part});
  final HomeView view;
  final Day? day;
  final DayPart? part;
}

class PlaceNotifier extends Notifier<Place> {
  @override
  Place build() {
    // When evening comes, a phone that was left on "Afternoon" moves on too.
    ref.listen(currentPart, (_, _) {
      if (state.day == null && state.part != null) state = Place(view: state.view);
    });
    return const Place();
  }

  void show(HomeView view) => state = Place(view: view, day: state.day, part: state.part);
  void goTo(Day day, {HomeView? view, DayPart? part}) =>
      state = Place(view: view ?? state.view, day: day == ref.read(todayProvider) ? null : day, part: part);
  void today() => state = Place(view: state.view);
}

final placeProvider = NotifierProvider<PlaceNotifier, Place>(PlaceNotifier.new);
final shownDay = Provider<Day>((ref) => ref.watch(placeProvider).day ?? ref.watch(todayProvider));

/// The stretch of days loaded for a screen: the whole month grid and a little more,
/// so moving between nearby days needs no waiting.
(Day, Day) windowFor(Day day) => (day.firstOfMonth.monday.add(-7), day.monthsLater(1).add(13));

final shownSchedule = Provider.autoDispose<Schedule?>((ref) => ref.watch(scheduleProvider(windowFor(ref.watch(shownDay)))).value);

/// The part of the day a phone shows, and whose sky it wears.
final shownPart = Provider.autoDispose<DayPart>((ref) {
  final place = ref.watch(placeProvider);
  final now = ref.watch(currentPart);
  if (ref.watch(moduleProvider) != Module.activity) return now;
  if (place.part case final part?) return part;
  if (place.day == null || place.view != HomeView.day) return now;
  final schedule = ref.watch(shownSchedule);
  final first = schedule?.on(place.day!).firstOrNull;
  return first == null ? DayPart.morning : partOn(schedule!, first.from);
});

/// The part of the day for a moment on the continuous minute line.
DayPart partOn(Schedule schedule, int minute) => schedule.parts.partAt(minute);

final skyThemes = {for (final p in DayPart.values) p: themeFor(Sky.of(p))};

/// From this width the four parts of the day sit side by side.
const wideFrom = 600.0;
bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= wideFrom;

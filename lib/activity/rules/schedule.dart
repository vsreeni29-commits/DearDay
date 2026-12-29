import '../../core/day_time.dart';
import 'model.dart';

/// The stored activities for a stretch of days.
class ActivityData {
  const ActivityData({
    this.oneOffs = const [],
    this.routines = const [],
    this.items = const [],
    this.itemDays = const [],
    this.takeovers = const [],
  });
  final List<OneOff> oneOffs;
  final List<Routine> routines;
  final List<RoutineItem> items;
  final List<ItemDay> itemDays;
  final List<Takeover> takeovers;
}

/// Works out what is on each day.
class Schedule {
  Schedule(this.data, this.parts) {
    for (final d in data.itemDays) {
      (_itemDays[d.day] ??= {})[d.seriesId] = d;
    }
    for (final o in data.oneOffs) {
      (_oneOffs[o.day] ??= []).add(o);
    }
  }

  /// Stored dates that can fall on a day in the app, relative to that day.
  static const before = 1, after = 2;

  final ActivityData data;
  final DayParts parts;
  final _itemDays = <Day, Map<String, ItemDay>>{};
  final _oneOffs = <Day, List<OneOff>>{};
  final _byAnchor = <Day, List<Occurrence>>{};

  /// Everything on [day], earliest first.
  List<Occurrence> on(Day day) => [
        for (var i = -before; i <= after; i++)
          for (final o in _anchoredOn(day.add(i)))
            if (dayOf(o) == day) o,
      ]..sort(_byTime);

  List<Occurrence> between(Day first, Day last) => [for (var d = first; d <= last; d = d.add(1)) ...on(d)];

  /// The day in the app that an activity belongs to.
  Day dayOf(Occurrence o) => Day(((o.from - parts.morning) / minutesInDay).floor());

  static int _byTime(Occurrence a, Occurrence b) {
    final c = a.from.compareTo(b.from);
    return c != 0 ? c : a.key.compareTo(b.key);
  }

  List<Occurrence> _anchoredOn(Day day) => _byAnchor[day] ??= _build(day);

  List<Occurrence> _build(Day day) {
    final special = _itemDays[day] ?? const {};
    final shown = visibleRoutines(data.routines.where((r) => r.covers(day)), data.takeovers);
    final result = [
      for (final o in _oneOffs[day] ?? const <OneOff>[])
        Occurrence(
          oneOffId: o.id,
          anchor: day,
          details: o.details,
          mark: o.mark,
          actualStart: o.actualStart,
          actualLength: o.actualLength,
        ),
      for (final i in data.items)
        if (i.validOn(day) && shown.contains(i.routineId) && !(special[i.seriesId]?.cancelled ?? false))
          _occurrence(i, day, special[i.seriesId]),
    ];
    // Something the owner already marked stays visible even if its routine no longer covers the day.
    final present = {for (final o in result) o.seriesId};
    for (final d in special.values) {
      if (d.mark == Mark.open || d.cancelled || present.contains(d.seriesId)) continue;
      final item = data.items.where((i) => i.seriesId == d.seriesId && i.validOn(day)).firstOrNull;
      if (item != null) result.add(_occurrence(item, day, d));
    }
    return result;
  }

  static Occurrence _occurrence(RoutineItem i, Day day, ItemDay? special) => Occurrence(
        seriesId: i.seriesId,
        routineId: i.routineId,
        anchor: day,
        details: special == null ? i.details : special.changes.applyTo(i.details),
        mark: special?.mark ?? Mark.open,
        actualStart: special?.actualStart,
        actualLength: special?.actualLength,
      );
}

/// The routines left after takeovers. A routine that is itself hidden does not
/// hide others. If choices go round in a circle, the oldest choice gives way.
Set<String> visibleRoutines(Iterable<Routine> active, List<Takeover> takeovers) {
  final left = {for (final r in active) r.id};
  final rules = [
    for (final t in takeovers)
      if (left.contains(t.winner) && left.contains(t.loser)) t,
  ]..sort((a, b) => a.decided.compareTo(b.decided));
  final shown = <String>{};
  while (left.isNotEmpty) {
    rules.removeWhere((t) => !left.contains(t.winner) || !left.contains(t.loser));
    final beaten = {for (final t in rules) t.loser};
    final free = left.difference(beaten);
    if (free.isEmpty) {
      rules.removeAt(0);
      continue;
    }
    shown.addAll(free);
    left.removeAll({for (final t in rules) if (free.contains(t.winner)) t.loser});
    left.removeAll(free);
  }
  return shown;
}

class Clash {
  const Clash(this.routine, this.days, {required this.goesOn});
  final Routine routine;

  /// The shared days in the first year.
  final List<Day> days;

  /// Whether both routines carry on sharing days with no end.
  final bool goesOn;
}

/// Other routines that share days with [repeat].
List<Clash> findClashes(Repeat repeat, List<Routine> others, {String? self}) {
  const horizon = 366;
  final result = <Clash>[];
  for (final r in others) {
    if (r.id == self) continue;
    final days = <Day>[];
    final start = r.spans.map((s) => s.from).reduce((a, b) => a < b ? a : b);
    final first = start > repeat.from ? start : repeat.from;
    for (var d = first; d < first.add(horizon) && (repeat.until == null || d <= repeat.until!); d = d.add(1)) {
      if (repeat.covers(d) && r.covers(d)) days.add(d);
    }
    if (days.isEmpty) continue;
    result.add(Clash(r, days, goesOn: repeat.until == null && r.latest.until == null && repeat.weekdays & r.latest.weekdays != 0));
  }
  return result;
}

/// For each activity that overlaps another, the ones it overlaps.
Map<String, List<Occurrence>> findOverlaps(List<Occurrence> all) {
  final sorted = [for (final o in all) if (o.mark != Mark.skipped) o]..sort((a, b) => a.from.compareTo(b.from));
  final result = <String, List<Occurrence>>{};
  for (var i = 0; i < sorted.length; i++) {
    for (var j = i + 1; j < sorted.length && sorted[j].from < sorted[i].to; j++) {
      (result[sorted[i].key] ??= []).add(sorted[j]);
      (result[sorted[j].key] ??= []).add(sorted[i]);
    }
  }
  return result;
}

class Summary {
  const Summary({required this.planned, required this.done, required this.skipped, required this.plannedMinutes, required this.doneMinutes});

  factory Summary.of(Iterable<Occurrence> all) {
    var planned = 0, done = 0, skipped = 0, plannedMinutes = 0, doneMinutes = 0;
    for (final o in all) {
      planned++;
      plannedMinutes += o.details.length;
      if (o.mark == Mark.skipped) skipped++;
      if (o.mark == Mark.done) {
        done++;
        doneMinutes += o.actualLength ?? o.details.length;
      }
    }
    return Summary(planned: planned, done: done, skipped: skipped, plannedMinutes: plannedMinutes, doneMinutes: doneMinutes);
  }

  final int planned, done, skipped, plannedMinutes, doneMinutes;
  int get open => planned - done - skipped;

  /// How full the day's sun is, or null when nothing was planned.
  double? get fill => planned == 0 ? null : done / planned;
}

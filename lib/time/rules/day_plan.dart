import 'dart:math' as math;

import '../../core/busy.dart';
import '../../core/day_time.dart';
import 'plan.dart';

/// One row on a day's page: a task, an activity, or free time.
class Entry {
  const Entry(this.from, this.to, {this.slot, this.busy});
  final int from, to;
  final Slot? slot;
  final Busy? busy;

  bool get free => slot == null && busy == null;

  /// The task that can still move.
  Task? get open => slot == null || slot!.task.done ? null : slot!.task;
}

/// What a day would look like after a change. Nothing is saved yet.
class Change {
  const Change(this.after, {this.activities = const {}, this.asks});
  final DayPlan after;

  /// New starts for the activities that move as well, by their id.
  final Map<String, int> activities;

  /// An activity in the way that the owner has to be asked about first.
  final Busy? asks;
}

enum Why { late, early }

/// What planning the rest of the day from now would do.
class Rest {
  const Rest(this.why, this.after);
  final Why why;
  final DayPlan after;
}

/// One day's tasks with their places in the day, and every change that can be made to them.
///
/// A task either follows directly after the one before it, or has its own start with free time
/// before it. Nothing moves unless something needs its place, and finished tasks never move.
class DayPlan {
  DayPlan({required this.day, required this.tasks, required this.setup, this.busy = const [], required this.limit, this.now})
    : plan = layOut(tasks: tasks, setup: setup, busy: busy, limit: limit);
  final Day day;

  /// The most important first.
  final List<Task> tasks;
  final PlanDay setup;
  final List<Busy> busy;

  /// When the next day starts, in minutes from this day's midnight.
  final int limit;

  /// This minute, counted from the day's midnight. Only for today.
  final int? now;
  final Plan plan;

  /// What planning the rest from now would do, when it is worth offering.
  late final Rest? rest = _rest();

  /// Everything on the day's page from top to bottom, up to the last task.
  late final List<Entry> timeline = _timeline();

  Slot? slotOf(Task t) => plan.slots.where((s) => s.task.id == t.id).firstOrNull;
  bool isNow(Slot s) => now != null && !s.task.done && s.from <= now! && now! < s.to;

  /// The activities going on at the same time as [s].
  List<Busy> besides(Slot s) => [
    for (final b in busy)
      if (b.from < s.to && s.from < b.to) b,
  ];

  /// When the day's work begins.
  int get start => plan.slots.isEmpty ? setup.start : math.min(setup.start, plan.slots.first.from);

  /// When a new task starts if no time was chosen. Null on another day than today, where it goes after the others.
  int? get newStart => now == null || tasks.isNotEmpty ? now : math.max(now!, setup.start);

  /// A clock time picked for this day, as minutes from its midnight.
  int minute(int clock) => clock < limit - minutesInDay ? clock + minutesInDay : clock;

  List<Slot> get _open => [
    for (final s in plan.slots)
      if (!s.task.done) s,
  ];
  List<Busy> get _activities => [
    if (setup.around)
      for (final b in busy)
        if (b.to > b.from) b,
  ];

  /// Tasks and activities in time order.
  List<Entry> get _solid =>
      [for (final s in plan.slots) Entry(s.from, s.to, slot: s), for (final b in _activities) Entry(b.from, b.to, busy: b)]
        ..sort((a, b) => a.from.compareTo(b.from));

  List<Entry> _timeline() {
    final last = plan.ends, result = <Entry>[];
    if (last == null) return result;
    var end = start;
    for (final e in _solid) {
      if (e.busy != null && (e.to <= start || e.from >= last)) continue;
      if (e.from > end) result.add(Entry(end, e.from));
      result.add(e);
      end = math.max(end, e.to);
    }
    return result;
  }

  DayPlan _with({List<Task>? tasks, int? start, List<Busy>? busy}) => DayPlan(
    day: day,
    tasks: tasks ?? this.tasks,
    setup: start == null ? setup : setup.from(start),
    busy: busy ?? this.busy,
    limit: limit,
    now: now,
  );

  // What is there

  /// What is already at the time of [t] if it starts at [from]: tasks, and activities when working around them.
  List<Entry> there(Task t, int from) {
    final start = _afterBreak(t, from), to = start + t.length;
    bool within((int, int) span, [int pause = 0]) => span.$2 > start && span.$1 < to + pause && span.$2 > span.$1;
    return [
      for (final e in _solid)
        if (e.slot?.task.id != t.id &&
            (e.open != null ? within((e.from, e.to), setup.pause) : within(e.slot == null ? (e.from, e.to) : _past(e.slot!))))
          e,
    ];
  }

  /// [from], or the end of the break that is still going on then.
  int _afterBreak(Task t, int from) {
    for (final s in _open) {
      if (s.task.id != t.id && s.to <= from && from < s.to + setup.pause) from = s.to + setup.pause;
    }
    return from;
  }

  /// The first time from [from] on where [t] fits without moving anything. Null when the day is over before that.
  int? freeFrom(Task t, int from) {
    final start = firstFree(from, t.length, [
      for (final b in _activities) (b.from, b.to),
      for (final s in plan.slots)
        if (s.task.done) _past(s) else if (s.task.id != t.id) (s.from - setup.pause, s.to + setup.pause),
    ]);
    return start + t.length > limit ? null : start;
  }

  /// Where a new task goes when no time was chosen: now, or on another day after the tasks that follow
  /// each other from the day's start.
  int? firstFreeFor(Task t) {
    if (now != null || setup.fill) return freeFrom(t, now ?? setup.start);
    var end = setup.start;
    for (final s in plan.slots) {
      if (firstFree(end, s.to - s.from, _fixed) != s.from) break;
      end = s.to + setup.pause;
    }
    return freeFrom(t, end);
  }

  // Changes. [move] are activities that may move, [keep] those that stay. Any other one in the way is asked about.

  /// [t] from minute [from] on. Whatever is in the way moves to later. Without [from] it goes to the end of the list,
  /// for a task that fits nowhere.
  Change place(Task t, int? from, {Set<String> move = const {}, Set<String> keep = const {}}) {
    final at = from == null ? null : _afterBreak(t, from), task = at == null ? t.startingAt(now) : t;
    final items = _items(move, without: {t.id});
    if (at != null) {
      final i = items.indexWhere((x) => x.wish + x.length > at);
      items.insert(i < 0 ? items.length : i, _Item(t.length, at, task: task));
    }
    return _settle(
      items,
      order: [for (final x in tasks) x.id == t.id ? task : x, if (!tasks.any((x) => x.id == t.id)) task],
      mover: t.id,
      start: plan.slots.isEmpty ? at : null,
      cut: at == null ? null : (at, at + t.length),
      move: move,
      keep: keep,
    );
  }

  /// Slides the open task [id] to just above row [to] of the [timeline], or to its end. It takes the start of the task
  /// it is put above, and that one follows. On free time it starts where that starts, or now.
  /// Null when it stays where it is.
  Change? slide(String id, int to, {Set<String> move = const {}, Set<String> keep = const {}}) {
    final rows = timeline, i = rows.indexWhere((e) => e.open?.id == id), me = tasks.firstWhere((t) => t.id == id);
    Entry? at(int n) => n >= 0 && n < rows.length ? rows[n] : null;
    // Just above an activity means in the free time before it.
    if (at(to)?.busy != null && (at(to - 1)?.free ?? false)) to--;
    if (i >= 0 && (to == i || to == i + 1)) return null;
    final below = at(to), above = at(to - 1), down = i >= 0 && to > i;
    final passed = [
      if (down)
        for (final e in rows.sublist(i, to))
          if (e.open != null) e.slot!,
    ];
    // Inside an unbroken run only the order changes: the run keeps its start.
    final inRun =
        passed.length > 1 &&
        above?.slot == passed.last &&
        [for (var n = 1; n < passed.length; n++) _follows(passed[n - 1], passed[n])].every((x) => x);
    final int wish;
    if (inRun) {
      wish = passed.first.from;
    } else if (below != null && below.free) {
      wish = now != null && below.from < now! && now! < below.to ? now! : below.from;
    } else {
      wish = below?.open != null ? below!.from : above?.to ?? below?.from ?? now ?? setup.start;
    }

    final early = inRun ? {for (final s in passed) s.task.id: wish} : const <String, int>{};
    final items = _items(move, without: {id}, wishes: early);
    int place(Entry e) => items.indexWhere((x) => x.task != null ? x.task!.id == e.open?.id : x.busy == e.busy);
    var n = inRun
        ? place(above!) + 1
        : below?.open != null
        ? place(below!)
        : items.indexWhere((x) => x.wish + x.length > wish);
    if (n < 0) n = items.length;
    items.insert(n, _Item(me.length, wish, task: me));

    final order = [
      for (final t in tasks)
        if (t.id != id) t,
    ];
    final beside = inRun ? above!.open : below?.open ?? above?.open,
        before = beside == null ? -1 : order.indexWhere((t) => t.id == beside.id);
    order.insert(beside == null ? math.min(tasks.indexOf(me), order.length) : before + (!inRun && below?.open != null ? 0 : 1), me);
    return _settle(items, order: order, mover: id, move: move, keep: keep);
  }

  /// Drags the open task [id] to place [to] in the list of open tasks. When short gaps are filled, the list only says
  /// what is most important. Otherwise it is the order of the day, and dragging is the same as sliding.
  Change? drag(String id, int to, {Set<String> move = const {}, Set<String> keep = const {}}) {
    final list = [
      for (final t in tasks)
        if (!t.done) t,
    ];
    final from = list.indexWhere((t) => t.id == id), over = list[to];
    if (from == to) return null;
    if (!setup.fill) {
      final row = timeline.indexWhere((e) => e.open?.id == over.id);
      return slide(id, row < 0 ? timeline.length : (to > from ? row + 1 : row), move: move, keep: keep);
    }
    list.insert(to, list.removeAt(from));
    return Change(
      _with(
        tasks: [
          for (final t in tasks)
            if (t.done) _hold(t, slotOf(t)),
          ...list,
        ],
      ),
    );
  }

  /// Slides the open task [id] past the one before or after it, for whoever cannot drag.
  Change? step(String id, {required bool up, Set<String> move = const {}, Set<String> keep = const {}}) {
    final rows = [
      for (final (i, e) in timeline.indexed)
        if (e.open != null) i,
    ];
    final at = rows.indexWhere((i) => timeline[i].open!.id == id), next = at + (up ? -1 : 1);
    if (at < 0 || next < 0 || next >= rows.length) return null;
    return slide(id, up ? rows[next] : rows[next] + 1, move: move, keep: keep);
  }

  /// The day without the tasks [ids]. Their time stays free.
  Change without(Set<String> ids) => _settle(
    _items(const {}, without: ids),
    order: [
      for (final t in tasks)
        if (!ids.contains(t.id)) t,
    ],
  );

  /// The day's work from [start] on. The first open task and those right after it come along.
  Change startingAt(int start) {
    final first = <String>{};
    Slot? before;
    for (final s in _open) {
      if (before != null && !_follows(before, s)) break;
      first.add(s.task.id);
      before = s;
    }
    return Change(
      _with(
        start: start,
        tasks: [
          for (final t in tasks)
            if (first.contains(t.id)) t.startingAt(null) else if (t.done) _hold(t, slotOf(t)) else t,
        ],
      ),
    );
  }

  Rest? _rest() {
    final now = this.now, open = _open;
    if (now == null || open.isEmpty) return null;
    final next = open.first;
    final done = [
      for (final s in plan.slots)
        if (s.task.done && s.from < next.from) s,
    ];
    final late = open.any((s) => s.to <= now) || done.any((d) => d.task.doneAt != null && d.task.doneAt! > next.from);
    final early = !late && next.from > now && done.any((d) => d.to > now);
    if (!late && !early) return null;

    // Tasks whose time has come, and those right after them. The others keep their own start.
    final loose = <String>{};
    Slot? before;
    for (final s in plan.slots) {
      if (s.task.done || s.from < now || (before != null && loose.contains(before.task.id) && _follows(before, s))) loose.add(s.task.id);
      before = s;
    }
    final after = _with(
      start: now,
      tasks: [
        for (final t in tasks)
          if (t.done) _hold(t, slotOf(t), _past) else if (loose.contains(t.id) || (t.at ?? now) < now) t.startingAt(null) else t,
      ],
    );
    return open.any((s) => after.slotOf(s.task)?.from != s.from) ? Rest(late ? Why.late : Why.early, after) : null;
  }

  // Working it out

  /// Whether [s] starts as soon as it can after [before].
  bool _follows(Slot before, Slot s) => firstFree(before.to + setup.pause, s.to - s.from, _fixed) == s.from;

  /// What no change of tasks can move.
  List<(int, int)> get _fixed => [
    for (final b in _activities) (b.from, b.to),
    for (final s in plan.slots)
      if (s.task.done && s.to > s.from) (s.from, s.to),
  ];

  /// A finished task takes no time after this moment.
  (int, int) _past(Slot s) => now == null ? (s.from, s.to) : (math.min(s.from, now!), math.min(s.to, now!));

  Task _hold(Task t, Slot? s, [(int, int) Function(Slot s)? span]) {
    if (s == null) return t.hold(math.min(now ?? t.doneAt ?? setup.start, limit), 0);
    final (from, to) = span == null ? (s.from, s.to) : span(s);
    return t.hold(from, to - from);
  }

  /// Everything that can move, in time order, with the time it would like to keep.
  List<_Item> _items(Set<String> move, {required Set<String> without, Map<String, int> wishes = const {}}) => [
    for (final e in _solid)
      if (e.open case final t? when !without.contains(t.id))
        _Item(t.length, wishes[t.id] ?? e.from, task: t, was: e.from)
      else if (e.busy case final b? when b.movable && move.contains(b.id))
        _Item(e.to - e.from, e.from, busy: b, was: e.from),
  ];

  /// Gives every one of [items] the first time it can have, not before the one above it. [order] is the new list.
  Change _settle(
    List<_Item> items, {
    required List<Task> order,
    String? mover,
    int? start,
    (int, int)? cut,
    Set<String> move = const {},
    Set<String> keep = const {},
  }) {
    final held = {
      for (final t in order)
        if (t.done) t.id: _hold(t, slotOf(t), (s) => cut != null && s.from < cut.$2 && cut.$1 < s.to ? _past(s) : (s.from, s.to)),
    };
    final moving = {
      for (final i in items)
        if (i.busy != null) i.busy!.id,
    };
    final fixed = [
      for (final b in _activities)
        if (!moving.contains(b.id)) b,
    ];
    final taken = [
      for (final b in fixed) (b.from, b.to),
      for (final t in held.values)
        if (t.heldLength! > 0) (t.heldFrom!, t.heldFrom! + t.heldLength!),
    ];
    final places = <String, int>{}, out = <String, int>{}, activities = <String, int>{};
    Busy? asks;
    int? end, rested;
    for (final i in items) {
      var first = math.max(i.wish, end ?? i.wish);
      if (i.task != null) first = math.max(first, rested ?? first);
      final from = i.busy != null && first == i.wish ? first : firstFree(first, i.length, taken);
      for (final b in fixed) {
        if (asks != null || b.to <= first || b.from >= from || !b.movable || keep.contains(b.id)) continue;
        // One that this task already came after is nothing new.
        if (i.was == null || i.task?.id == mover || b.to > i.was!) asks = b;
      }
      if (i.task case final t?) {
        if (from + i.length > limit) {
          out[t.id] = i.wish;
          continue;
        }
        places[t.id] = from;
        rested = from + i.length + setup.pause;
      } else if (from >= limit) {
        // An activity cannot leave its day, so this one stays. Unless another one makes room, so that is asked first.
        final id = i.busy!.id;
        final stays = _settle(
          [
            for (final x in items)
              if (x != i) x,
          ],
          order: order,
          mover: mover,
          start: start,
          cut: cut,
          move: move.difference({id}),
          keep: {...keep, id},
        );
        return asks == null ? stays : Change(stays.after, activities: stays.activities, asks: asks);
      } else if (from != i.busy!.from) {
        activities[i.busy!.id] = from;
      }
      end = from + i.length;
    }

    final next = _with(
      start: start,
      tasks: const [],
      busy: [for (final b in busy) activities[b.id] == null ? b : b.startingAt(activities[b.id]!)],
    );
    final layout = Layout(next.setup, busy: next.busy, limit: limit), list = <Task>[];
    int when(Task t) => held[t.id]?.heldFrom ?? places[t.id] ?? limit;
    final sorted = [...order];
    if (!setup.fill) {
      sorted.sort((a, b) => when(a) != when(b) ? when(a).compareTo(when(b)) : order.indexOf(a).compareTo(order.indexOf(b)));
    }
    for (final t in held.values) {
      layout.hold(t, t.heldFrom!, t.heldLength!);
    }
    // Those without a place come last, so they never take one that is already given.
    for (final t in [...sorted.where((t) => t.done || places[t.id] != null), ...sorted.where((t) => !t.done && places[t.id] == null)]) {
      if (held[t.id] case final finished?) {
        list.add(finished);
        continue;
      }
      final want = places[t.id], follows = t.startingAt(null);
      final task = want == null
          ? t.startingAt(out[t.id] ?? t.at)
          : layout.spot(follows)?.from == want
          ? follows
          : t.startingAt(want);
      if (layout.spot(task) case final slot?) layout.take(slot);
      list.add(task);
    }
    return Change(
      next._with(tasks: list),
      activities: activities,
      asks: asks,
    );
  }
}

class _Item {
  const _Item(this.length, this.wish, {this.task, this.busy, this.was});
  final Task? task;
  final Busy? busy;
  final int length, wish;

  /// Where it started before the change.
  final int? was;
}

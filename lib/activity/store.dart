import 'package:drift/drift.dart';

import '../core/day_time.dart';
import '../core/db/database.dart';
import 'rules/model.dart';
import 'rules/schedule.dart';

/// How far a change to a repeated activity reaches.
enum Scope { thisDay, onwards, allDays }

/// The only code that touches the Activity tables. Other modules use this too.
class ActivityStore {
  ActivityStore(this.db);
  final AppDatabase db;

  // Reading

  /// Activities for the days [first] to [last], again after every change.
  Stream<ActivityData> watch(Day first, Day last) => db
      .customSelect('SELECT 1', readsFrom: {
        db.activities, db.routines, db.routineSpans, db.routineItems, db.itemDays, db.takeovers, //
      })
      .watch()
      .asyncMap((_) => read(first, last));

  Future<ActivityData> read(Day first, Day last) => db.transaction(() async {
        final (a, b) = (first.number - Schedule.before, last.number + Schedule.after);
        final spans = <String, List<Repeat>>{};
        for (final s in await (db.select(db.routineSpans)..orderBy([(t) => OrderingTerm(expression: t.fromDay)])).get()) {
          (spans[s.routineId] ??= []).add(_repeat(s));
        }
        final routines = await (db.select(db.routines)..orderBy([(t) => OrderingTerm(expression: t.createdAt)])).get();
        return ActivityData(
          oneOffs: [
            for (final r in await (db.select(db.activities)..where((t) => t.day.isBetweenValues(a, b))).get())
              OneOff(
                id: r.id,
                day: Day(r.day),
                details: Details(
                    name: r.name, emoji: r.emoji, colour: r.colour, start: r.start, length: r.length, note: r.note, lead: r.lead),
                mark: Mark.values[r.mark],
                actualStart: r.actualStart,
                actualLength: r.actualLength,
              ),
          ],
          routines: [
            for (final r in routines) Routine(id: r.id, name: r.name, emoji: r.emoji, spans: spans[r.id] ?? const []),
          ],
          items: [for (final r in await db.select(db.routineItems).get()) _item(r)],
          itemDays: [
            for (final r in await (db.select(db.itemDays)..where((t) => t.day.isBetweenValues(a, b))).get())
              ItemDay(
                seriesId: r.seriesId,
                day: Day(r.day),
                cancelled: r.cancelled,
                changes: _changes(r),
                mark: Mark.values[r.mark],
                actualStart: r.actualStart,
                actualLength: r.actualLength,
              ),
          ],
          takeovers: [
            for (final r in await db.select(db.takeovers).get())
              Takeover(winner: r.winner, loser: r.loser, decided: r.updatedAt),
          ],
        );
      });

  static Repeat _repeat(SpanRow s) =>
      Repeat(from: Day(s.fromDay), until: s.untilDay == null ? null : Day(s.untilDay!), weekdays: s.weekdays);

  static RoutineItem _item(ItemRow r) => RoutineItem(
        id: r.id,
        seriesId: r.seriesId,
        routineId: r.routineId,
        from: r.fromDay == null ? null : Day(r.fromDay!),
        until: r.untilDay == null ? null : Day(r.untilDay!),
        details: Details(
            name: r.name, emoji: r.emoji, colour: r.colour, start: r.start, length: r.length, note: r.note, lead: r.lead),
      );

  static Changes _changes(ItemDayRow r) => Changes(
      name: r.name, emoji: r.emoji, note: r.note, colour: r.colour, start: r.start, length: r.length, lead: r.lead);

  // Activities

  Future<void> addOneOff(Day day, Details d) => db.into(db.activities).insert(ActivitiesCompanion.insert(
      day: day.number,
      name: d.name,
      emoji: d.emoji,
      colour: d.colour,
      start: d.start,
      length: d.length,
      note: Value(d.note),
      lead: Value(d.lead)));

  /// Changes [o] to [to]. [moveTo] only applies to activities that do not repeat.
  Future<void> edit(Occurrence o, Details to, Scope scope, {Day? moveTo}) => db.transaction(() async {
        if (o.oneOffId case final id?) {
          await (db.update(db.activities)..where((t) => t.id.equals(id))).write(ActivitiesCompanion(
            day: Value((moveTo ?? o.anchor).number),
            name: Value(to.name),
            emoji: Value(to.emoji),
            colour: Value(to.colour),
            start: Value(to.start),
            length: Value(to.length),
            note: Value(to.note),
            lead: Value(to.lead),
            updatedAt: Value(DateTime.now()),
          ));
          return;
        }
        final changes = Changes.between(o.details, to);
        if (changes.isEmpty) return;
        if (scope == Scope.thisDay) {
          final before = await _itemDay(o.seriesId!, o.anchor);
          return _writeDay(o, changes: (before == null ? const Changes() : _changes(before)).plus(changes));
        }
        await _changeSeries(o.seriesId!, changes, from: scope == Scope.allDays ? null : o.anchor);
        // The day it was changed from must show the new values, even if it had its own.
        if (await _itemDay(o.seriesId!, o.anchor) case final row?) {
          await _writeDay(o, changes: _changes(row).without(changes));
        }
      });

  /// Changes a repeated activity from [from] onwards, without a day to start from.
  Future<void> editSeries(RoutineItem item, Details to, {required Day from}) =>
      db.transaction(() => _changeSeries(item.seriesId, Changes.between(item.details, to), from: from));

  Future<void> _changeSeries(String seriesId, Changes changes, {Day? from}) async {
    for (final r in await _versions(seriesId)) {
      final item = _item(r);
      if (from != null && item.until != null && item.until! < from) continue;
      final next = changes.applyTo(item.details);
      if (from == null || (item.from != null && item.from! >= from)) {
        await (db.update(db.routineItems)..where((t) => t.id.equals(r.id))).write(RoutineItemsCompanion(
          name: Value(next.name),
          emoji: Value(next.emoji),
          colour: Value(next.colour),
          start: Value(next.start),
          length: Value(next.length),
          note: Value(next.note),
          lead: Value(next.lead),
          updatedAt: Value(DateTime.now()),
        ));
      } else {
        await _endVersion(r.id, from.add(-1));
        await _insertItem(r.routineId, next, seriesId: seriesId, from: from, until: item.until);
      }
    }
  }

  Future<void> remove(Occurrence o, Scope scope) => db.transaction(() async {
        if (o.oneOffId case final id?) {
          await (db.delete(db.activities)..where((t) => t.id.equals(id))).go();
        } else if (scope == Scope.thisDay) {
          await _writeDay(o, cancelled: true);
        } else {
          await removeSeries(o.seriesId!, from: scope == Scope.allDays ? null : o.anchor);
        }
      });

  /// Removes a repeated activity from [from] onwards, or completely.
  Future<void> removeSeries(String seriesId, {Day? from}) => db.transaction(() async {
        for (final r in await _versions(seriesId)) {
          final item = _item(r);
          if (from == null || (item.from != null && item.from! >= from)) {
            await (db.delete(db.routineItems)..where((t) => t.id.equals(r.id))).go();
          } else if (item.until == null || item.until! >= from) {
            await _endVersion(r.id, from.add(-1));
          }
        }
        await (db.delete(db.itemDays)
              ..where((t) => t.seriesId.equals(seriesId) & (from == null ? const Constant(true) : t.day.isBiggerOrEqualValue(from.number))))
            .go();
      });

  Future<void> mark(Occurrence o, Mark mark, {int? actualStart, int? actualLength}) async {
    final (start, length) = mark == Mark.done ? (actualStart, actualLength) : (null, null);
    if (o.oneOffId case final id?) {
      await (db.update(db.activities)..where((t) => t.id.equals(id))).write(ActivitiesCompanion(
          mark: Value(mark.index), actualStart: Value(start), actualLength: Value(length), updatedAt: Value(DateTime.now())));
    } else {
      await _writeDay(o, mark: mark, actualStart: start, actualLength: length);
    }
  }

  Future<List<ItemRow>> _versions(String seriesId) =>
      (db.select(db.routineItems)..where((t) => t.seriesId.equals(seriesId))).get();

  Future<ItemDayRow?> _itemDay(String seriesId, Day day) =>
      (db.select(db.itemDays)..where((t) => t.seriesId.equals(seriesId) & t.day.equals(day.number))).getSingleOrNull();

  Future<void> _endVersion(String id, Day until) => (db.update(db.routineItems)..where((t) => t.id.equals(id)))
      .write(RoutineItemsCompanion(untilDay: Value(until.number), updatedAt: Value(DateTime.now())));

  Future<void> _insertItem(String routineId, Details d, {String? seriesId, Day? from, Day? until}) =>
      db.into(db.routineItems).insert(RoutineItemsCompanion.insert(
          seriesId: seriesId ?? newId(),
          routineId: routineId,
          fromDay: Value(from?.number),
          untilDay: Value(until?.number),
          name: d.name,
          emoji: d.emoji,
          colour: d.colour,
          start: d.start,
          length: d.length,
          note: Value(d.note),
          lead: Value(d.lead)));

  /// Writes what is special about one day. Anything not given stays as it is.
  Future<void> _writeDay(Occurrence o, {Changes? changes, bool? cancelled, Mark? mark, int? actualStart, int? actualLength}) async {
    final c = changes;
    final row = ItemDaysCompanion(
      seriesId: Value(o.seriesId!),
      day: Value(o.anchor.number),
      cancelled: Value.absentIfNull(cancelled),
      mark: Value.absentIfNull(mark?.index),
      actualStart: mark == null ? const Value.absent() : Value(actualStart),
      actualLength: mark == null ? const Value.absent() : Value(actualLength),
      name: c == null ? const Value.absent() : Value(c.name),
      emoji: c == null ? const Value.absent() : Value(c.emoji),
      note: c == null ? const Value.absent() : Value(c.note),
      colour: c == null ? const Value.absent() : Value(c.colour),
      start: c == null ? const Value.absent() : Value(c.start),
      length: c == null ? const Value.absent() : Value(c.length),
      lead: c == null ? const Value.absent() : Value(c.lead),
      updatedAt: Value(DateTime.now()),
    );
    await db
        .into(db.itemDays)
        .insert(row, onConflict: DoUpdate((_) => row, target: [db.itemDays.seriesId, db.itemDays.day]));
  }

  // Routines

  Future<String> createRoutine(
          {required String name, required String emoji, required Repeat repeat, List<Details> items = const []}) =>
      db.transaction(() async {
        final id = newId();
        await db.into(db.routines).insert(RoutinesCompanion.insert(id: Value(id), name: name, emoji: emoji));
        await _insertSpan(id, repeat);
        for (final d in items) {
          await _insertItem(id, d);
        }
        return id;
      });

  /// Adds an activity to a routine. Days before [from] are left as they were.
  Future<void> addToRoutine(String routineId, Details d, {Day? from}) => _insertItem(routineId, d, from: from);

  /// Changes a routine. A new [repeat] starts [today], so earlier days keep the old one.
  Future<void> updateRoutine(String id,
          {required String name, required String emoji, required Repeat repeat, required Day today}) =>
      db.transaction(() async {
        await (db.update(db.routines)..where((t) => t.id.equals(id)))
            .write(RoutinesCompanion(name: Value(name), emoji: Value(emoji), updatedAt: Value(DateTime.now())));
        final started = await _endSpans(id, today);
        final from = started && repeat.from < today ? today : repeat.from;
        if (repeat.until != null && repeat.until! < from) return;
        await _insertSpan(id, Repeat(from: from, until: repeat.until, weekdays: repeat.weekdays));
        await _joinSpans(id);
      });

  /// Stops a routine from [today]. Earlier days and their marks stay.
  Future<void> endRoutine(String id, {required Day today}) => db.transaction(() async {
        await _endSpans(id, today);
      });

  /// Removes a routine with all of its history.
  Future<void> deleteRoutine(String id) => db.transaction(() async {
        final series = {
          for (final r in await (db.select(db.routineItems)..where((t) => t.routineId.equals(id))).get()) r.seriesId,
        };
        await (db.delete(db.itemDays)..where((t) => t.seriesId.isIn(series))).go();
        await (db.delete(db.routines)..where((t) => t.id.equals(id))).go();
      });

  /// Chooses whether [winner] replaces [loser] on the days they share.
  Future<void> setTakeover({required String winner, required String loser, required bool on}) => db.transaction(() async {
        await (db.delete(db.takeovers)
              ..where((t) => t.winner.isIn([winner, loser]) & t.loser.isIn([winner, loser])))
            .go();
        if (on) await db.into(db.takeovers).insert(TakeoversCompanion.insert(winner: winner, loser: loser));
      });

  Future<List<SpanRow>> _spans(String routineId) => (db.select(db.routineSpans)
        ..where((t) => t.routineId.equals(routineId))
        ..orderBy([(t) => OrderingTerm(expression: t.fromDay)]))
      .get();

  Future<void> _insertSpan(String routineId, Repeat r) => db.into(db.routineSpans).insert(RoutineSpansCompanion.insert(
      routineId: routineId, fromDay: r.from.number, untilDay: Value(r.until?.number), weekdays: r.weekdays));

  Future<void> _setUntil(String spanId, int? until) => (db.update(db.routineSpans)..where((t) => t.id.equals(spanId)))
      .write(RoutineSpansCompanion(untilDay: Value(until), updatedAt: Value(DateTime.now())));

  /// Ends the schedule the day before [today]. Returns whether it had started.
  Future<bool> _endSpans(String id, Day today) async {
    var started = false;
    for (final s in await _spans(id)) {
      if (s.fromDay >= today.number) {
        await (db.delete(db.routineSpans)..where((t) => t.id.equals(s.id))).go();
        continue;
      }
      started = true;
      if (s.untilDay == null || s.untilDay! >= today.number) await _setUntil(s.id, today.number - 1);
    }
    return started;
  }

  /// Joins neighbouring spans with the same weekdays, so small edits do not pile up.
  Future<void> _joinSpans(String id) async {
    final spans = await _spans(id);
    for (var i = spans.length - 1; i > 0; i--) {
      final (a, b) = (spans[i - 1], spans[i]);
      if (a.weekdays != b.weekdays || a.untilDay != b.fromDay - 1) continue;
      await (db.delete(db.routineSpans)..where((t) => t.id.equals(b.id))).go();
      await _setUntil(a.id, b.untilDay);
      spans[i - 1] = a.copyWith(untilDay: Value(b.untilDay));
    }
  }
}

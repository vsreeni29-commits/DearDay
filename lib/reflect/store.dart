import 'package:drift/drift.dart';

import '../core/day_time.dart';
import '../core/db/database.dart';
import 'rules/ink.dart';
import 'rules/reflection.dart';
import 'rules/span.dart';

/// The only code that touches the Reflections tables.
class ReflectionStore {
  ReflectionStore(this.db);
  final AppDatabase db;

  /// A day's reflections in the order of their times, again after every change.
  Stream<List<Reflection>> watch(Day day) => db.onChange({db.reflections, db.strokes}).asyncMap((_) => read(day));

  Stream<bool> watchAny() => db
      .customSelect('SELECT EXISTS(SELECT 1 FROM reflections) AS found', readsFrom: {db.reflections})
      .watchSingle()
      .map((r) => r.read<bool>('found'));

  Future<List<Reflection>> read(Day day) => db.transaction(() async {
    final rows =
        await (db.select(db.reflections)
              ..where((t) => t.day.equals(day.number))
              ..orderBy([(t) => OrderingTerm(expression: t.start), (t) => OrderingTerm(expression: t.createdAt)]))
            .get();
    final ink = <String, List<Stroke>>{};
    final strokes =
        await (db.select(db.strokes)
              ..where((t) => t.reflectionId.isIn([for (final r in rows) r.id]))
              ..orderBy([(t) => OrderingTerm(expression: t.z), (t) => OrderingTerm(expression: t.id)]))
            .get();
    for (final s in strokes) {
      final spots = unpack(s.points);
      if (spots.isEmpty) continue;
      (ink[s.reflectionId] ??= []).add(Stroke(id: s.id, z: s.z, colour: s.colour, width: s.width, spots: spots));
    }
    return [
      for (final r in rows)
        Reflection(
          id: r.id,
          day: Day(r.day),
          span: Span(r.start, r.finish),
          text: r.body,
          mood: r.mood,
          reactions: r.reactions.isEmpty ? const [] : r.reactions.split(' '),
          paper: r.paper,
          strokes: ink[r.id] ?? const [],
        ),
    ];
  });

  /// Saves the whole page. Ink never changes once it is written, so only new strokes are added and missing ones removed.
  Future<void> save(Reflection r) => db.transaction(() async {
    final row = ReflectionsCompanion(
      day: Value(r.day.number),
      start: Value(r.span.from),
      finish: Value(r.span.to),
      body: Value(r.text),
      mood: Value(r.mood),
      reactions: Value(r.reactions.join(' ')),
      paper: Value(r.paper),
      updatedAt: Value(DateTime.now()),
    );
    final found = await (db.update(db.reflections)..where((t) => t.id.equals(r.id))).write(row);
    if (found == 0) await db.into(db.reflections).insert(row.copyWith(id: Value(r.id)));

    final ids = db.selectOnly(db.strokes)
      ..addColumns([db.strokes.id])
      ..where(db.strokes.reflectionId.equals(r.id));
    final saved = {for (final s in await ids.get()) s.read(db.strokes.id)!}, wanted = {for (final s in r.strokes) s.id};
    await db.batch((b) {
      b.insertAll(db.strokes, [
        for (final s in r.strokes)
          if (!saved.contains(s.id))
            StrokesCompanion.insert(id: Value(s.id), reflectionId: r.id, z: s.z, colour: s.colour, width: s.width, points: pack(s.spots)),
      ]);
      for (final id in saved.difference(wanted)) {
        b.deleteWhere(db.strokes, (t) => t.id.equals(id));
      }
    });
  });

  /// Its ink goes with it.
  Future<void> remove(String id) => (db.delete(db.reflections)..where((t) => t.id.equals(id))).go();
}

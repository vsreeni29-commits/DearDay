import 'day_time.dart';
import 'db/database.dart';

/// Small stored choices, such as when each part of the day starts.
class SettingsStore {
  SettingsStore(this.db);
  final AppDatabase db;

  static const lastBackup = 'last_backup', firstOpened = 'first_opened', backupLater = 'backup_later';
  static const aimLater = 'food_aim_later';
  static const stylusUsed = 'stylus_used', inkColour = 'ink_colour', inkWidth = 'ink_width';

  Stream<Map<String, String>> watch() => db.select(db.settings).watch().map((rows) => {for (final r in rows) r.key: r.value});

  Future<Map<String, String>> read() async => {for (final r in await db.select(db.settings).get()) r.key: r.value};

  Future<void> forget(Iterable<String> keys) => (db.delete(db.settings)..where((t) => t.key.isIn(keys))).go();

  Future<void> write(Map<String, String> values) => db.transaction(() async {
    for (final MapEntry(:key, :value) in values.entries) {
      await db.into(db.settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
    }
  });

  Future<void> saveParts(DayParts parts) {
    if (parts.problem case final problem?) throw ArgumentError(problem);
    return write({for (final p in DayPart.values) 'start_${p.name}': '${parts.startOf(p)}'});
  }

  /// The stored times, or the standard ones when any is missing or unusable.
  static DayParts partsFrom(Map<String, String> values) {
    int? of(DayPart p) => int.tryParse(values['start_${p.name}'] ?? '');
    final (m, a, e, n) = (of(DayPart.morning), of(DayPart.afternoon), of(DayPart.evening), of(DayPart.night));
    if (m == null || a == null || e == null || n == null) return DayParts.standard;
    final parts = DayParts(morning: m, afternoon: a, evening: e, night: n);
    return parts.problem == null ? parts : DayParts.standard;
  }
}

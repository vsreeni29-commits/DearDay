import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

import 'db/database.dart';
import 'settings.dart';

/// How long without a backup before the app reminds the owner.
const backupReminderDays = 7;

/// Whether to remind about a backup. Counts from the last one, or from the first use.
bool backupDue({required DateTime now, DateTime? lastBackup, DateTime? firstOpened, required bool hasEntries}) {
  final since = lastBackup ?? firstOpened;
  return hasEntries && since != null && now.difference(since).inDays >= backupReminderDays;
}

/// A backup problem, worded for the owner.
class BackupProblem implements Exception {
  const BackupProblem(this.message);
  final String message;
  @override
  String toString() => message;
}

/// A file that was checked and is ready to replace what is on the device.
class CheckedBackup {
  const CheckedBackup._(this._data, this.created, this.activities, this.routines);
  final File _data;
  final DateTime created;
  final int activities, routines;
}

/// One file holds everything. It is a zip with a manifest and the database.
class BackupService {
  BackupService(this.db, this.folder);

  static const extension = 'dearday';
  static const _format = 1;

  final AppDatabase db;

  /// The app's private folder.
  final Directory folder;

  File get _incoming => File(p.join(folder.path, 'incoming.sqlite'));
  File get _safety => File(p.join(folder.path, 'before_import.sqlite'));

  Future<Uint8List> export() async {
    final copy = File(p.join(folder.path, 'outgoing.sqlite'));
    try {
      await _copyTo(copy);
      final data = await copy.readAsBytes();
      final manifest = utf8.encode(jsonEncode({
        'app': 'dear_day',
        'format': _format,
        'schema': AppDatabase.version,
        'created': DateTime.now().toUtc().toIso8601String(),
        'crc32': getCrc32(data),
      }));
      return ZipEncoder().encodeBytes(Archive()
        ..addFile(ArchiveFile.bytes('manifest.json', manifest))
        ..addFile(ArchiveFile.bytes('data.sqlite', data)));
    } finally {
      _delete(copy);
    }
  }

  /// Checks a file without changing anything on the device.
  Future<CheckedBackup> check(Uint8List bytes) async {
    const damaged = BackupProblem('This backup file is damaged or incomplete. Nothing was changed.');
    final Map<String, Object?> manifest;
    final Uint8List data;
    try {
      final zip = ZipDecoder().decodeBytes(bytes);
      manifest = jsonDecode(utf8.decode(zip.findFile('manifest.json')!.content)) as Map<String, Object?>;
      if (manifest['app'] != 'dear_day') throw const FormatException();
    } catch (_) {
      throw const BackupProblem('This is not a Dear Day backup file. Nothing was changed.');
    }
    if ((manifest['format'] as int? ?? 0) > _format || (manifest['schema'] as int? ?? 0) > AppDatabase.version) {
      throw const BackupProblem('This backup was made by a newer version of Dear Day. Update the app here first. Nothing was changed.');
    }
    final DateTime created;
    try {
      data = ZipDecoder().decodeBytes(bytes).findFile('data.sqlite')!.content;
      if (getCrc32(data) != manifest['crc32']) throw const FormatException();
      created = DateTime.parse(manifest['created']! as String).toLocal();
    } catch (_) {
      throw damaged;
    }
    _delete(_incoming);
    await _incoming.writeAsBytes(data, flush: true);
    return _open(_incoming, created, damaged);
  }

  /// Opening the copy as a database also brings an older backup up to date.
  Future<CheckedBackup> _open(File file, DateTime created, BackupProblem damaged) async {
    final other = AppDatabase(NativeDatabase(file));
    try {
      final health = await other.customSelect('PRAGMA integrity_check').getSingle();
      if (health.data.values.single != 'ok') throw damaged;
      Future<int> count(TableInfo t) async => (await other.customSelect('SELECT count(*) AS c FROM ${t.actualTableName}').getSingle()).read<int>('c');
      return CheckedBackup._(file, created, await count(other.activities), await count(other.routines));
    } on BackupProblem {
      rethrow;
    } catch (_) {
      throw damaged;
    } finally {
      await other.close();
    }
  }

  /// Replaces everything on this device. It either all happens or nothing does.
  /// What was here before is kept as a safety copy.
  Future<void> replaceWith(CheckedBackup backup) async {
    final fresh = File('${_safety.path}.new');
    await _copyTo(fresh);
    await db.exclusively(() async {
      await db.customStatement('ATTACH DATABASE ? AS incoming', [backup._data.path]);
      try {
        await db.transaction(() async {
          await db.customStatement('PRAGMA defer_foreign_keys = ON');
          for (final t in db.allTables) {
            final columns = t.$columns.map((c) => '"${c.name}"').join(', ');
            await db.customStatement('DELETE FROM main."${t.actualTableName}"');
            await db.customStatement(
                'INSERT INTO main."${t.actualTableName}" ($columns) SELECT $columns FROM incoming."${t.actualTableName}"');
          }
          await SettingsStore(db).write({SettingsStore.lastBackup: backup.created.toIso8601String()});
        });
      } finally {
        await db.customStatement('DETACH DATABASE incoming');
      }
    });
    await fresh.rename(_safety.path);
    _delete(backup._data);
    db.markTablesUpdated(db.allTables);
  }

  bool get canUndo => _safety.existsSync();

  /// Brings back what was here before the last import. What is here now becomes
  /// the new safety copy, so this can be undone too.
  Future<void> undo() async {
    _delete(_incoming);
    await _safety.copy(_incoming.path);
    final last = (await _settingsOf(_safety))[SettingsStore.lastBackup];
    final checked = await _open(_incoming, DateTime.tryParse(last ?? '') ?? _safety.lastModifiedSync(),
        const BackupProblem('The safety copy could not be read. Nothing was changed.'));
    await replaceWith(checked);
  }

  Future<Map<String, String>> _settingsOf(File file) async {
    final other = AppDatabase(NativeDatabase(file));
    try {
      return await SettingsStore(other).read();
    } finally {
      await other.close();
    }
  }

  Future<void> saved() => SettingsStore(db).write({SettingsStore.lastBackup: DateTime.now().toIso8601String()});

  Future<void> _copyTo(File file) async {
    _delete(file);
    await db.customStatement('VACUUM INTO ?', [file.path]);
  }

  static void _delete(File file) {
    if (file.existsSync()) file.deleteSync();
  }
}

import 'dart:typed_data';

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
abstract interface class CheckedBackup {
  DateTime get created;
  int get activities;
  int get routines;
  int get tasks;
  int get reflections;

  /// Entries about money.
  int get money;

  /// Goals and loans.
  int get goals;

  /// Things that were eaten.
  int get food;
}

abstract interface class Backups {
  static const extension = 'dearday';

  Future<Uint8List> export();

  /// Checks a file without changing anything on the device.
  Future<CheckedBackup> check(Uint8List bytes);

  /// Replaces everything on this device. It either all happens or nothing does.
  Future<void> replaceWith(CheckedBackup backup);

  bool get canUndo;

  /// Brings back what was here before the last import.
  Future<void> undo();

  /// Notes that a backup was made just now.
  Future<void> saved();
}

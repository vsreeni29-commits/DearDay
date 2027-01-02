import '../core/backup_rules.dart';
import '../core/db/database.dart';
import '../core/reminders.dart';
import '../core/speech.dart';
import '../food/eyes.dart';
import '../food/pictures.dart';
import '../food/sample_pictures.dart';

export 'platform_web.dart' if (dart.library.io) 'platform_io.dart' show openPlatform;

/// What differs between the installed app and the browser preview.
class AppPlatform {
  const AppPlatform({
    required this.db,
    this.backups,
    this.reminders = const NoReminders(),
    this.speech = const NoSpeech(),
    this.pictures = const SamplePictures(),
    this.eyes = const SampleEyes(),
  });
  final AppDatabase db;

  /// Null in the browser preview, which cannot save files.
  final Backups? backups;
  final ReminderDevice reminders;
  final SpeechDevice speech;

  /// Without a device there is an example to try.
  final Pictures pictures;
  final Eyes eyes;
}

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/backup.dart';
import '../core/db/database.dart';
import '../core/reminders_device.dart';
import '../core/speech.dart';
import '../core/speech_device.dart';
import '../food/eyes_device.dart';
import '../food/pictures_device.dart';
import 'platform.dart';

Future<AppPlatform> openPlatform() async {
  // The app's private folder. On Windows this is under the user's AppData.
  final folder = await getApplicationSupportDirectory();
  final db = AppDatabase(NativeDatabase.createInBackground(File(p.join(folder.path, 'dear_day.sqlite'))));
  return AppPlatform(
    db: db,
    backups: BackupService(db, folder),
    reminders: await LocalReminders.start(),
    speech: Platform.isAndroid ? await DeviceSpeech.start() : const NoSpeech(),
    pictures: const DevicePictures(),
    eyes: DeviceEyes(model: () => _asset('eyes.onnx'), dishes: () => _asset('dishes.gz')),
  );
}

Future<Uint8List> _asset(String name) async => Uint8List.sublistView(await rootBundle.load('assets/food/$name'));

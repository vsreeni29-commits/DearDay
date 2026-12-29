import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'reminders.dart';

/// Hands reminders to Android or Windows, which show them even when the app is
/// closed. The app itself never runs in the background.
class LocalReminders implements ReminderDevice {
  LocalReminders._(this._plugin);
  final FlutterLocalNotificationsPlugin _plugin;

  /// Falls back to no reminders if the device refuses, so the app still opens.
  static Future<ReminderDevice> start() async {
    if (!Platform.isAndroid && !Platform.isWindows) return const NoReminders();
    try {
      final plugin = FlutterLocalNotificationsPlugin();
      await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_reminder'),
          windows: WindowsInitializationSettings(
            appName: 'Dear Day',
            appUserModelId: 'DearDay.DearDay',
            guid: '7d0f2f4e-6b0f-4c5e-9a53-0f6f6f1c8d2b',
            groupName: 'reminders',
          ),
        ),
      );
      return LocalReminders._(plugin);
    } catch (_) {
      return const NoReminders();
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  bool get available => true;

  @override
  Future<bool> allowed() async => await _android?.areNotificationsEnabled() ?? true;

  @override
  Future<bool> ask() async => await _android?.requestNotificationsPermission() ?? true;

  Future<void> _queue = Future.value();

  /// One at a time, so two quick changes cannot get in each other's way.
  @override
  Future<void> sync(List<Reminder> wanted) => _queue = _queue.catchError((_) {}).then((_) => _sync(wanted));

  static const _channel = MethodChannel('dear_day/reminders');

  /// Android drops every waiting reminder when the app is force-stopped, as some
  /// battery savers do. The package still lists them, so Android itself is asked.
  Future<bool> _dropped(Set<int> waiting) async =>
      Platform.isAndroid && waiting.isNotEmpty && await _channel.invokeMethod<bool>('isWaiting', waiting.first) == false;

  Future<void> _sync(List<Reminder> wanted) async {
    var waiting = {for (final r in await _plugin.pendingNotificationRequests()) r.id};
    if (await _dropped(waiting)) {
      await _plugin.cancelAllPendingNotifications();
      waiting = {};
    }
    final changes = reminderChanges(waiting, wanted);
    for (final id in changes.cancel) {
      await _plugin.cancel(id: id);
    }
    for (final r in changes.add) {
      if (!r.at.isAfter(DateTime.now())) continue;
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'reminders',
            'Activity reminders',
            channelDescription: 'Reminders you set on your activities',
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.reminder,
          ),
          windows: WindowsNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }
}

import 'package:dear_day/core/reminders.dart';
import 'package:dear_day/core/reminders_device.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:integration_test/integration_test.dart';

/// Runs on a real device: the device keeps exactly the reminders it is given.
///
///     flutter test integration_test -d windows
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the device keeps and removes reminders as asked', (tester) async {
    final device = await LocalReminders.start();
    expect(device.available, isTrue);
    Future<Set<int>> waiting() async => {for (final r in await FlutterLocalNotificationsPlugin().pendingNotificationRequests()) r.id};
    Reminder reminder(int id) => Reminder(
      id: id,
      at: DateTime.now().add(Duration(days: 1, minutes: id)),
      title: '🏸 Badminton',
      body: 'Starts at 5:30 pm. Bring "both" shuttles & <water>',
    );

    await device.sync([]);
    expect(await waiting(), isEmpty);
    await device.sync([reminder(1), reminder(2), reminder(2000000001)]);
    expect(await waiting(), {1, 2, 2000000001});
    await device.sync([reminder(2), reminder(3)]);
    expect(await waiting(), {2, 3});
    await device.sync([]);
    expect(await waiting(), isEmpty);
  });
}

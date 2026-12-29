import 'package:dear_day/core/reminders.dart';
import 'package:flutter_test/flutter_test.dart';

Reminder r(int id) => Reminder(id: id, at: DateTime(2027, 1, 1, 9), title: 'Yoga', body: 'Starts now');

void main() {
  test('only what differs is sent to the device', () {
    final c = reminderChanges({1, 2, 3}, [r(2), r(4)]);
    expect(c.cancel, unorderedEquals([1, 3]));
    expect(c.add.map((x) => x.id), [4]);
  });

  test('nothing is sent when nothing changed', () {
    final c = reminderChanges({1, 2}, [r(1), r(2)]);
    expect(c.cancel, isEmpty);
    expect(c.add, isEmpty);
  });

  test('all reminders go when none are wanted', () => expect(reminderChanges({7, 8}, []).cancel, unorderedEquals([7, 8])));
}

import 'package:dear_day/activity/rules/agenda.dart';
import 'package:dear_day/activity/rules/model.dart';
import 'package:dear_day/activity/store.dart';
import 'package:dear_day/activity/ui/activity_editor.dart';
import 'package:dear_day/activity/rules/schedule.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// The start time a new activity gets before the owner changes anything.
void main() {
  final day = Day.ymd(2026, 12, 29);
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<String> suggest(List<(int, int)> planned, DayPart part, DateTime now) async {
    final store = ActivityStore(db);
    for (final (start, length) in planned) {
      await store.addOneOff(day, Details(name: 'x', emoji: '⭐', colour: 0, start: start, length: length));
    }
    final schedule = Schedule(await store.read(day.add(-1), day.add(1)), DayParts.standard);
    return clock(suggestStart(Agenda(schedule), day, part, now: now));
  }

  test('the next quarter of an hour', () async => expect(await suggest([], DayPart.morning, DateTime(2026, 12, 29, 8, 10)), '8:15 am'));
  test('after what is planned, without a clash', () async {
    expect(await suggest([(975, 30)], DayPart.afternoon, DateTime(2026, 12, 29, 15, 50)), '4:45 pm');
  });
  test('a gap that is too short is passed over', () async {
    expect(await suggest([(720, 60), (795, 45)], DayPart.afternoon, DateTime(2026, 12, 29, 9)), '2:00 pm');
  });
  test('never in the past when the part is full', () async {
    expect(await suggest([(720, 300)], DayPart.afternoon, DateTime(2026, 12, 29, 14, 40)), '2:45 pm');
  });
}

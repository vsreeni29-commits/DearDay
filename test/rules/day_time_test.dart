import 'package:dear_day/core/day_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parts = DayParts.standard;

  group('Day', () {
    test('keeps its date, weekday and arithmetic', () {
      final tuesday = Day.of(DateTime(2026, 12, 29, 23, 59));
      expect(tuesday, Day.ymd(2026, 12, 29));
      expect(tuesday.weekday, DateTime.tuesday);
      expect(tuesday.add(3), Day.ymd(2027, 1, 1));
      expect(tuesday.date, DateTime(2026, 12, 29));
      expect(tuesday.monday, Day.ymd(2026, 12, 28));
      expect(Day.ymd(2027, 1, 3).monday, Day.ymd(2026, 12, 28));
    });

    test('minutes past midnight land on the next date', () {
      expect(Day.ymd(2026, 12, 29).at(1500), DateTime(2026, 12, 30, 1));
      expect(Day.ymd(2026, 12, 29).at(-30), DateTime(2026, 12, 28, 23, 30));
    });
  });

  group('DayParts', () {
    test('each start is included and each end is excluded', () {
      expect(parts.partAt(5 * 60 - 1), DayPart.night);
      expect(parts.partAt(5 * 60), DayPart.morning);
      expect(parts.partAt(12 * 60 - 1), DayPart.morning);
      expect(parts.partAt(12 * 60), DayPart.afternoon);
      expect(parts.partAt(17 * 60 - 1), DayPart.afternoon);
      expect(parts.partAt(17 * 60), DayPart.evening);
      expect(parts.partAt(21 * 60 - 1), DayPart.evening);
      expect(parts.partAt(21 * 60), DayPart.night);
      expect(parts.partAt(0), DayPart.night);
    });

    test('the period changes exactly four times in a day', () {
      var changes = 0;
      for (var m = 0; m < 1440; m++) {
        if (parts.partAt(m) != parts.partAt((m + 1) % 1440)) changes++;
      }
      expect(changes, 4);
    });

    test('edited times are followed', () {
      const edited = DayParts(morning: 6 * 60 + 30, afternoon: 13 * 60, evening: 18 * 60, night: 22 * 60);
      expect(edited.problem, isNull);
      expect(edited.partAt(6 * 60 + 29), DayPart.night);
      expect(edited.partAt(6 * 60 + 30), DayPart.morning);
      expect(edited.partAt(12 * 60 + 59), DayPart.morning);
      expect(edited.partAt(22 * 60), DayPart.night);
    });

    test('1 am belongs to the day before, and the day changes when Morning starts', () {
      expect(parts.dayOf(DateTime(2026, 12, 30, 1)), Day.ymd(2026, 12, 29));
      expect(parts.dayOf(DateTime(2026, 12, 30, 4, 59)), Day.ymd(2026, 12, 29));
      expect(parts.dayOf(DateTime(2026, 12, 30, 5)), Day.ymd(2026, 12, 30));
    });

    test('periods out of order are refused with a reason', () {
      expect(const DayParts(morning: 300, afternoon: 300, evening: 1020, night: 1260).problem, isNotNull);
      expect(const DayParts(morning: 300, afternoon: 720, evening: 1300, night: 1260).problem, isNotNull);
      expect(const DayParts(morning: 300, afternoon: 720, evening: 1020, night: 1440).problem, isNotNull);
      expect(parts.problem, isNull);
    });

    test('a clock time chosen on a day lands inside that day', () {
      expect(parts.startOn(8 * 60), 8 * 60);
      expect(parts.startOn(60), 1500);
      expect(parts.startOn(5 * 60), 300);
    });
  });

  group('labels', () {
    test('clock times', () {
      expect(clock(0), '12:00 am');
      expect(clock(8 * 60 + 10), '8:10 am');
      expect(clock(12 * 60), '12:00 pm');
      expect(clock(23 * 60 + 5), '11:05 pm');
      expect(clock(1500), '1:00 am');
    });

    test('ranges name am or pm once when it is shared', () {
      expect(clockRange(360, 390), '6:00 to 6:30 am');
      expect(clockRange(570, 720), '9:30 am to 12:00 pm');
      expect(clockRange(1350, 1770), '10:30 pm to 5:30 am');
    });

    test('period hours', () {
      expect(parts.hours(DayPart.morning), '5 am to 12 pm');
      expect(parts.hours(DayPart.afternoon), '12 to 5 pm');
      expect(parts.hours(DayPart.evening), '5 to 9 pm');
      expect(parts.hours(DayPart.night), '9 pm to 5 am');
    });

    test('lengths', () {
      expect(lengthLabel(45), '45 min');
      expect(lengthLabel(60), '1 hr');
      expect(lengthLabel(150), '2 hr 30 min');
    });

    test('a length can be typed or written in several ways', () {
      for (final (text, minutes) in [
        ('45', 45), (' 45. ', 45), ('45 min', 45), ('45m', 45), ('90 minutes', 90), //
        ('1:30', 90), ('0:05', 5), ('1h', 60), ('1 hr', 60), ('2 hours', 120), ('1h30', 90),
        ('1 hr 30 min', 90), ('2 Hours 5 Minutes', 125), ('1.5 h', 90), ('1,5 hr', 90), ('0', 0),
      ]) {
        expect(parseLength(text), minutes, reason: '"$text"');
      }
      for (final text in ['', ' ', 'min', 'h', 'soon', '1:75', '1.5', '3 0', '-5', '12345', '1:3:0']) {
        expect(parseLength(text), isNull, reason: '"$text"');
      }
      for (var m = 1; m <= minutesInDay; m++) {
        expect(parseLength(lengthLabel(m)), m);
      }
    });
  });
}

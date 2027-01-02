import 'dart:math' show min;

import 'package:flutter/foundation.dart';

const minutesInDay = 1440;
const weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// A calendar date with no time attached.
@immutable
class Day implements Comparable<Day> {
  /// Days since 1 January 1970.
  const Day(this.number);

  Day.ymd(int year, int month, int day) : number = _number(year, month, day);
  Day.of(DateTime t) : number = _number(t.year, t.month, t.day);

  final int number;

  static int _number(int y, int m, int d) => (DateTime.utc(y, m, d).millisecondsSinceEpoch / 86400000).floor();

  DateTime get _utc => DateTime.utc(1970, 1, 1 + number);

  /// Local midnight at the start of this date.
  DateTime get date => at(0);

  /// The local clock time [minute] minutes after this date's midnight.
  DateTime at(int minute) => DateTime(_utc.year, _utc.month, _utc.day, 0, minute);

  int get dayOfMonth => _utc.day;
  int get month => _utc.month;
  int get year => _utc.year;

  /// 1 is Monday and 7 is Sunday.
  int get weekday => _utc.weekday;
  Day get monday => add(1 - weekday);
  Day get firstOfMonth => Day.ymd(year, month, 1);
  Day monthsLater(int months) => Day.ymd(year, month + months, 1);

  String get weekdayName => weekdayNames[weekday - 1];
  String get monthName => monthNames[month - 1];

  /// "29 December"
  String get label => '$dayOfMonth $monthName';

  /// "Tue 29 Dec"
  String get shortLabel => '${weekdayName.substring(0, 3)} $dayOfMonth ${monthName.substring(0, 3)}';

  Day add(int days) => Day(number + days);
  bool operator <(Day o) => number < o.number;
  bool operator >(Day o) => number > o.number;
  bool operator <=(Day o) => number <= o.number;
  bool operator >=(Day o) => number >= o.number;

  @override
  int compareTo(Day other) => number.compareTo(other.number);
  @override
  bool operator ==(Object other) => other is Day && other.number == number;
  @override
  int get hashCode => number.hashCode;
  @override
  String toString() => shortLabel;
}

/// Months counted from the year 0, so they can be compared and added.
int monthOf(Day day) => day.year * 12 + day.month - 1;

/// Day 31 of a shorter month is its last day.
Day dayIn(int month, int dayOfMonth) {
  final first = Day.ymd(month ~/ 12, month % 12 + 1, 1), length = first.monthsLater(1).number - first.number;
  return first.add(min(dayOfMonth, length) - 1);
}

enum DayPart {
  morning('Morning'),
  afternoon('Afternoon'),
  evening('Evening'),
  night('Night');

  const DayPart(this.label);
  final String label;
}

/// When each part of the day starts, in minutes from midnight. A day in the app
/// runs from one Morning to the next, so Night carries on past midnight.
@immutable
class DayParts {
  const DayParts({required this.morning, required this.afternoon, required this.evening, required this.night});

  static const standard = DayParts(morning: 300, afternoon: 720, evening: 1020, night: 1260);

  final int morning, afternoon, evening, night;

  int startOf(DayPart part) => switch (part) {
    DayPart.morning => morning,
    DayPart.afternoon => afternoon,
    DayPart.evening => evening,
    DayPart.night => night,
  };

  /// Why these times cannot be used, or null when they are fine.
  String? get problem {
    if (morning < 0 || night >= minutesInDay) return 'Every start time must be between 12:00 am and 11:59 pm.';
    for (final (a, b) in [(DayPart.morning, DayPart.afternoon), (DayPart.afternoon, DayPart.evening), (DayPart.evening, DayPart.night)]) {
      if (startOf(a) >= startOf(b)) return '${b.label} must start after ${a.label}.';
    }
    return null;
  }

  DayPart partAt(int minute) {
    final m = minute % minutesInDay;
    if (m < morning || m >= night) return DayPart.night;
    if (m < afternoon) return DayPart.morning;
    return m < evening ? DayPart.afternoon : DayPart.evening;
  }

  DayPart partOf(DateTime t) => partAt(t.hour * 60 + t.minute);

  /// The day in the app that a moment belongs to.
  Day dayOf(DateTime t) => t.hour * 60 + t.minute < morning ? Day.of(t).add(-1) : Day.of(t);

  /// Turns a clock time picked for a day into minutes from that date's midnight.
  int startOn(int clockMinute) => clockMinute < morning ? clockMinute + minutesInDay : clockMinute;

  String hours(DayPart part) {
    final start = startOf(part);
    final end = startOf(DayPart.values[(part.index + 1) % 4]);
    return _range(start, end, short: true);
  }

  DayParts withStart(DayPart part, int minute) => DayParts(
    morning: part == DayPart.morning ? minute : morning,
    afternoon: part == DayPart.afternoon ? minute : afternoon,
    evening: part == DayPart.evening ? minute : evening,
    night: part == DayPart.night ? minute : night,
  );

  @override
  bool operator ==(Object other) =>
      other is DayParts && other.morning == morning && other.afternoon == afternoon && other.evening == evening && other.night == night;
  @override
  int get hashCode => Object.hash(morning, afternoon, evening, night);
}

(String, String) _split(int minute, bool short) {
  final m = minute % minutesInDay;
  final hour = (m ~/ 60 + 11) % 12 + 1;
  final time = short && m % 60 == 0 ? '$hour' : '$hour:${(m % 60).toString().padLeft(2, '0')}';
  return (time, m < 720 ? 'am' : 'pm');
}

String _range(int start, int end, {required bool short}) {
  final (a, aHalf) = _split(start, short);
  final (b, bHalf) = _split(end, short);
  final shared = aHalf == bHalf && end - start < 720 && end >= start;
  return shared ? '$a to $b $bHalf' : '$a $aHalf to $b $bHalf';
}

/// "8:10 am"
String clock(int minute) {
  final (time, half) = _split(minute, false);
  return '$time $half';
}

/// "6:00 to 6:30 am", or "9:30 am to 12:00 pm"
String clockRange(int start, int end) => _range(start, end, short: false);

/// "2 hr 30 min"
String lengthLabel(int minutes) {
  final h = minutes ~/ 60, m = minutes % 60;
  return [if (h > 0) '$h hr', if (m > 0 || h == 0) '$m min'].join(' ');
}

/// Reads "45", "1:30", "1 hr 30 min" or "1.5 h" as minutes. Null when it is not a length of time.
int? parseLength(String text) {
  final t = text.trim().toLowerCase().replaceAll(',', '.').replaceFirst(RegExp(r'[.\s]+$'), '');
  if (RegExp(r'^(\d{1,2}):([0-5]?\d)$').firstMatch(t) case final m?) return int.parse(m[1]!) * 60 + int.parse(m[2]!);
  final m = RegExp(r'^(?:(\d{1,2}(?:\.\d+)?)\s*h(?:(?:ou)?rs?)?)?\s*(?:(\d{1,4})\s*(?:m(?:in(?:ute)?s?)?)?)?$').firstMatch(t);
  if (m == null || (m[1] == null && m[2] == null)) return null;
  return (double.parse(m[1] ?? '0') * 60).round() + int.parse(m[2] ?? '0');
}

/// Minutes from the day's midnight to [now].
int minuteOn(Day day, DateTime now) => (Day.of(now).number - day.number) * minutesInDay + now.hour * 60 + now.minute;

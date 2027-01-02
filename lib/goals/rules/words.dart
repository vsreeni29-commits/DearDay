import '../../core/day_time.dart';
import '../../money/rules/money.dart';

/// "November 2029"
String monthLabel(int month) => '${monthNames[month % 12]} ${month ~/ 12}';

/// "2 years 11 months"
String spanLabel(int months) {
  final years = months ~/ 12, rest = months % 12;
  return [
    if (years > 0) years == 1 ? '1 year' : '$years years',
    if (rest > 0 || years == 0) rest == 1 ? '1 month' : '$rest months',
  ].join(' ');
}

/// The highest rate that can be entered, in thousandths of a percent. Up to here every step stays an exact whole number.
const mostRate = 60000;

/// Reads "8.5" or "8.65 %" as thousandths of a percent a year. Null when it is not a rate.
int? parseRate(String text) {
  final m = RegExp(r'^\s*(\d{1,3})?(?:\.(\d{0,3}))?\s*%?\s*$').firstMatch(text), whole = m?[1] ?? '', part = m?[2] ?? '';
  if (whole.isEmpty && part.isEmpty) return null;
  final rate = int.parse(whole.isEmpty ? '0' : whole) * 1000 + int.parse(part.padRight(3, '0'));
  return rate > mostRate ? null : rate;
}

/// "8.5"
String plainRate(int rate) {
  final part = '${rate % 1000}'.padLeft(3, '0').replaceFirst(RegExp(r'0+$'), '');
  return '${rate ~/ 1000}${part.isEmpty ? '' : '.$part'}';
}

/// "2nd"
String nth(int day) {
  final end = day % 100 ~/ 10 == 1 ? 'th' : const {1: 'st', 2: 'nd', 3: 'rd'}[day % 10] ?? 'th';
  return '$day$end';
}

/// An amount in whole rupees, for a list. The page of the goal shows the paise. It is rounded down, so that a goal never looks
/// reached before it is.
String savedSoFar(int paise) => rupees(paise ~/ 100 * 100);

/// What is only worked out ahead, such as interest, in whole rupees. Its paise would promise more than anybody can know.
String about(int paise) => rupees((paise + 50) ~/ 100 * 100);

/// The same for a loan, rounded up, so that it never looks paid back while something is owed.
String stillOwed(int paise) => rupees((paise + 99) ~/ 100 * 100);

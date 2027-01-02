import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/goals/rules/words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the list shows whole rupees, and never says that something is reached too early', () {
    expect(
      [
        for (final p in [0, 1, 99, 100, 9813374, 6000000]) savedSoFar(p),
      ],
      ['₹0', '₹0', '₹0', '₹1', '₹98,133', '₹60,000'],
    );
    expect(
      [
        for (final p in [0, 1, 99, 100, 5304974, 6000000]) stillOwed(p),
      ],
      ['₹0', '₹1', '₹1', '₹1', '₹53,050', '₹60,000'],
    );
  });

  test('months and spans', () {
    expect(
      [
        for (final d in [Day.ymd(2029, 11, 3), Day.ymd(2028, 12, 31), Day.ymd(2029, 1, 1)]) monthLabel(monthOf(d)),
      ],
      ['November 2029', 'December 2028', 'January 2029'],
    );
    expect(
      [
        for (final n in [0, 1, 11, 12, 13, 24, 35]) spanLabel(n),
      ],
      ['0 months', '1 month', '11 months', '1 year', '1 year 1 month', '2 years', '2 years 11 months'],
    );
    expect(
      [
        for (final n in [1, 2, 3, 4, 11, 12, 13, 21, 22, 23, 30, 31]) nth(n),
      ],
      [
        '1st', '2nd', '3rd', '4th', '11th', '12th', '13th', '21st', '22nd', '23rd', '30th', '31st', //
      ],
    );
  });

  test('a rate is read as it is written, exactly', () {
    expect(
      {
        for (final t in ['8.5', ' 8.65 %', '12', '0', '7.125%', '.5', '9.', '60']) t: parseRate(t),
      },
      {
        '8.5': 8500, ' 8.65 %': 8650, '12': 12000, '0': 0, '7.125%': 7125, '.5': 500, '9.': 9000, '60': 60000, //
      },
    );
    expect([
      for (final t in ['', ' ', '.', '%', '61', '8.1234', '8,5', 'eight', '-3', '1e3']) parseRate(t),
    ], everyElement(isNull));
    expect(
      [
        for (final r in [8500, 8650, 12000, 0, 7125, 500, 50]) plainRate(r),
      ],
      ['8.5', '8.65', '12', '0', '7.125', '0.5', '0.05'],
    );
    for (var r = 0; r <= mostRate; r += 7) {
      expect(parseRate(plainRate(r)), r);
    }
  });
}

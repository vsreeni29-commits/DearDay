import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/calories.dart';
import 'package:dear_day/food/rules/day.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:flutter_test/flutter_test.dart';

const monday = Day(200);

/// [kcal] eaten on a day, or something without calories on its label.
Entry ate(Day day, double? kcal) => Entry(
  id: '${day.number}-$kcal',
  day: day.number,
  minute: 800,
  name: 'Lunch',
  amount: const Amount(100, Measure.gram),
  per100: Values({Nutrient.energy: ?kcal}),
);

void main() {
  List<Stretch> weeks(List<Entry> entries, {Day? open}) => caloriesOf(entries, monday.add(-13), monday, each: 7, open: open);

  test('each day has its own sum, and a day without an entry has none', () {
    final all = caloriesOf([ate(monday, 500), ate(monday, 700.4), ate(monday.add(-2), 90)], monday.add(-2), monday);
    expect(all.map((s) => s.amount), [90, null, 1200]);
    expect(all.map((s) => s.days), [1, 0, 1]);
    expect(all.last.from, monday);
    expect(all.last.until, monday);
  });

  test('weeks are counted back from the last day', () {
    final all = weeks([]);
    expect(all.map((s) => (s.from, s.until)), [(monday.add(-13), monday.add(-7)), (monday.add(-6), monday)]);
  });

  test('a week is the average of the days on which something was entered', () {
    final all = weeks([ate(monday.add(-1), 1500), ate(monday.add(-1), 500), ate(monday.add(-5), 1000)]);
    expect(all.last.amount, 1500);
    expect(all.last.days, 2);
    expect(all.first.amount, isNull);
  });

  test('a day that is not over does not pull the average down', () {
    final entries = [ate(monday, 200), ate(monday.add(-1), 1800)];
    expect(weeks(entries, open: monday).last.amount, 1800);
    expect(weeks(entries).last.amount, 1000);
    // Alone it is shown as it is.
    expect(weeks([ate(monday, 200)], open: monday).last.amount, 200);
    expect(caloriesOf(entries, monday.add(-1), monday, open: monday).last.amount, 200);
  });

  test('something without calories on its label makes its day and its week not complete', () {
    final all = weeks([ate(monday, 900), ate(monday, null), ate(monday.add(-1), 1100), ate(monday.add(-8), 1000)]);
    expect(all.last.complete, isFalse);
    expect(all.last.amount, 1000);
    expect(all.first.complete, isTrue);
  });

  test('a day on which nothing was measured is not a day without calories', () {
    final all = weeks([ate(monday, null), ate(monday.add(-1), 1400)]);
    expect(all.last.amount, 1400);
    expect(all.last.complete, isFalse);
    expect(weeks([ate(monday, null)]).last.amount, isNull);
    expect(weeks([ate(monday, null)]).last.days, 1);
  });

  test('it is told in words', () {
    final days = caloriesOf([ate(monday, 1840)], monday.add(-1), monday);
    expect(days.last.words, '${monday.shortLabel}: 1,840 kcal');
    expect(days.first.words, '${monday.add(-1).shortLabel}: nothing entered');
    final week = weeks([ate(monday, 1840), ate(monday.add(-1), 1000), ate(monday.add(-7), null)]);
    expect(week.last.words, '${monday.add(-6).shortLabel} to ${monday.shortLabel}: 1,420 kcal a day');
    expect(week.first.words, endsWith(': not measured'));
    expect(weeks([ate(monday, 900), ate(monday, null)]).last.words, endsWith('900 kcal a day, not complete'));
  });

  test('a screen reader says in one sentence what the picture shows', () {
    final days = [ate(monday, 1400), ate(monday.add(-1), 2000.4), ate(monday.add(-2), null)];
    expect(pictureInWords(caloriesOf(days, monday.add(-29), monday)), 'Calories a day in 2 columns, from 1,400 kcal to 2,000 kcal');
    expect(pictureInWords(caloriesOf([ate(monday, 1400)], monday.add(-29), monday)), 'Calories a day in one column, 1,400 kcal');
  });

  test('the lines of the picture are on round numbers, at most four above zero', () {
    for (final (most, step) in const [
      (90.0, 100.0),
      (480.0, 200.0),
      (1400.0, 500.0),
      (2000.0, 500.0),
      (2100.0, 1000.0),
      (4100.0, 2000.0),
      (9000.0, 5000.0),
    ]) {
      expect(stepFor(most), step, reason: '$most');
      expect(most / stepFor(most), lessThanOrEqualTo(4));
    }
  });
}

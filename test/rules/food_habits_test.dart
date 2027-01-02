import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/day.dart';
import 'package:dear_day/food/rules/habits.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  var made = 0;
  Entry ate(int day, int minute, String name, {double count = 1, String? food, bool ml = false}) => Entry(
    id: '${made++}',
    day: day,
    minute: minute,
    name: name,
    amount: Amount(count, const Measure('cup', 200)),
    per100: const Values({Nutrient.energy: 100}),
    food: food ?? 'u$name',
    ml: ml,
  );
  final all = [
    for (var d = 1; d <= 6; d++) ate(d, 1290, 'Milk'),
    ate(1, 480, 'Idli', count: 3),
    ate(3, 500, 'Idli', count: 2),
    ate(5, 490, 'Idli', count: 4),
    ate(4, 490, 'Dosa'),
    ate(6, 800, 'Dal'),
  ];
  List<String> names(DayPart part) => [for (final u in usual(all, part, DayParts.standard)) u.name];

  test('what was eaten at this time of day comes first, then what was eaten most', () {
    expect(names(DayPart.morning), ['Idli', 'Dosa', 'Milk', 'Dal']);
    expect(names(DayPart.night).first, 'Milk');
    expect(names(DayPart.afternoon).first, 'Dal');
  });

  test('it comes with the amount of the last time', () {
    final idli = usual(all, DayPart.morning, DayParts.standard).first;
    expect(idli.amount.count, 4);
    expect(idli.times, 3);
    expect(idli.key, 'uIdli');
  });

  test('foods that were typed in once without being saved go by their name', () {
    final free = [
      for (var d = 0; d < 2; d++)
        Entry(id: '$d', day: d, minute: 480, name: 'Cake', amount: const Amount(1, Measure('piece', 80)), per100: Values.none),
    ];
    expect(usual(free, DayPart.morning, DayParts.standard).single.times, 2);
  });
}

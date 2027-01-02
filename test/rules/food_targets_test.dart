import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/rules/targets.dart';
import 'package:dear_day/food/rules/weight.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const monday = Day(100);

  group('targets', () {
    final all = Targets([
      const Target(Nutrient.protein, monday, TargetKind.atLeast, 90),
      Target(Nutrient.protein, monday.add(10), TargetKind.atLeast, 110),
      Target(Nutrient.energy, monday, TargetKind.atMost, 2000),
      Target(Nutrient.energy, monday.add(5), TargetKind.atMost, null),
    ]);

    test('count from their day on, and earlier days keep the old one', () {
      expect(all.on(monday.add(-1)), isEmpty);
      expect(all.on(monday)[Nutrient.protein]!.amount, 90);
      expect(all.on(monday.add(9))[Nutrient.protein]!.amount, 90);
      expect(all.on(monday.add(10))[Nutrient.protein]!.amount, 110);
    });

    test('one that was taken away is gone from that day on', () {
      expect(all.on(monday.add(4)).keys, contains(Nutrient.energy));
      expect(all.on(monday.add(5)).keys, isNot(contains(Nutrient.energy)));
    });

    test('say how far it is', () {
      final protein = all.on(monday)[Nutrient.protein]!, energy = all.on(monday)[Nutrient.energy]!;
      expect(protein.words(60), '30 g to go');
      expect(protein.words(90), 'Reached');
      expect(protein.words(120), 'Reached');
      expect(energy.words(1500), '500 kcal left');
      expect(energy.words(2000), '0 kcal left');
      expect(energy.words(2150), '150 kcal over');
      expect(energy.over(2150), isTrue);
      expect(protein.over(2150), isFalse);
      expect(protein.part(45), .5);
      expect(protein.part(450), 1);
    });

    test('never say that something is reached or over because of rounding', () {
      final protein = all.on(monday)[Nutrient.protein]!, energy = all.on(monday)[Nutrient.energy]!;
      expect(protein.words(89.96), '0.04 g to go');
      expect(energy.words(2000.3), 'less than 1 kcal over');
    });

    test('when nothing of it was measured nothing is said about it', () {
      expect(all.on(monday)[Nutrient.protein]!.words(null), 'Not measured');
    });
  });

  group('body weight', () {
    test('is read in kilograms with a point or a comma', () {
      expect(parseWeight('72.4'), 72400);
      expect(parseWeight('72,4'), 72400);
      expect(parseWeight(' 72 '), 72000);
      expect(parseWeight('72.45 kg'), 72500, reason: 'scales show one decimal');
      for (final t in ['', '0', '12', '500', 'abc', '7 2', '72.4.1', '-72']) {
        expect(parseWeight(t), isNull, reason: t);
      }
      expect(weightLabel(72400), '72.4 kg');
      expect(weightLabel(72000), '72.0 kg');
    });

    test('the change is told from day to day without an opinion', () {
      final weights = [const Weighed('a', monday, 73000), Weighed('b', monday.add(7), 72400), Weighed('c', monday.add(8), 72400)];
      final all = [for (final w in weights) (day: w.day, amount: w.grams)];
      expect(changeWords(all, monday.add(7), weightLabel), '0.6 kg less than on ${monday.shortLabel}');
      expect(changeWords(all, monday.add(8), weightLabel), 'The same as on ${monday.add(7).shortLabel}');
      expect(changeWords(all, monday, weightLabel), isNull);
      expect(latestOn(weights, monday.add(30))!.grams, 72400);
      expect(latestOn(weights, monday.add(-1)), isNull);
    });

    test('the curve has room above and below, on whole kilograms', () {
      expect(curveScale([72400, 73000], 1000), (72000, 74000));
      expect(curveScale([72000], 1000), (71000, 73000));
      expect(curveScale([60200, 79900], 1000), (60000, 80000));
    });
  });
}

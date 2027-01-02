import 'dart:math';

import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/day.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:flutter_test/flutter_test.dart';

Values of(Map<Nutrient, double> v) => Values(v);

Entry eaten(String name, double count, Measure measure, Map<Nutrient, double> per100, {int minute = 480}) =>
    Entry(id: name, day: 1, minute: minute, name: name, amount: Amount(count, measure), per100: Values(per100));

void main() {
  group('values', () {
    test('what is not there is not measured, and a zero is a zero', () {
      final v = of({Nutrient.energy: 100, Nutrient.cholesterol: 0});
      expect(v[Nutrient.cholesterol], 0);
      expect(v[Nutrient.choline], isNull);
      expect(v.times(2)[Nutrient.energy], 200);
      expect(v.times(2)[Nutrient.choline], isNull);
    });

    test('they can be stored as a text and read again', () {
      final v = of({Nutrient.energy: 128.5, Nutrient.b12: 0, Nutrient.selenium: 3.5});
      expect(Values.read(v.write()), v);
      expect(Values.read(''), of({}));
      // A value this version does not know is left out, and so is one that is no number.
      expect(Values.read('energy:12,unknown:3,protein:x,fat:-2'), of({Nutrient.energy: 12}));
    });
  });

  group('a day', () {
    const cup = Measure('cup', 200), piece = Measure('piece', 40);
    final rice = eaten('Rice', 1.5, cup, {Nutrient.energy: 130, Nutrient.protein: 2.5, Nutrient.choline: 2});
    final idli = eaten('Idli', 3, piece, {Nutrient.energy: 125, Nutrient.protein: 6});

    test('an entry is its count, times the weight of the measure, times the value for 100 g', () {
      expect(rice.grams, 300);
      expect(rice.values[Nutrient.energy], closeTo(390, 1e-9));
      expect(idli.values[Nutrient.protein], closeTo(7.2, 1e-9));
    });

    test('a sum says what it adds up and which foods were not measured', () {
      final day = DayOfFood([rice, idli]);
      final energy = day.total(Nutrient.energy), choline = day.total(Nutrient.choline), selenium = day.total(Nutrient.selenium);
      expect(energy.amount, closeTo(540, 1e-9));
      expect(energy.complete, isTrue);
      expect(choline.amount, closeTo(6, 1e-9));
      expect(choline.complete, isFalse);
      expect(choline.missing.map((e) => e.name), ['Idli']);
      expect(selenium.amount, isNull, reason: 'nothing of it was measured, which is not the same as none');
      expect(selenium.missing, hasLength(2));
    });

    test('the calories shown for each food always add up to the day', () {
      final random = Random(7);
      for (var i = 0; i < 2000; i++) {
        final all = [
          for (var n = 0; n < 1 + random.nextInt(12); n++)
            eaten('Food $n', random.nextDouble() * 4, cup, {Nutrient.energy: random.nextDouble() * 300}),
        ];
        final shown = [for (final e in all) double.parse(e.values[Nutrient.energy]!.toStringAsFixed(0))];
        expect(DayOfFood(all).total(Nutrient.energy).amount, shown.fold(0.0, (a, b) => a + b));
      }
    });

    test('a trace of calories has a share of the day too', () {
      final tea = eaten('Tea', .001, cup, {Nutrient.energy: 1});
      expect(DayOfFood([tea]).sources(Nutrient.energy).single.share, 1);
    });

    test('an empty day has eaten nothing, which is known', () {
      final none = DayOfFood(const []).total(Nutrient.energy);
      expect(none.amount, 0);
      expect(none.complete, isTrue);
    });

    test('water and other things without a weight on the scale do not count as missing', () {
      final nothing = eaten('Nothing', 0, cup, {});
      expect(DayOfFood([rice, nothing]).total(Nutrient.choline).complete, isTrue);
    });

    test('where a nutrient came from, the most first', () {
      final from = DayOfFood([idli, rice]).sources(Nutrient.energy);
      expect([for (final s in from) s.entry.name], ['Rice', 'Idli']);
      expect(from.first.share, closeTo(390 / 540, 1e-9));
    });
  });

  group('numbers as they are shown', () {
    test('they are short, and a little is not nothing', () {
      expect(Nutrient.energy.show(540.4), '540 kcal');
      expect(Nutrient.energy.show(1840), '1,840 kcal');
      expect(Nutrient.protein.show(7.24), '7.2 g');
      expect(Nutrient.protein.show(62.4), '62 g');
      expect(Nutrient.b12.show(0.894), '0.89 mcg');
      expect(Nutrient.calcium.show(3.44), '3.4 mg');
      expect(Nutrient.choline.show(210), '210 mg');
      expect(Nutrient.copper.show(0.004), 'less than 0.01 mg');
      expect(Nutrient.protein.show(0), '0 g');
      expect(Nutrient.protein.show(7), '7 g');
    });

    test('every nutrient has a name, a unit and a group', () {
      expect({for (final n in Nutrient.values) n.label}, hasLength(Nutrient.values.length));
      expect({for (final n in Nutrient.values) n.group}, NutrientGroup.values.toSet());
      for (final wanted in [Nutrient.choline, Nutrient.selenium, Nutrient.protein, Nutrient.b12]) {
        expect(Nutrient.values, contains(wanted));
      }
    });
  });
}

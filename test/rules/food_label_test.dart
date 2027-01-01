import 'dart:io';

import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/catalogue.dart';
import 'package:dear_day/food/rules/day.dart';
import 'package:dear_day/food/rules/food_emoji.dart';
import 'package:dear_day/food/rules/label.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/rules/when.dart';
import 'package:flutter_test/flutter_test.dart';

Entry eaten(int day, int minute, {Values per100 = const Values({Nutrient.energy: 100})}) =>
    Entry(id: '$day-$minute', day: day, minute: minute, name: 'x', amount: const Amount(100, Measure.gram), per100: per100);

void main() {
  group('a label', () {
    test('for 100 g is taken as it stands', () {
      final v = fromLabel(const {Nutrient.energy: 389, Nutrient.protein: 16.9}, of: 100);
      expect(v, const Values({Nutrient.energy: 389, Nutrient.protein: 16.9}));
    });

    test('for one serving is turned into 100 g, and back', () {
      const written = {Nutrient.energy: 120.0, Nutrient.protein: 24.0, Nutrient.sodium: 0.0};
      final v = fromLabel(written, of: 30);
      expect(v[Nutrient.energy], closeTo(400, 1e-9));
      expect(v[Nutrient.protein], closeTo(80, 1e-9));
      expect(v[Nutrient.sodium], 0, reason: 'a written zero is a zero');
      expect(v[Nutrient.iron], isNull, reason: 'what is not written is not measured');
      expect(v.times(.3)[Nutrient.protein], closeTo(24, 1e-9));
    });

    test('is read as numbers are printed', () {
      const wanted = {
        '0': 0.0,
        '0.0': 0.0,
        '12.5': 12.5,
        '12,5': 12.5,
        '.5': .5,
        '1,628': 1628.0,
        '1628': 1628.0,
        '0.125': .125,
        ' 7 ': 7.0,
      };
      expect({for (final w in wanted.keys) w: parseValue(w)}, wanted);
      for (final wrong in ['', 'x', '-1', '1.2.3', '5 g', '1/2', '1234567']) {
        expect(parseValue(wrong), isNull, reason: wrong);
      }
    });

    test('may give kilojoules, and salt instead of sodium', () {
      final v = fromLabel(const {Nutrient.energy: 1628, Nutrient.sodium: 1.5}, of: 100, kilojoules: true, salt: true);
      expect(v[Nutrient.energy], closeTo(389.1, .05));
      expect(v[Nutrient.sodium], closeTo(600, 1e-6));
    });

    test('says what cannot be right', () {
      expect(labelProblem(const Values({Nutrient.protein: 24, Nutrient.carbs: 60, Nutrient.fat: 5, Nutrient.energy: 380})), isNull);
      expect(labelProblem(const Values({Nutrient.protein: 60, Nutrient.carbs: 60})), contains('more than 100 g'));
      expect(labelProblem(const Values({Nutrient.energy: 950})), contains('pure fat'));
      expect(labelProblem(const Values({Nutrient.carbs: 20, Nutrient.sugar: 30})), contains('Sugar'));
      expect(labelProblem(const Values({Nutrient.fat: 20, Nutrient.saturated: 30})), contains('Saturated'));
      expect(labelProblem(const Values({Nutrient.energy: 100})), isNull);
    });

    test('asks about calories that do not fit the rest, without insisting', () {
      const fits = Values({Nutrient.protein: 24, Nutrient.carbs: 60, Nutrient.fat: 5, Nutrient.energy: 380});
      expect(labelDoubt(fits), isNull);
      expect(labelDoubt(fits.withValue(Nutrient.energy, 1590)), contains('381 kcal'));
      expect(labelDoubt(fits.withValue(Nutrient.energy, null)), isNull);
      expect(labelDoubt(const Values({Nutrient.energy: 12, Nutrient.protein: 1, Nutrient.carbs: 1, Nutrient.fat: 0})), isNull);
    });
  });

  group('when it was eaten', () {
    const parts = DayParts.standard;
    test('now, when it is this part of this day', () {
      expect(minuteFor(DayPart.evening, parts, const [], now: 19 * 60 + 20), 19 * 60 + 20);
      // 1 am still belongs to the night that began yesterday.
      expect(minuteFor(DayPart.night, parts, const [], now: 1440 + 60), 1440 + 60);
    });

    test('otherwise with what stands there already, or an hour into the part', () {
      expect(minuteFor(DayPart.morning, parts, const [], now: 19 * 60), 6 * 60);
      expect(minuteFor(DayPart.morning, parts, [eaten(1, 500), eaten(1, 800)], now: 19 * 60), 500);
      expect(minuteFor(DayPart.night, parts, const []), 22 * 60);
    });
  });

  group('the last days', () {
    test('have a place for each day, also for those without entries', () {
      final all = lastDays([eaten(100, 500), eaten(100, 900), eaten(98, 500)], const Day(100), 4, Nutrient.energy);
      expect([for (final d in all) d.day.number], [97, 98, 99, 100]);
      expect([for (final d in all) d.total?.amount], [null, 100, null, 200]);
    });

    test('know when a food was not measured', () {
      final all = lastDays([eaten(100, 500), eaten(100, 900, per100: Values.none)], const Day(100), 1, Nutrient.energy);
      expect(all.single.total!.amount, 100);
      expect(all.single.total!.complete, isFalse);
    });
  });

  group('the sign of a food', () {
    test('goes by its words', () {
      const wanted = {
        'Banana, raw': '🍌', 'Egg, whole, boiled or poached': '🥚', 'Rice, white, cooked, no added fat': '🍚', 'Chicken curry': '🍗', //
        'Bread, chappatti or roti': '🫓', 'Milk, whole': '🥛', 'Coffee, brewed': '☕', 'Eggplant, cooked': '🍆', 'Grapes, raw': '🍇', //
        'Ice cream, vanilla': '🍨',
        'Peanut butter': '🥜',
        'Lady finger chips': '🥔',
        'Pineapple, raw': '🍍',
        'Sweet potato, baked': '🍠', //
        'Dosa, plain': '🫓', 'Gulab jamun': '🍮', 'Corn flakes': '🥣', 'Buttermilk': '🥛', 'Fish curry': '🐟', 'Something else': '🍽️', //
        'Dhokla': '🧆', 'Pani puri': '🥔', 'Puri bhaji': '🧆', 'Instant noodles': '🍝', 'Kaju katli': '🍮', //
      };
      expect({for (final w in wanted.keys) w: foodEmoji(w)}, wanted);
    });

    test('is found for most of the built-in foods', () {
      final foods = Catalogue.read(File('assets/food/foods.gz').readAsBytesSync()).all;
      final without = foods.where((f) => foodEmoji(f.name) == '🍽️').length;
      expect(without / foods.length, lessThan(.25));
    });
  });
}

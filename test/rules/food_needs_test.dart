import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/food/rules/day.dart';
import 'package:dear_day/food/rules/needs.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/rules/targets.dart';
import 'package:dear_day/food/rules/weight.dart';
import 'package:dear_day/food/rules/when.dart';
import 'package:flutter_test/flutter_test.dart';

final _day = Day.ymd(2027, 3, 1);

Person someone({
  Sex sex = Sex.man,
  int age = 25,
  int height = 1700,
  int grams = 65000,
  Lifestyle life = Lifestyle.sitting,
  Aim? aim = Aim.keep,
  Pace pace = Pace.steady,
  Day? from,
}) => Person(from: from ?? _day, sex: sex, born: 2027 - age, height: height, grams: grams, life: life, aim: aim, pace: pace);

Plan plan(Person p) => planFor(p).plan!;
double amount(Plan p, Nutrient n) => p.targets[n]!.amount!;

void main() {
  group('energy', () {
    test('comes out as in the Indian table of 2020', () {
      // Men of 65 kg and women of 55 kg with sedentary, moderate and heavy work.
      for (final (sex, grams, table) in [
        (Sex.man, 65000, [2110, 2710, 3470]),
        (Sex.woman, 55000, [1660, 2130, 2720]),
      ]) {
        for (final (i, life) in [Lifestyle.sitting, Lifestyle.active, Lifestyle.heavy].indexed) {
          final got = plan(someone(sex: sex, grams: grams, height: 1650, life: life)).uses;
          expect(got, closeTo(table[i], table[i] * .015), reason: '$sex $life');
        }
      }
    });

    test('at rest it follows sex, age and weight', () {
      expect(plan(someone()).rest, closeTo(.9 * (15.057 * 65 + 692.2), 1));
      expect(plan(someone(age: 30)).rest, closeTo(.9 * (11.472 * 65 + 873.1), 1));
      expect(plan(someone(age: 60)).rest, closeTo(.9 * (11.711 * 65 + 587.7), 1));
      expect(plan(someone(sex: Sex.woman)).rest, closeTo(.9 * (14.818 * 65 + 486.6), 1));
      expect(plan(someone(sex: Sex.woman, age: 59)).rest, closeTo(.9 * (8.126 * 65 + 845.6), 1));
      expect(plan(someone(sex: Sex.woman, age: 60)).rest, closeTo(.9 * (9.082 * 65 + 658.5), 1));
    });

    test('a pace is kilograms a week and calories a day', () {
      final keep = plan(someone(grams: 80000)), lose = plan(someone(grams: 80000, aim: Aim.lose));
      expect((keep.weekly, keep.energy), (0, (keep.uses / 10).round() * 10));
      expect(lose.weekly, -350);
      expect(lose.energy, closeTo(lose.uses - 385, 6), reason: '0.35 kg of 7,700 kcal over seven days');
      expect(plan(someone(grams: 80000, aim: Aim.lose, pace: Pace.faster)).weekly, -500);
      expect(plan(someone(grams: 80000, aim: Aim.bulk, pace: Pace.gentle)).weekly, 100);
      expect(plan(someone(grams: 80000, aim: Aim.muscleAndFat, pace: Pace.gentle)).weekly, 0);
    });

    test('never falls below what the body uses at rest, and says that it goes slower', () {
      final small = plan(someone(sex: Sex.woman, grams: 55000, height: 1500, aim: Aim.lose, pace: Pace.faster));
      expect(small.energy, 1200);
      expect(small.slower, isTrue);
      expect(small.weekly, closeTo(-(small.uses - 1200) / 1.1, 10));
      final heavy = plan(someone(grams: 110000, aim: Aim.lose, pace: Pace.faster));
      expect(heavy.slower, isFalse);
      expect(heavy.energy, greaterThanOrEqualTo(heavy.rest));
    });

    test('no faster than one percent of the weight when it goes down, and half a percent when it goes up', () {
      expect(plan(someone(grams: 48000, height: 1500, life: Lifestyle.heavy, aim: Aim.lose, pace: Pace.faster)).weekly, -480);
      expect(plan(someone(grams: 50000, aim: Aim.bulk, pace: Pace.faster)).weekly, 250);
    });
  });

  group('protein, fat and carbohydrate', () {
    test('protein goes by the goal and the weight', () {
      double perKg(Aim aim) => amount(plan(someone(grams: 65000, aim: aim, life: Lifestyle.active)), Nutrient.protein) / 65;
      expect(perKg(Aim.keep), closeTo(1, .01));
      expect(perKg(Aim.lose), closeTo(1.4, .01));
      expect(perKg(Aim.loseFat), closeTo(1.6, .01));
      expect(perKg(Aim.bulk), closeTo(1.8, .01));
      expect(perKg(Aim.muscleAndFat), closeTo(2, .01));
      expect(perKg(Aim.cut), closeTo(2.2, .01));
    });

    test('weight above a BMI of 25 asks for no more protein', () {
      final p = plan(someone(grams: 120000, height: 1700, aim: Aim.loseFat));
      expect(amount(p, Nutrient.protein), closeTo(25 * 1.7 * 1.7 * 1.6, 1));
    });

    test('visceral fat and belly fat get the same as building muscle and losing fat', () {
      final base = plan(someone(aim: Aim.muscleAndFat));
      for (final aim in [Aim.muscleAndVisceral, Aim.muscleAndBelly]) {
        final other = plan(someone(aim: aim));
        for (final n in base.targets.keys) {
          expect(amount(other, n), amount(base, n), reason: n.label);
        }
      }
    });

    test('a number of one\'s own keeps the others in proportion', () {
      Target own(Nutrient n, double amount) => Target(n, _day, TargetKind.atMost, amount);
      final p = someone(aim: Aim.loseFat), base = plan(p);
      final energy = planFor(p, own: {Nutrient.energy: own(Nutrient.energy, 2000)}).plan!;
      expect(energy.energy, base.energy, reason: 'what was worked out stays known');
      expect(amount(energy, Nutrient.protein), amount(base, Nutrient.protein));
      expect(amount(energy, Nutrient.fat), closeTo(2000 * .25 / 9, .5));
      expect(
        4 * amount(energy, Nutrient.protein) + 9 * amount(energy, Nutrient.fat) + 4 * amount(energy, Nutrient.carbs),
        closeTo(2000, 9),
      );
      expect(amount(energy, Nutrient.saturated), closeTo(2000 * .1 / 9, .5));
      final protein = planFor(p, own: {Nutrient.protein: own(Nutrient.protein, 150)}).plan!;
      expect(amount(protein, Nutrient.protein), amount(base, Nutrient.protein));
      expect(amount(protein, Nutrient.carbs), closeTo((base.energy - 600 - 9 * amount(protein, Nutrient.fat)) / 4, 1));
      final odd = planFor(p, own: {Nutrient.protein: own(Nutrient.protein, 400), Nutrient.energy: own(Nutrient.energy, 1000)}).plan!;
      expect(odd.targets.containsKey(Nutrient.carbs), isFalse, reason: 'nothing is left for it');
    });

    test('calories are a limit, except when building up', () {
      expect(plan(someone()).targets[Nutrient.energy]!.kind, TargetKind.atMost);
      expect(plan(someone(aim: Aim.bulk)).targets[Nutrient.energy]!.kind, TargetKind.atLeast);
      expect(plan(someone(aim: Aim.bulk)).targets[Nutrient.carbs]!.kind, TargetKind.atLeast);
      expect(plan(someone(aim: Aim.cut)).targets[Nutrient.protein]!.kind, TargetKind.atLeast);
      expect(plan(someone(aim: Aim.cut)).targets[Nutrient.fat]!.kind, TargetKind.atMost);
    });
  });

  group('vitamins, minerals and the rest', () {
    test('are the Indian ones where there are any', () {
      final man = plan(someone(life: Lifestyle.active)), woman = plan(someone(sex: Sex.woman, grams: 55000, life: Lifestyle.active));
      for (final (n, m, w) in const [
        (Nutrient.calcium, 1000.0, 1000.0),
        (Nutrient.iron, 19.0, 29.0),
        (Nutrient.magnesium, 440.0, 370.0),
        (Nutrient.zinc, 17.0, 13.0),
        (Nutrient.b1, 1.8, 1.7),
        (Nutrient.b2, 2.5, 2.4),
        (Nutrient.b3, 18.0, 14.0),
        (Nutrient.b6, 2.4, 1.9),
        (Nutrient.folate, 300.0, 220.0),
        (Nutrient.b12, 2.2, 2.2),
        (Nutrient.vitaminC, 80.0, 65.0),
        (Nutrient.vitaminA, 1000.0, 840.0),
        (Nutrient.vitaminD, 15.0, 15.0),
      ]) {
        expect(amount(man, n), closeTo(m, m * .011), reason: n.label);
        expect(amount(woman, n), closeTo(w, w * .011), reason: n.label);
        expect(man.targets[n]!.why, contains('Indian'), reason: n.label);
      }
    });

    test('are the American ones where India has no number', () {
      final man = plan(someone()), woman = plan(someone(sex: Sex.woman));
      for (final (n, m, w) in const [
        (Nutrient.selenium, 55.0, 55.0),
        (Nutrient.choline, 550.0, 425.0),
        (Nutrient.copper, .9, .9),
        (Nutrient.manganese, 2.3, 1.8),
        (Nutrient.phosphorus, 700.0, 700.0),
        (Nutrient.vitaminE, 15.0, 15.0),
        (Nutrient.vitaminK, 120.0, 90.0),
        (Nutrient.b5, 5.0, 5.0),
      ]) {
        expect((amount(man, n), amount(woman, n)), (m, w), reason: n.label);
        expect(man.targets[n]!.why, contains('American'), reason: n.label);
      }
    });

    test('change with age', () {
      double of(Nutrient n, int age, [Sex sex = Sex.woman]) => amount(plan(someone(sex: sex, age: age)), n);
      expect([of(Nutrient.iron, 50), of(Nutrient.iron, 51)], [29, 19]);
      expect([of(Nutrient.calcium, 50), of(Nutrient.calcium, 51)], [1000, 1200]);
      expect([of(Nutrient.calcium, 70, Sex.man), of(Nutrient.calcium, 71, Sex.man)], [1000, 1200]);
      expect([of(Nutrient.vitaminD, 70), of(Nutrient.vitaminD, 71)], [15, 20]);
    });

    test('vitamins B1, B2, B3 and B6 go with the energy of the person, inside the Indian table', () {
      final sits = plan(someone()), works = plan(someone(life: Lifestyle.heavy));
      expect(amount(sits, Nutrient.b1), closeTo(1.4, .01));
      expect(amount(works, Nutrient.b1), closeTo(2.3, .01));
      expect(amount(plan(someone(grams: 40000, height: 1500, age: 80)), Nutrient.b1), amount(sits, Nutrient.b1));
      expect(amount(plan(someone(grams: 160000, life: Lifestyle.heavy)), Nutrient.b1), amount(works, Nutrient.b1));
    });

    test('what to stay below goes with the calories or is the same for all', () {
      final p = plan(someone());
      for (final (n, part) in const [(Nutrient.saturated, .1), (Nutrient.trans, .01)]) {
        expect(amount(p, n), closeTo(p.energy * part / 9, .5), reason: n.label);
        expect(p.targets[n]!.kind, TargetKind.atMost);
      }
      expect(amount(p, Nutrient.sodium), 2000);
      expect(amount(p, Nutrient.sugar), closeTo(p.energy * .18 / 4, .5));
      expect(amount(p, Nutrient.caffeine), 300);
      expect(amount(p, Nutrient.fibre), closeTo(p.energy * .014, .5));
      expect(amount(plan(someone(sex: Sex.woman, grams: 45000, height: 1500)), Nutrient.fibre), 25);
    });
  });

  group('not for everyone', () {
    test('nobody below 19', () {
      expect(planFor(someone(age: 18)).plan, isNull);
      expect(planFor(someone(age: 18)).problem, contains('19'));
      expect(planFor(someone(age: 19)).plan, isNotNull);
    });

    test('no losing weight with a BMI below 18.5', () {
      for (final aim in Aim.values) {
        final thin = planFor(someone(grams: 53000, height: 1700, aim: aim));
        expect(thin.plan == null, aim.loses, reason: aim.label);
        if (aim.loses) expect(thin.problem, contains('18.5'));
      }
      expect(planFor(someone(grams: 53500, height: 1700, aim: Aim.lose)).plan, isNotNull);
    });

    test('a height and a weight that do not fit together are asked again', () {
      expect(planFor(someone(grams: 30000, height: 2000)).problem, contains('height'));
      expect(planFor(someone(grams: 300000, height: 1400)).problem, contains('height'));
    });
  });

  test('everybody gets numbers that fit together', () {
    var people = 0;
    for (final sex in Sex.values) {
      for (final age in [19, 29, 30, 45, 51, 60, 71, 95]) {
        for (final height in [1400, 1550, 1700, 1850, 2050]) {
          for (final bmi in [16.0, 18.6, 22.0, 26.0, 33.0, 48.0]) {
            for (final life in Lifestyle.values) {
              for (final aim in Aim.values) {
                for (final pace in Pace.values) {
                  final grams = (bmi * height * height / 1e3).round();
                  final p = someone(sex: sex, age: age, height: height, grams: grams, life: life, aim: aim, pace: pace);
                  final got = planFor(p).plan;
                  if (got == null) continue;
                  people++;
                  final why = '$sex $age $height $bmi $life $aim $pace', e = got.energy;
                  final protein = amount(got, Nutrient.protein), fat = amount(got, Nutrient.fat), carbs = amount(got, Nutrient.carbs);
                  if (e < [got.uses, got.rest > 1200 ? got.rest : 1200].reduce((a, b) => a < b ? a : b) - 10) {
                    fail('too few calories: $why');
                  }
                  if (e > got.uses * 1.3 || got.weekly.abs() > 500) fail('too fast: $why');
                  if ((4 * protein + 9 * fat + 4 * carbs - e).abs() > 9) fail('the parts are not the whole: $why');
                  if (carbs < 130 && e >= 1200) fail('too little carbohydrate: $why');
                  if (fat * 9 > e * .3 + 9 || fat * 9 < e * .2 - 9) fail('fat: $why');
                  if (protein * 4 > e * .35 + 4) fail('protein: $why');
                  if (protein < .8 * grams / 1000 && bmi <= 25 && e >= 1200) fail('too little protein: $why');
                  for (final n in Nutrient.values) {
                    final t = got.targets[n];
                    if ((t == null) != Plan.without.containsKey(n)) fail('${n.label}: $why');
                    if (t == null) continue;
                    if (!(t.amount! > 0 && t.amount!.isFinite) || t.why == null || t.from != p.from) fail('${n.label}: $why');
                    if (n.number(t.amount!) != n.number(double.parse(n.number(t.amount!).replaceAll(',', '')))) {
                      fail('not round: ${n.label}');
                    }
                    if (t.amount! > (safeMost(n, age) ?? double.infinity)) fail('above what is safe: ${n.label} $why');
                  }
                }
              }
            }
          }
        }
      }
    }
    expect(people, greaterThan(20000));
  });

  group('details of a person', () {
    test('count from their day on', () {
      final all = Persons([someone(from: _day.add(30), grams: 70000), someone()]);
      expect(all.on(_day.add(-1)), isNull);
      expect(all.on(_day.add(29))!.grams, 65000);
      expect(all.on(_day.add(30))!.grams, 70000);
    });

    test("the owner's own targets come first, and earlier days keep what they had", () {
      final persons = Persons([someone(), someone(from: _day.add(30), aim: null)]);
      final own = Targets([
        Target(Nutrient.protein, _day.add(3), TargetKind.atLeast, 120),
        Target(Nutrient.protein, _day.add(5), TargetKind.atLeast, null),
        Target(Nutrient.water, _day, TargetKind.atLeast, 2000),
      ]);
      expect(targetsOn(_day.add(-1), own, persons), isEmpty);
      expect(targetsOn(_day, own, persons)[Nutrient.protein]!.amount, 65);
      expect(targetsOn(_day, own, persons)[Nutrient.water]!.amount, 2000);
      expect(targetsOn(_day.add(3), own, persons)[Nutrient.protein]!.amount, 120);
      expect(targetsOn(_day.add(3), own, persons)[Nutrient.protein]!.why, isNull);
      expect(targetsOn(_day.add(5), own, persons)[Nutrient.protein]!.amount, 65);
      expect(targetsOn(_day.add(30), own, persons).keys, [Nutrient.water], reason: 'the owner went back to own numbers only');
    });

    test('BMI and the healthy weight for a height', () {
      expect(bmi(1700, 65000), closeTo(22.49, .01));
      expect(healthyWeight(1700), (53500, 66400));
    });
  });

  group('a new weight', () {
    Proposal? after(int grams, {Person? who, Day? on}) {
      final p = who ?? someone(grams: 80000, aim: Aim.lose);
      return proposal(Persons([p]), [Weighed('w', on ?? _day.add(20), grams)], on ?? _day.add(20));
    }

    test('asks when it makes a difference, with the old and the new numbers', () {
      final p = after(77000)!;
      expect(p.now.energy, greaterThan(p.next!.energy));
      expect(p.person.grams, 77000);
      expect(p.person.from, _day.add(20));
      expect(p.reason, contains('77.0 kg'));
    });

    test('does not ask about a little, or about the same weight', () {
      expect(after(79500), isNull);
      expect(after(80000), isNull);
      expect(proposal(Persons([someone(aim: null)]), [Weighed('w', _day, 90000)], _day.add(1)), isNull);
      expect(proposal(Persons(const []), [Weighed('w', _day, 90000)], _day.add(1)), isNull);
    });

    test('does not ask about what the owner set', () {
      final p = someone(grams: 80000, aim: Aim.lose), w = [Weighed('w', _day.add(20), 77000)];
      final own = {
        for (final n in [Nutrient.energy, Nutrient.protein]) n: Target(n, _day, TargetKind.atMost, 100),
      };
      expect(proposal(Persons([p]), w, _day.add(20), own: own), isNull);
      expect(proposal(Persons([p]), w, _day.add(20), own: {...own}..remove(Nutrient.energy)), isNotNull);
    });

    test('a weight that was there before the details were typed in does not ask', () {
      final p = someone(grams: 80000, aim: Aim.lose);
      expect(proposal(Persons([p]), [Weighed('w', _day.add(-3), 70000)], _day.add(5)), isNull);
    });

    test('"Keep the old ones" holds until it changes as much again', () {
      final p = someone(grams: 80000, aim: Aim.lose).declining(77000, _day.add(20));
      expect(after(77000, who: p), isNull);
      expect(after(76500, who: p), isNull);
      expect(after(74000, who: p), isNotNull);
    });

    test('a birthday that moves a need asks too', () {
      final p = someone(sex: Sex.woman, age: 50), next = Day.ymd(2028, 1, 1);
      expect(proposal(Persons([p]), const [], next.add(-1)), isNull);
      final asked = proposal(Persons([p]), const [], next)!;
      expect(asked.reason, contains('51'));
      expect(amount(asked.next!, Nutrient.iron), 19);
      expect(proposal(Persons([p.declining(65000, next)]), const [], next.add(40)), isNull);
    });

    test('a weight that got too low for the goal asks for another goal', () {
      final p = after(53000, who: someone(grams: 56000, aim: Aim.lose))!;
      expect(p.next, isNull);
      expect(p.problem, contains('18.5'));
      expect(after(52500, who: someone(grams: 56000, aim: Aim.lose).declining(53000, _day.add(20))), isNull);
    });
  });

  group('how things are typed in', () {
    test('a height in centimetres, metres or feet', () {
      for (final (text, mm) in const [
        ('170', 1700), ('170 cm', 1700), ('170.5', 1705), ('1.70', 1700), ('1,7 m', 1700), ('1.70m', 1700), //
        ("5'7", 1702),
        ('5\'7"', 1702),
        ('5 ft 7 in', 1702),
        ('5ft 7', 1702),
        ('5’7”', 1702),
        ("6'", 1829),
        ('6 feet', 1829),
        ("5'11", 1803),
      ]) {
        expect(parseHeight(text), mm, reason: text);
      }
      for (final text in ['', '5.7', '17', '300', "5'13", 'tall', '-170', "9'2"]) {
        expect(parseHeight(text), isNull, reason: text);
      }
      expect(heightLabel(1702), "170 cm, 5'7\"");
      expect(heightLabel(1829), "183 cm, 6'0\"");
    });

    test('a year of birth', () {
      expect(parseBorn('1990', _day), 1990);
      for (final text in ['', '90', '2027', '2030', '1899', 'abc']) {
        expect(parseBorn(text, _day), isNull, reason: text);
      }
    });

    test('a waist in centimetres or inches', () {
      expect(parseWaist('84'), 840);
      expect(parseWaist('84.5 cm'), 845);
      expect(parseWaist('33 in'), 838);
      expect(parseWaist('33"'), 838);
      for (final text in ['', '30', '250', 'x']) {
        expect(parseWaist(text), isNull, reason: text);
      }
      expect(waistLabel(845), '84.5 cm');
      expect(curveScale([840, 861], 10), (840, 870));
      expect(curveScale([840], 10), (830, 850));
    });

    test('a waist is compared with the height, and with what is healthy for Indians', () {
      expect(waistWords(1700, Sex.man), 'Half your height is 85 cm. Up to that, and below 90 cm for men, is the healthy side.');
      expect(waistWords(1700, Sex.woman), 'Half your height is 85 cm. Up to that, and below 80 cm for women, is the healthy side.');
    });
  });

  group('how much is fulfilled', () {
    final t = Target(Nutrient.selenium, _day, TargetKind.atLeast, 55, why: 'x'),
        salt = Target(Nutrient.sodium, _day, TargetKind.atMost, 2000);
    test('in percent, and never rounded up to done', () {
      expect(t.fulfilled(32), '58% of 55 mcg, 23 mcg to go');
      expect(t.fulfilled(54.9), '99% of 55 mcg, 0.1 mcg to go');
      expect(t.fulfilled(55), '100% of 55 mcg, reached');
      expect(t.fulfilled(110), '200% of 55 mcg, reached');
      expect(t.fulfilled(null), 'Target 55 mcg', reason: 'that nothing was measured stands where the amount would be');
      expect(salt.fulfilled(null), 'Limit 2,000 mg');
      expect(salt.fulfilled(1200), '60% of 2,000 mg, 800 mg left');
      expect(salt.fulfilled(2004), '101% of 2,000 mg, 4 mg over');
      expect(salt.fulfilled(0), '0% of 2,000 mg, 2,000 mg left');
    });

    test('the BMI, in words', () {
      expect(bmiWords(1700, 72000), 'BMI 24.9. For Indians 18.5 to 23 is healthy, which is 53.5 to 66.4 kg at your height.');
    });

    test('what a pace does to the weight, in words', () {
      expect(weekWords(-350), '0.35 kg less a week');
      expect(weekWords(200), '0.2 kg more a week');
      expect(weekWords(0), 'Your weight stays');
    });

    test('in few words, for the bowls', () {
      expect(t.short(32), '58%, 23 mcg to go');
      expect(t.short(60), '109%, reached');
      expect(salt.short(2100), '105%, 100 mg over');
      expect(t.short(null), 'Not measured');
    });

    test('a usual day is the average of the days that are over', () {
      Total of(double? amount) => Total(amount, const []);
      final days = [
        (day: _day, total: of(30)),
        (day: _day.add(1), total: null),
        (day: _day.add(2), total: of(50)),
        (day: _day.add(3), total: of(null)),
        (day: _day.add(4), total: of(5)),
      ];
      expect(usualDay(days, _day.add(4)), (amount: 40, days: 2));
      expect(usualDay([days.last], _day.add(4)), isNull);
      expect(usualDay(days, _day.add(9))!.days, 3);
    });

    test('the whole day in one line', () {
      final day = fulfilment({
        t.nutrient: t,
        salt.nutrient: salt,
        for (final (n, a) in [(Nutrient.iron, 19.0), (Nutrient.choline, 550.0), (Nutrient.calcium, 1000.0)])
          n: Target(n, _day, TargetKind.atLeast, a),
      }, (n) => const {Nutrient.selenium: 60.0, Nutrient.sodium: 2500.0, Nutrient.iron: 3.0, Nutrient.calcium: 500.0}[n]);
      expect((day.reached, day.of), (1, 3), reason: 'choline was not measured, so nothing can be said about it');
      expect(day.behind, [Nutrient.iron, Nutrient.calcium]);
      expect(day.over, [Nutrient.sodium]);
    });
  });
}

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../core/day_time.dart';
import 'nutrients.dart';
import 'targets.dart';
import 'weight.dart';

// What a healthy adult needs in a day. Every number and where it comes from is listed in
// docs/superpowers/plans/2027-01-02-food-corrections.md.

enum Sex {
  man('Man'),
  woman('Woman');

  const Sex(this.label);
  final String label;
}

/// How much the days of a person ask for, as times of what the body uses at rest.
enum Lifestyle {
  sitting('I sit most of the day', 'A desk, a car, little walking', 1.4),
  some('I sit, and I exercise or walk', 'About an hour on most days', 1.6),
  active('I am on my feet, or train hard', 'On most days', 1.8),
  heavy('I do heavy work with my body', 'Such as farming, building or carrying', 2.3);

  const Lifestyle(this.label, this.below, this.times);
  final String label, below;
  final double times;
}

const _noPlace =
    'No food or exercise can choose where fat goes, so the numbers are the same as for losing fat. Your waist shows how it goes.';

/// What a person wants to reach. Its [paces] are grams of body weight in a week.
enum Aim {
  bulk('Build muscle (bulk)', 'More calories than you use, with strength training.', 1.8, .3, [100, 200, 350]),
  lose('Lose weight', 'Fewer calories than you use.', 1.4, .3, [-200, -350, -500]),
  cut('Cut', 'Fewer calories and the most protein, to keep your muscles. With strength training.', 2.2, .25, [-200, -350, -500]),
  loseFat('Lose fat', 'Fewer calories and more protein, so that less muscle goes.', 1.6, .25, [-200, -350, -500]),
  muscleAndFat('Build muscle and lose fat', 'About the calories you use, with much protein. With strength training.', 2, .25, [
    0,
    -150,
    -300,
  ]),
  muscleAndVisceral('Build muscle and lose visceral fat', _noPlace, 2, .25, [0, -150, -300]),
  muscleAndBelly('Build muscle and lose belly fat', _noPlace, 2, .25, [0, -150, -300]),
  keep('Keep my weight', 'The calories you use.', 1, .3, [0, 0, 0]);

  const Aim(this.label, this.below, this.protein, this.fat, this.paces);
  final String label, below;

  /// Grams for each kilogram of weight, and the part of the calories.
  final double protein, fat;
  final List<int> paces;

  bool get loses => paces.last < 0;
  bool get builds => paces.last > 0;
}

enum Pace {
  gentle('Gentle'),
  steady('Steady'),
  faster('Faster');

  const Pace(this.label);
  final String label;
}

/// What the targets are worked out from, from a day on. Without an [aim] the app works nothing out from then on.
@immutable
class Person {
  const Person({
    required this.from,
    required this.sex,
    required this.born,
    required this.height,
    required this.grams,
    required this.life,
    required this.aim,
    this.pace = Pace.steady,
    this.declined,
  });
  final Day from;
  final Sex sex;

  /// A year, millimetres and grams.
  final int born, height, grams;
  final Lifestyle life;
  final Aim? aim;
  final Pace pace;

  /// A weight and a day whose new targets the owner did not want.
  final (int, Day)? declined;

  /// The age that is reached this year.
  int ageOn(Day day) => day.year - born;
  int get age => ageOn(from);

  Person copyWith({Day? from, int? grams, Aim? aim, Pace? pace}) => Person(
    from: from ?? this.from,
    sex: sex,
    born: born,
    height: height,
    grams: grams ?? this.grams,
    life: life,
    aim: aim ?? this.aim,
    pace: pace ?? this.pace,
  );

  /// From [day] on only what the owner types in counts. The details stay for the next time.
  Person stopping(Day day) => Person(from: day, sex: sex, born: born, height: height, grams: grams, life: life, aim: null, pace: pace);
  Person declining(int grams, Day day) =>
      Person(from: from, sex: sex, born: born, height: height, grams: this.grams, life: life, aim: aim, pace: pace, declined: (grams, day));

  @override
  bool operator ==(Object other) =>
      other is Person &&
      (from, sex, born, height, grams, life, aim, pace, declined) ==
          (other.from, other.sex, other.born, other.height, other.grams, other.life, other.aim, other.pace, other.declined);
  @override
  int get hashCode => Object.hash(from, sex, born, height, grams, life, aim, pace, declined);
}

/// Every version of the details there ever was.
class Persons {
  Persons(Iterable<Person> all) : all = [...all]..sort((a, b) => a.from.compareTo(b.from));
  final List<Person> all;

  Person? on(Day day) => all.where((p) => p.from <= day).lastOrNull;
}

/// What comes out for a person.
@immutable
class Plan {
  const Plan({
    required this.rest,
    required this.uses,
    required this.energy,
    required this.weekly,
    required this.slower,
    required this.targets,
  });

  /// Calories a day: what the body uses at rest, what it uses in all, and the target.
  final int rest, uses, energy;

  /// Grams of body weight in a week that the target leads to, and whether that is slower than wished for.
  final int weekly;
  final bool slower;
  final Map<Nutrient, Target> targets;

  /// What has no target, and why.
  static const without = {
    Nutrient.mono: 'The tables give no number for it.',
    Nutrient.cholesterol: 'The tables give no number for it.',
    Nutrient.water: 'The app knows only the water in food, and not all that you drink.',
    Nutrient.alcohol: 'Nobody needs any.',
  };
}

double bmi(int height, int grams) => grams * 1000 / (height * height);

/// The grams between which the BMI is 18.5 to 23, which is healthy for Indians.
(int, int) healthyWeight(int height) => ((18.5 * height * height / 1e5).ceil() * 100, (23 * height * height / 1e5).floor() * 100);

/// "BMI 24.9. For Indians 18.5 to 23 is healthy, which is 53.5 to 66.4 kg at your height."
String bmiWords(int height, int grams) {
  final (low, high) = healthyWeight(height);
  return 'BMI ${bmi(height, grams).toStringAsFixed(1)}. For Indians 18.5 to 23 is healthy, '
      'which is ${(low / 1000).toStringAsFixed(1)} to ${weightLabel(high)} at your height.';
}

const _indian = 'Indian table of 2020 (ICMR-NIN)',
    _american = 'American table (NIH), because the Indian one has no number',
    _who = 'World Health Organization';
const _byEnergy = '$_indian, by the calories your body uses';

/// For men, for women, and where it is from.
const _everyone = {
  Nutrient.calcium: (1000.0, 1000.0, _indian),
  Nutrient.magnesium: (440.0, 370.0, _indian),
  Nutrient.iron: (19.0, 29.0, _indian),
  Nutrient.zinc: (17.0, 13.0, _indian),
  Nutrient.folate: (300.0, 220.0, _indian),
  Nutrient.b12: (2.2, 2.2, _indian),
  Nutrient.vitaminC: (80.0, 65.0, _indian),
  Nutrient.vitaminA: (1000.0, 840.0, _indian),
  Nutrient.vitaminD: (15.0, 15.0, '$_indian. Most of it comes from sunlight on the skin, and little food has it'),
  Nutrient.omega3: (2.2, 2.2, _indian),
  Nutrient.poly: (8.8, 8.8, '$_indian: 6.6 g of omega-6 and 2.2 g of omega-3'),
  Nutrient.potassium: (3800.0, 3800.0, 'Dietary Guidelines for Indians 2024'),
  Nutrient.phosphorus: (700.0, 700.0, _american),
  Nutrient.selenium: (55.0, 55.0, _american),
  Nutrient.copper: (.9, .9, _american),
  Nutrient.manganese: (2.3, 1.8, _american),
  Nutrient.vitaminE: (15.0, 15.0, _american),
  Nutrient.vitaminK: (120.0, 90.0, _american),
  Nutrient.b5: (5.0, 5.0, _american),
  Nutrient.choline: (550.0, 425.0, _american),
};

/// The Indian table gives these for moderate work, with 2,710 and 2,130 kcal.
const _withEnergy = {Nutrient.b1: (1.8, 1.7), Nutrient.b2: (2.5, 2.4), Nutrient.b3: (18.0, 14.0), Nutrient.b6: (2.4, 1.9)};

/// More than this every day, over a long time, can harm. From the American tables, and only where food counts too.
double? safeMost(Nutrient n, int age) => switch (n) {
  Nutrient.calcium => age > 50 ? 2000 : 2500,
  Nutrient.phosphorus => age > 70 ? 3000 : 4000,
  Nutrient.iron => 45,
  Nutrient.zinc => 40,
  Nutrient.copper => 10,
  Nutrient.manganese => 11,
  Nutrient.selenium => 400,
  Nutrient.vitaminC => 2000,
  Nutrient.vitaminD => 100,
  Nutrient.b6 => 100,
  Nutrient.choline => 3500,
  _ => null,
};

double _atRest(Sex sex, int age, double kg) =>
    .9 *
    switch ((sex, age)) {
      (Sex.man, < 30) => 15.057 * kg + 692.2,
      (Sex.man, < 60) => 11.472 * kg + 873.1,
      (Sex.man, _) => 11.711 * kg + 587.7,
      (Sex.woman, < 30) => 14.818 * kg + 486.6,
      (Sex.woman, < 60) => 8.126 * kg + 845.6,
      (Sex.woman, _) => 9.082 * kg + 658.5,
    };

/// Seven days of it are a gram of body weight, which holds 7.7 kcal.
const _gram = 1.1;

/// The targets of [p], or in words why there are none. Where the owner has [own] numbers for calories, protein or fat, the others
/// are shared out around them.
({Plan? plan, String? problem}) planFor(Person p, {Map<Nutrient, Target> own = const {}}) {
  final aim = p.aim, age = p.age, mass = bmi(p.height, p.grams), kg = p.grams / 1000;
  if (aim == null) return (plan: null, problem: null);
  if (age < 19) return (plan: null, problem: 'These tables are for people from 19 on. Type in your own targets, best with a doctor.');
  if (mass < 12 || mass > 80) return (plan: null, problem: 'The height and the weight do not fit together. Look at both again.');
  if (aim.loses && mass < 18.5) {
    return (
      plan: null,
      problem: 'Your BMI is below 18.5, so losing weight would not be healthy. Choose to keep your weight or to build muscle.',
    );
  }
  final rest = _atRest(p.sex, age, kg), uses = rest * p.life.times;
  final most = p.grams * (aim.builds ? .005 : .01), wished = aim.paces[p.pace.index].toDouble().clamp(-most, most);
  final least = math.min(uses, math.max(rest, 1200));
  final calories = math.max(uses + wished * _gram, least);
  final energy = (calories / 10).round() * 10, weekly = (calories - uses) / _gram;

  final all = own[Nutrient.energy]?.amount ?? energy.toDouble();
  final protein = math.min(aim.protein * math.min(kg, 25 * p.height * p.height / 1e6), all * .35 / 4).roundToDouble();
  final withProtein = 4 * (own[Nutrient.protein]?.amount ?? protein);
  // Where little is left for carbohydrate, fat makes way for it down to a fifth of the calories.
  final fat = math.min(all * aim.fat, math.max(all * .2, all - withProtein - 4 * 131)) / 9;
  final share = '${(aim.fat * 100).round()}% of your calories';

  final targets = <Nutrient, Target>{};
  void set(Nutrient n, double amount, String why, [TargetKind kind = TargetKind.atLeast]) =>
      targets[n] = Target(n, p.from, kind, double.parse(n.number(amount).replaceAll(',', '')), why: why);
  const below = TargetKind.atMost;
  final energyKind = aim.builds ? TargetKind.atLeast : below;
  set(Nutrient.energy, energy.toDouble(), 'From your weight, height, age, days, goal and pace', energyKind);
  set(Nutrient.protein, protein, '${plain(aim.protein)} g for each kilogram of weight, for "${aim.label.toLowerCase()}"');
  set(Nutrient.fat, fat, fat * 9 < all * aim.fat - 9 ? 'Less than $share, so that enough is left for carbohydrate' : share, below);
  final carbs = (all - withProtein - 9 * (own[Nutrient.fat]?.amount ?? targets[Nutrient.fat]!.amount!)) / 4;
  if (carbs >= 1) set(Nutrient.carbs, carbs, 'What protein and fat leave of your calories', energyKind);
  set(Nutrient.fibre, math.max(25, all * .014), all * .014 > 25 ? 'American table: 14 g for 1,000 kcal' : '$_who: at least 25 g');
  set(Nutrient.saturated, all * .1 / 9, '$_who: up to 10% of your calories', below);
  set(Nutrient.trans, all * .01 / 9, '$_who: up to 1% of your calories', below);
  set(
    Nutrient.sugar,
    all * .18 / 4,
    'European food labels: 90 g with 2,000 kcal. It counts the sugar of fruit and milk too, because foods do not tell it apart',
    below,
  );
  set(Nutrient.sodium, 2000, 'Dietary Guidelines for Indians 2024: 5 g of salt', below);
  set(Nutrient.caffeine, 300, 'Dietary Guidelines for Indians 2024', below);
  _everyone.forEach((n, v) => set(n, p.sex == Sex.man ? v.$1 : v.$2, v.$3));
  final part = (uses / (p.sex == Sex.man ? 2710 : 2130)).clamp(.78, 1.28);
  _withEnergy.forEach((n, v) => set(n, (p.sex == Sex.man ? v.$1 : v.$2) * part, _byEnergy));
  const american = 'American table (NIH), for your age';
  if (age > 70 || age > 50 && p.sex == Sex.woman) set(Nutrient.calcium, 1200, american);
  if (age > 70) set(Nutrient.vitaminD, 20, '$american. Most of it comes from sunlight on the skin');
  if (age > 50 && p.sex == Sex.woman) {
    set(Nutrient.iron, 19, '$_indian, the number for men. The American table gives women the same as men from 51 on');
  }
  return (
    plan: Plan(
      rest: rest.round(),
      uses: uses.round(),
      energy: energy,
      weekly: (weekly / 10).round() * 10,
      slower: (weekly - wished).abs() > 10,
      targets: targets,
    ),
    problem: null,
  );
}

/// The targets of a day: the owner's own ones first, and below them what was worked out.
Map<Nutrient, Target> targetsOn(Day day, Targets own, Persons persons) {
  final p = persons.on(day), typed = own.on(day);
  return {...?(p == null ? null : planFor(p, own: typed).plan?.targets), ...typed};
}

/// New targets that wait for a yes or a no.
@immutable
class Proposal {
  const Proposal({required this.person, required this.reason, required this.now, this.next, this.problem});

  /// The details as they would be from today on.
  final Person person;
  final String reason;
  final Plan now;

  /// Null where the goal does not fit any more, and [problem] says why.
  final Plan? next;
  final String? problem;
}

/// Whether going from one to the other is worth a question. What the owner typed in stays as it is either way.
bool _differ(Plan? a, Plan? b, Map<Nutrient, Target> own) {
  if (a == null || b == null) return a != b;
  double by(Nutrient n) => own.containsKey(n) ? 0 : ((a.targets[n]?.amount ?? 0) - (b.targets[n]?.amount ?? 0)).abs();
  return by(Nutrient.energy) >= 50 || by(Nutrient.protein) >= 5 || _everyone.keys.any((n) => by(n) > 0);
}

/// What a new weight, or a year that went by, changes. Null where there is nothing to ask.
Proposal? proposal(Persons persons, List<Weighed> weights, Day today, {Map<Nutrient, Target> own = const {}}) {
  Plan? of(Person p) => planFor(p, own: own).plan;
  final p = persons.on(today), now = p == null ? null : of(p);
  if (p == null || now == null) return null;
  final weighed = latestOn(weights, today), grams = weighed == null || weighed.day < p.from ? p.grams : weighed.grams;
  final person = p.copyWith(from: today, grams: grams), next = of(person);
  if (!_differ(now, next, own)) return null;
  if (p.declined case (final was, final day) when !_differ(of(p.copyWith(from: day, grams: was)), next, own)) return null;
  return Proposal(
    person: person,
    now: now,
    next: next,
    problem: planFor(person).problem,
    reason: grams == p.grams
        ? 'You turn ${person.age} this year, and the tables change with that.'
        : 'You weigh ${weightLabel(grams)} now. Your targets were worked out with ${weightLabel(p.grams)}.',
  );
}

/// How a whole day stands. Only what was measured counts.
({int reached, int of, List<Nutrient> behind, List<Nutrient> over}) fulfilment(
  Map<Nutrient, Target> targets,
  double? Function(Nutrient) eaten,
) {
  final behind = <(Nutrient, double)>[], over = <Nutrient>[];
  var reached = 0;
  for (final t in targets.values) {
    final amount = eaten(t.nutrient);
    if (amount == null) continue;
    if (t.over(amount)) over.add(t.nutrient);
    if (t.kind == TargetKind.atMost) continue;
    t.reached(amount) ? reached++ : behind.add((t.nutrient, t.part(amount)));
  }
  behind.sort((a, b) => a.$2.compareTo(b.$2));
  return (reached: reached, of: reached + behind.length, behind: [for (final b in behind) b.$1], over: over);
}

/// What so many grams in a week mean: "0.35 kg less a week"
String weekWords(int weekly) =>
    weekly == 0 ? 'Your weight stays' : '${plain(weekly.abs() / 1000)} kg ${weekly < 0 ? 'less' : 'more'} a week';

/// "1.8", "2"
String plain(double number) => number == number.roundToDouble() ? '${number.round()}' : '$number';

/// Reads "170", "1.70 m" and "5'7" as millimetres. "5.7" could be either, so it is asked again.
int? parseHeight(String text) {
  final t = text.trim().toLowerCase().replaceAll(',', '.').replaceAll(RegExp('[’′]'), "'").replaceAll(RegExp('[”″]|\'\''), '"');
  double? mm;
  if (RegExp(r'^(\d{3}(?:\.\d)?)\s*(?:cm)?$').firstMatch(t) case final m?) mm = double.parse(m[1]!) * 10;
  if (RegExp(r'^([12](?:\.\d{1,2})?)\s*m?$').firstMatch(t) case final m?) mm = double.parse(m[1]!) * 1000;
  if (RegExp(r'''^(\d)\s*(?:'|ft|feet|foot)\s*(?:(\d{1,2})\s*(?:"|in|inch|inches)?)?$''').firstMatch(t) case final m?) {
    final inches = int.parse(m[2] ?? '0');
    if (inches < 12) mm = (int.parse(m[1]!) * 12 + inches) * 25.4;
  }
  return mm != null && mm >= 1200 && mm <= 2300 ? mm.round() : null;
}

/// "170 cm, 5'7""
String heightLabel(int mm) {
  final inches = (mm / 25.4).round();
  return '${(mm / 10).round()} cm, ${inches ~/ 12}\'${inches % 12}"';
}

int? parseBorn(String text, Day today) {
  final year = RegExp(r'^\d{4}$').hasMatch(text.trim()) ? int.parse(text.trim()) : null;
  return year != null && year >= 1900 && year < today.year ? year : null;
}

/// Reads "84", "84.5 cm" and "33 in" as millimetres.
int? parseWaist(String text) {
  final m = RegExp(r'^(\d{2,3}(?:\.\d{1,2})?)\s*(cm|in|inch|inches|")?$')
      .firstMatch(text.trim().toLowerCase().replaceAll(',', '.').replaceAll('”', '"'));
  if (m == null) return null;
  final mm = (double.parse(m[1]!) * (m[2] == null || m[2] == 'cm' ? 10 : 25.4)).round();
  return mm >= 400 && mm <= 2000 ? mm : null;
}

/// "84.5 cm"
String waistLabel(int mm) => '${(mm / 10).toStringAsFixed(1)} cm';

/// What a waist is healthy below, for this height and for Indians.
String waistWords(int height, Sex sex) =>
    'Half your height is ${(height / 20).round()} cm. Up to that, and below '
    '${sex == Sex.man ? '90 cm for men' : '80 cm for women'}, is the healthy side.';

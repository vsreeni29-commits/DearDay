# Food corrections: units and targets worked out for a person

**Goal:** Each nutrient in its proper unit with right values, and targets that the app works out from weight, height, age, lifestyle and a goal, with how much of each is fulfilled.

**Architecture:** The rules are in two files without screens and database: `needs.dart` (person, goal, pace, energy, needs) and `targets.dart` (worked-out targets below the owner's own ones, what is fulfilled). The details of the person are one row per day they changed. Worked-out targets are not stored, they come from that row, so earlier days keep theirs.

**Spec:** `docs/DECISIONS.md` sections 4j and 4k.

## Units and values

- "mcg" instead of "µg" everywhere. The numbers of selenium, vitamins A, D, K, B9 and B12 were right.
- The package with the Indian food tables holds vitamin B6 of all 117 fish and shellfish 1,000 times too high: divided by 1,000. Two egg entries with 4.4 mg: taken as not measured.
- American table: manganese and copper of a few formula and shake powders stand in mcg under mg, and one baby food has 2,732 mg of vitamin C. Taken as not measured.
- Packets: an amount that cannot be true for a food that is no supplement is taken as not measured.
- A test holds every built-in food against these limits.
- Version 9 of the database corrects the vitamin B6 in what was already eaten.

## Energy

| What | Value | Source |
|---|---|---|
| At rest | 0.9 times the FAO/WHO/UNU equation for sex, age and weight | ICMR-NIN 2020, brief note; FAO 2004, table 5.2 |
| Men 18 to 29, 30 to 59, 60 and over | 15.057 kg + 692.2, 11.472 kg + 873.1, 11.711 kg + 587.7 | FAO 2004 |
| Women, the same ages | 14.818 kg + 486.6, 8.126 kg + 845.6, 9.082 kg + 658.5 | FAO 2004 |
| Sitting most of the day | times 1.4 | ICMR-NIN 2020 |
| Sitting, with exercise or a long walk on most days | times 1.6 | within FAO's 1.40 to 1.69 |
| On the feet, or hard training on most days | times 1.8 | ICMR-NIN 2020, from its table |
| Heavy physical work | times 2.3 | ICMR-NIN 2020, from its table |
| A kilogram of body weight | 7,700 kcal | usual estimate |
| Least calories | what the body uses at rest, and never below 1,200 | NICE calls 800 to 1,200 a low-energy diet that needs supervision |
| Fastest loss | 0.5 kg a week, and never more than 1% of the weight | Dietary Guidelines for Indians 2024; Helms 2014 |

Checked against the Indian table: a man of 65 kg comes to 2,110, 2,710 and 3,470 kcal there.

| Goal | Gentle, steady, faster, in g a week | Protein a kg | Fat, share of energy |
|---|---|---|---|
| Keep my weight | 0 | 1.0 g | 30% |
| Build muscle (bulk) | +100, +200, +350 | 1.8 g | 30% |
| Lose weight | -200, -350, -500 | 1.4 g | 30% |
| Lose fat | -200, -350, -500 | 1.6 g | 25% |
| Cut | -200, -350, -500 | 2.2 g | 25% |
| Build muscle and lose fat, or visceral fat, or belly fat | 0, -150, -300 | 2.0 g | 25% |

Protein: ICMR-NIN 2020 (1 g for a cereal-based diet), ISSN 2017 (1.4 to 2.0 g), Iraki 2019 (1.6 to 2.2 g), Helms 2014 (2.3 to 3.1 g a kg of lean mass). It is counted for at most the weight at a BMI of 25. Carbohydrate is the rest. Below 130 g of it, fat goes down to 20% and then protein to 30% of energy.

BMI: below 18.5 low, 18.5 to 23 healthy, above 23 and above 27.5 as in the Dietary Guidelines for Indians 2024. Waist: less than half the height (NICE), and for Indians less than 90 cm for men and 80 cm for women.

## Needs a day, men and women

| Nutrient | Men | Women | Source |
|---|---|---|---|
| Calcium, mg | 1,000 | 1,000, from 51 on 1,200 | India, then USA |
| Iron, mg | 19 | 29, from 51 on 19 | India. From 51 on as for men, because the American table sets both equal then |
| Magnesium, mg | 440 | 370 | India |
| Zinc, mg | 17 | 13 | India |
| Vitamins B1, B2, B3, B6, mg | 1.8, 2.5, 18, 2.4 | 1.7, 2.4, 14, 1.9 | India, for moderate work with 2,710 and 2,130 kcal. They follow the energy of the person |
| Folate, B12, mcg | 300, 2.2 | 220, 2.2 | India |
| Vitamins C (mg), A (mcg) | 80, 1,000 | 65, 840 | India |
| Vitamin D, mcg | 15, from 71 on 20 | the same | India (600 IU), then USA |
| Omega-3, all polyunsaturated fat, g | 2.2, 8.8 | the same | India |
| Potassium, mg | 3,800 | 3,800 | Dietary Guidelines for Indians 2024 |
| Sodium, mg, at most | 2,000 | 2,000 | Dietary Guidelines for Indians 2024 and WHO, 5 g of salt |
| Caffeine, mg, at most | 300 | 300 | Dietary Guidelines for Indians 2024 |
| Phosphorus 700, selenium 55 mcg, copper 0.9 mg, vitamin E 15 mg, B5 5 mg | the same | the same | USA |
| Manganese, mg; vitamin K, mcg; choline, mg | 2.3, 120, 550 | 1.8, 90, 425 | USA |
| Fibre, g | 14 for 1,000 kcal, at least 25 | the same | USA, WHO |
| Saturated fat, trans fat, at most | 10%, 1% of energy | the same | WHO |
| Sugar, at most | 18% of energy, 90 g at 2,000 kcal | the same | European label value, because the foods only tell all sugar together |

Without a number: monounsaturated fat, cholesterol, water, alcohol. The app says so.

Too much in the long run, from food too (USA): selenium 400 mcg, iron 45 mg, zinc 40 mg, copper 10 mg, manganese 11 mg, calcium 2,500 mg, phosphorus 4,000 mg, vitamin C 2,000 mg, vitamin D 100 mcg, choline 3,500 mg, vitamin B6 100 mg.

Not for: anyone below 19, pregnancy and breastfeeding, and losing weight with a BMI below 18.5. The form says that an illness needs a doctor's word first.

## Storage, version 9

- `Persons`: from a day on: sex, year of birth, height in mm, lifestyle, goal (none: no worked-out targets from then on), pace, the weight it was worked out with, and what was last declined.
- `Waists`: a day and millimetres, like `Weights`.

## Screens, tablet first

1. Food page without any target: "What are you aiming for?" with a button that opens the form.
2. The form: about you, your days, your goal, how fast, and below it what comes out while it is filled in. Saving asks what happens with targets typed in before.
3. Targets: on top the goal and the button to change it. Each nutrient shows the worked-out amount and its source below an empty field. A typed number wins until it is taken out.
4. What is fulfilled: each target says its share, such as "58% of 55 mcg, 23 mcg to go". Above the list: how many are reached and what is furthest behind. The page of a nutrient says where the target comes from and the average of the last two weeks.
5. A new weight, or a birthday that moves a need: a card with old and new side by side, when calories change by 50 or protein by 5 g or more, or a need of the table. "Keep the old ones" holds until it changes as much again.
6. Waist beside weight on the same card, with its curve.

## Order of work

- [ ] Units and values, tests first, foods built again
- [ ] `needs.dart` and `targets.dart`, tests first, with a grid of people that must all come out sensible
- [ ] Version 9, fixture `backup_v9.dearday`, backup
- [ ] Form, targets, fulfilled, question, waist: flows and every tested screen size with normal and double text
- [ ] Emulator check `food`: details typed in, targets there after a forced stop
- [ ] Preview, pictures, test app, checklist, records

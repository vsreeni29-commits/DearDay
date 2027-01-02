import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/state.dart';
import '../../theme/sky.dart';
import '../rules/needs.dart';
import '../rules/nutrients.dart';
import '../rules/targets.dart';
import '../rules/weight.dart';
import '../state.dart';
import 'fields.dart';

/// Asks who the targets are for and what the goal is, and works them out.
Future<void> openAim(BuildContext context) => openPanel<void>(context, const _AimForm());

class _AimForm extends ConsumerStatefulWidget {
  const _AimForm();
  @override
  ConsumerState<_AimForm> createState() => _AimFormState();
}

class _AimFormState extends ConsumerState<_AimForm> {
  late final today = ref.read(todayProvider);
  late final Person? before = ref.read(personsProvider).value?.on(today);
  late final Weighed? weighed = latestOn(ref.read(weightsProvider).value ?? const [], today);

  late Sex? sex = before?.sex;
  late Lifestyle? life = before?.life;
  late Aim? aim = before?.aim;
  late Pace pace = before?.pace ?? Pace.steady;

  /// The height in millimetres, in whichever way it was typed in.
  late int? height = before?.height;
  bool feet = false;

  late final int? _known = weighed?.grams ?? before?.grams;
  late final _born = TextEditingController(text: before == null ? '' : '${before!.born}');
  late final _weight = TextEditingController(text: _known == null ? '' : (_known / 1000).toStringAsFixed(1));
  late final _cm = TextEditingController(text: height == null ? '' : plain((height! / 10).roundToDouble()));
  final _feet = TextEditingController(), _inches = TextEditingController();
  String? _problem;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_born, _weight, _cm, _feet, _inches]) {
      c.dispose();
    }
    super.dispose();
  }

  void _change([VoidCallback? work]) => setState(() {
    _problem = null;
    work?.call();
  });

  /// The same height in the other fields. It stays as exact as it was until something else is typed.
  void _measureIn(bool inFeet) => _change(() {
    feet = inFeet;
    final inches = height == null ? null : (height! / 25.4).round();
    _feet.text = inches == null ? '' : '${inches ~/ 12}';
    _inches.text = inches == null ? '' : '${inches % 12}';
    _cm.text = height == null ? '' : plain((height! / 10).roundToDouble());
  });

  String? get _missing => sex == null
      ? 'Man or woman? The tables have different numbers for the two.'
      : parseBorn(_born.text, today) == null
      ? 'Write the year you were born, such as 1990.'
      : height == null
      ? 'Write your height, such as 170 cm, or 5 feet 7 inches.'
      : parseWeight(_weight.text) == null
      ? 'Write your weight in kilograms, such as 72.4.'
      : life == null
      ? 'Choose how your days are.'
      : aim == null
      ? 'Choose your goal.'
      : null;

  Person? _with(Pace pace) => _missing != null
      ? null
      : Person(
          from: today,
          sex: sex!,
          born: parseBorn(_born.text, today)!,
          height: height!,
          grams: parseWeight(_weight.text)!,
          life: life!,
          aim: aim,
          pace: pace,
        );

  Future<void> _save() async {
    if (_saving) return;
    if (_missing case final words?) return setState(() => _problem = words);
    final person = _with(pace)!;
    final (:plan, :problem) = planFor(person);
    if (plan == null) return setState(() => _problem = problem);
    _saving = true;
    final own = ref.read(targetsProvider).value?.on(today) ?? const <Nutrient, Target>{}, store = ref.read(foodStore);
    final typed = [
      for (final t in own.values)
        if (plan.targets.containsKey(t.nutrient)) t,
    ];
    var without = const <Nutrient>{};
    if (typed.isNotEmpty) {
      final replace = await askChoice(
        context,
        title: 'And the numbers you typed in?',
        body: '${typed.map((t) => '${t.nutrient.label}: ${t.nutrient.show(t.amount!)}').join(', ')}.',
        answers: {false: 'Keep my own numbers', true: 'Use the worked-out ones'},
      );
      if (!mounted) return;
      if (replace == null) {
        _saving = false;
        return;
      }
      if (replace) without = {for (final t in typed) t.nutrient};
    }
    final done = await stored(() async {
      if (person.grams != _known) await store.weigh(today, person.grams);
      await store.savePerson(person, without: without);
    });
    _saving = done;
    if (!mounted) return;
    done ? Navigator.pop(context) : setState(() => _problem = notStored);
  }

  String _paceWords(Pace p) {
    final person = _with(p), plan = person == null ? null : planFor(person).plan;
    return plan == null
        ? weekWords(aim!.paces[p.index])
        : '${weekWords(plan.weekly)}, ${Nutrient.energy.show(plan.energy.toDouble())} a day';
  }

  Widget _number(String name, String label, TextEditingController text, String hint) =>
      WordField(name: name, label: label, text: text, hint: hint, digits: true, onChanged: (_) => _change());

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget below(String words) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
      child: Text(words, style: text.bodyLarge),
    );
    return Panel(
      title: 'Your goal',
      problem: _problem,
      action: 'Save',
      onAction: _save,
      children: [
        Text(
          'From this the app works out your calories, protein and everything else down to selenium. It stays on this device.',
          style: text.bodyLarge,
        ),
        const FieldLabel('About you'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in Sex.values)
              PillChoice(key: ValueKey('sex-${v.name}'), label: v.label, selected: v == sex, onTap: () => _change(() => sex = v)),
          ],
        ),
        const SizedBox(height: 14),
        Pair(_number('aim-born', 'Year of birth', _born, '1990'), _number('aim-weight', 'Weight in kg', _weight, '72.4')),
        if (weighed case final w? when w.day != today && parseWeight(_weight.text) == w.grams)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text('The weight is the one of ${w.day.shortLabel}.', style: text.bodySmall),
          ),
        const FieldLabel('Your height'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (key, label, inFeet) in const [('height-cm', 'Centimetres', false), ('height-feet', 'Feet and inches', true)])
              PillChoice(
                key: ValueKey(key),
                label: label,
                selected: feet == inFeet,
                onTap: () => feet == inFeet ? null : _measureIn(inFeet),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (feet)
          Pair(
            WordField(
              name: 'aim-feet',
              label: 'Feet',
              text: _feet,
              hint: '5',
              digits: true,
              onChanged: (_) => _change(() => height = parseHeight("${_feet.text}'${_inches.text}")),
            ),
            WordField(
              name: 'aim-inches',
              label: 'Inches',
              text: _inches,
              hint: '7',
              digits: true,
              onChanged: (_) => _change(() => height = parseHeight("${_feet.text}'${_inches.text}")),
            ),
          )
        else
          WordField(
            name: 'aim-height',
            label: 'Height in cm',
            text: _cm,
            hint: '170',
            digits: true,
            onChanged: (t) => _change(() => height = parseHeight(t)),
          ),
        const FieldLabel('Your days'),
        for (final v in Lifestyle.values)
          _Choice(
            key: ValueKey('life-${v.name}'),
            label: v.label,
            below: v.below,
            selected: v == life,
            onTap: () => _change(() => life = v),
          ),
        const FieldLabel('What you want to reach'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in Aim.values)
              PillChoice(key: ValueKey('goal-${v.name}'), label: v.label, selected: v == aim, onTap: () => _change(() => aim = v)),
          ],
        ),
        if (aim case final a?) ...[
          below(a.below),
          if (a != Aim.keep) ...[
            const FieldLabel('How fast'),
            for (final v in Pace.values)
              _Choice(
                key: ValueKey('pace-${v.name}'),
                label: v.label,
                below: _paceWords(v),
                selected: v == pace,
                onTap: () => _change(() => pace = v),
              ),
          ],
        ],
        const FieldLabel('What comes out'),
        _Result(_with(pace)),
      ],
    );
  }
}

/// One of several, with a few words about it.
class _Choice extends StatelessWidget {
  const _Choice({super.key, required this.label, required this.below, required this.selected, required this.onTap});
  final String label, below;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), ink = selected ? s.goldInk : s.ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          selected: selected,
          child: Material(
            color: selected ? s.gold : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: selected ? s.gold : s.soft, width: 2),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(label, style: anek(18, weight: 700, color: ink, height: 1.2)),
                      Text(together(below), style: anek(16, weight: 500, color: ink, height: 1.25)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The numbers as they come out while the form is filled in.
class _Result extends StatelessWidget {
  const _Result(this.person);
  final Person? person;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), text = Theme.of(context).textTheme, p = person;
    final (:plan, :problem) = p == null ? (plan: null, problem: null) : planFor(p);
    Widget row(String words, String number, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: WordsAndNumber(
        words: Text(
          words,
          style: anek(18, weight: strong ? 750 : 500, color: s.ink, height: 1.25),
        ),
        number: Text(together(number), style: anek(strong ? 24 : 18, weight: 750, color: s.ink, height: 1.25)),
      ),
    );
    Widget note(String words) => Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 4),
      child: Text(together(words), style: anek(17, color: s.ink, height: 1.3)),
    );
    String kcal(int amount) => Nutrient.energy.show(amount.toDouble());
    return Semantics(
      liveRegion: true,
      container: true,
      explicitChildNodes: true,
      child: Container(
        key: const ValueKey('aim-result'),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        decoration: BoxDecoration(color: Theme.of(context).inputDecorationTheme.fillColor, borderRadius: BorderRadius.circular(22)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (p == null)
              Text('Fill in the rest, and your targets stand here.', style: text.bodyLarge)
            else ...[
              Text(together(bmiWords(p.height, p.grams)), style: anek(18, weight: 600, color: s.ink, height: 1.3)),
              if (plan == null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(problem!, style: anek(18, weight: 650, color: Theme.of(context).colorScheme.error, height: 1.3)),
                )
              else ...[
                const SizedBox(height: 10),
                row('Your body uses at rest', kcal(plan.rest)),
                row('It uses with your days', kcal(plan.uses)),
                row('Your target a day', kcal(plan.energy), strong: true),
                note(
                  '${weekWords(plan.weekly)}.${plan.slower ? ' That is slower than you chose, because eating less would not be safe.' : ''}',
                ),
                for (final n in const [Nutrient.protein, Nutrient.carbs, Nutrient.fat, Nutrient.fibre])
                  if (plan.targets[n] case final t?) row('${n.label}, ${t.kind.label.toLowerCase()}', n.show(t.amount!)),
                note('With them come ${plan.targets.length - 5} more targets, for vitamins, minerals, choline and the kinds of fat.'),
                if (p.aim!.builds && bmi(p.height, p.grams) >= 27.5)
                  note('With a BMI above 27.5, "${Aim.muscleAndFat.label}" may fit you better.'),
              ],
            ],
            const SizedBox(height: 8),
            Text(
              'These are estimates for healthy adults. Ask a doctor first if you are pregnant or breastfeeding, have an illness such as '
              'diabetes or a kidney disease, or have had an eating disorder.',
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

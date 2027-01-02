import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../core/db/database.dart' show newId;
import '../rules/amount.dart';
import '../rules/barcode.dart';
import '../rules/food.dart';
import '../rules/label.dart';
import '../rules/nutrients.dart';
import '../state.dart';
import 'fields.dart';

/// Takes down what stands on a packet, or what the owner knows about a food. Returns the saved food.
/// With [from] its numbers are there already. A built-in product stays as it is, and the corrected copy counts from then on.
Future<Food?> openLabel(BuildContext context, {Food? from, String? barcode, String name = ''}) =>
    openPanel<Food>(context, _LabelForm(from: from, barcode: barcode, name: name));

/// What stands on most packets in India.
const _usual = [
  Nutrient.energy,
  Nutrient.protein,
  Nutrient.carbs,
  Nutrient.sugar,
  Nutrient.fat,
  Nutrient.saturated,
  Nutrient.trans,
  Nutrient.fibre,
  Nutrient.sodium,
];

class _LabelForm extends ConsumerStatefulWidget {
  const _LabelForm({this.from, this.barcode, required this.name});
  final Food? from;
  final String? barcode;
  final String name;
  @override
  ConsumerState<_LabelForm> createState() => _LabelFormState();
}

class _LabelFormState extends ConsumerState<_LabelForm> {
  late final _name = TextEditingController(text: widget.from?.name ?? widget.name);
  late final _brand = TextEditingController(text: widget.from?.brand);
  late final _code = TextEditingController(text: widget.from?.barcode ?? widget.barcode);
  late final written = <Nutrient, double>{for (final n in widget.from?.per100.known ?? const <Nutrient>[]) n: widget.from!.per100[n]!};
  late double? serving = _weight('serving');
  late double? packet = _weight('packet');
  late bool ml = widget.from?.ml ?? false;
  bool perServing = false, kilojoules = false, salt = false, _more = false, _saving = false;
  final _wrong = <String>{};
  String? _problem;

  double? _weight(String name) => widget.from?.measures.where((m) => m.name == name).firstOrNull?.weight;

  @override
  void dispose() {
    for (final c in [_name, _brand, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  void _note(String field, bool wrong) => wrong ? _wrong.add(field) : _wrong.remove(field);

  Future<void> _save() async {
    void stop(String problem) => setState(() => _problem = problem);
    final name = _name.text.trim(), code = _code.text.trim();
    final read = code.isEmpty ? null : Barcode.read(code);
    if (name.isEmpty) return stop('Write a name.');
    if (_wrong.isNotEmpty) return stop('One of the numbers cannot be read.');
    if (code.isNotEmpty && read == null) return stop('The digits of the barcode do not fit together. Compare them with the packet.');
    if (written.isEmpty) return stop('Write at least one number from the label.');
    if (perServing && (serving ?? 0) <= 0) return stop('Write how much one serving is.');
    final values = fromLabel(written, of: perServing ? serving! : 100, kilojoules: kilojoules, salt: salt);
    if (labelProblem(values) case final words?) return stop(words);
    if (labelDoubt(values) case final words?) {
      final yes = await askChoice(context, title: 'Is that right?', body: words, answers: {true: 'Yes, it says so'});
      if (yes != true || !mounted) return;
    }
    if (_saving) return;
    _saving = true;
    final from = widget.from;
    final food = Food(
      key: from != null && from.source == FoodSource.own ? from.key : 'o${newId()}',
      name: name,
      brand: _brand.text.trim(),
      per100: values,
      ml: ml,
      barcode: read,
      measures: [
        if ((serving ?? 0) > 0) Measure('serving', serving!),
        if ((packet ?? 0) > 0) Measure('packet', packet!),
        for (final m in from?.measures ?? const <Measure>[])
          if (m.name != 'serving' && m.name != 'packet') m,
      ],
    );
    final done = await stored(() => ref.read(foodStore).saveFood(food));
    _saving = done;
    if (!mounted) return;
    done ? Navigator.pop(context, food) : stop(notStored);
  }

  @override
  Widget build(BuildContext context) {
    final unit = ml ? 'ml' : 'g', text = Theme.of(context).textTheme;
    Widget field(Nutrient n) => NumberField(
      name: 'label-${n.name}',
      label: n == Nutrient.sodium && salt ? 'Salt' : n.label,
      unit: switch (n) {
        Nutrient.energy when kilojoules => 'kJ',
        Nutrient.sodium when salt => 'g',
        _ => n.unit,
      },
      value: written[n],
      onChanged: (v, wrong) {
        _note(n.name, wrong);
        v == null ? written.remove(n) : written[n] = v;
      },
    );
    List<Widget> pairs(List<Widget> all) => [
      for (var i = 0; i < all.length; i += 2) ...[
        i + 1 < all.length ? Pair(all[i], all[i + 1]) : Pair(all[i], const SizedBox()),
        const SizedBox(height: 10),
      ],
    ];
    const gap = SizedBox(height: 10);
    return Panel(
      title: widget.from == null ? 'A food of your own' : 'What the packet says',
      problem: _problem,
      action: 'Save',
      onAction: _save,
      children: [
        Text('Type it once. From then on you find it by its name or its barcode.', style: text.bodyLarge),
        const SizedBox(height: 16),
        WordField(name: 'label-name', label: 'Name', text: _name),
        gap,
        Pair(
          WordField(name: 'label-brand', label: 'Brand', text: _brand),
          WordField(name: 'label-code', label: 'Barcode', text: _code, digits: true),
        ),
        const FieldLabel('The numbers are for'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            PillChoice(
              key: const ValueKey('label-hundred'),
              label: '100 $unit',
              selected: !perServing,
              onTap: () => setState(() => perServing = false),
            ),
            PillChoice(
              key: const ValueKey('label-serving'),
              label: 'One serving',
              selected: perServing,
              onTap: () => setState(() => perServing = true),
            ),
            PillChoice(key: const ValueKey('label-ml'), label: 'It is a drink, in ml', selected: ml, onTap: () => setState(() => ml = !ml)),
          ],
        ),
        const SizedBox(height: 14),
        Pair(
          NumberField(
            name: 'label-serving-weight',
            label: 'One serving',
            unit: unit,
            value: serving,
            onChanged: (v, wrong) {
              _note('serving', wrong);
              serving = v;
            },
          ),
          NumberField(
            name: 'label-packet',
            label: 'The whole packet',
            unit: unit,
            value: packet,
            onChanged: (v, wrong) {
              _note('packet', wrong);
              packet = v;
            },
          ),
        ),
        const FieldLabel('From the label'),
        Text('Leave empty what it does not say.', style: text.bodyMedium),
        gap,
        ...pairs([for (final n in _usual) field(n)]),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            PillChoice(
              key: const ValueKey('label-kj'),
              label: 'Energy is in kJ',
              selected: kilojoules,
              onTap: () => setState(() => kilojoules = !kilojoules),
            ),
            PillChoice(
              key: const ValueKey('label-salt'),
              label: 'It says salt, not sodium',
              selected: salt,
              onTap: () => setState(() => salt = !salt),
            ),
          ],
        ),
        gap,
        More(
          name: 'label-more',
          label: _more ? 'Show less' : 'Vitamins, minerals and more',
          open: _more,
          onTap: () => setState(() => _more = !_more),
        ),
        if (_more)
          ...pairs([
            for (final g in NutrientGroup.values)
              for (final n in Nutrient.of(g))
                if (!_usual.contains(n)) field(n),
          ]),
      ],
    );
  }
}

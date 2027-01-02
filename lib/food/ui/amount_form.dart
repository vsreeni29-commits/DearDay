import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/pen.dart';
import '../../app/press.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../core/db/database.dart' show newId;
import '../../theme/sky.dart';
import '../open_picture.dart';
import '../rules/amount.dart';
import '../rules/day.dart';
import '../rules/food.dart';
import '../rules/nutrients.dart';
import '../state.dart';
import '../store.dart' show Removed;
import 'fields.dart';
import 'label_form.dart';
import 'plate.dart';

/// Asks how much of [food] it was and adds it to the plate's day. True when it was added.
Future<bool> openAmount(BuildContext context, Plate plate, Food food) async =>
    await openPanel<bool>(context, _AmountForm(plate: plate, food: food)) ?? false;

/// Changes what was eaten.
Future<void> openEntry(BuildContext context, Entry entry) => openPanel<void>(context, _AmountForm(entry: entry));

/// Stores [entry], with the picture of its [plate] when it is the first one on it.
Future<void> addTo(WidgetRef ref, Plate plate, Entry entry) async {
  final store = ref.read(foodStore), picture = plate.photo == null ? plate.picture : null;
  final photo = await store.add([entry], photo: picture == null ? null : await smallCopy(picture));
  plate
    ..photo ??= photo
    ..add(entry);
}

class _AmountForm extends ConsumerStatefulWidget {
  const _AmountForm({this.plate, this.food, this.entry});

  /// For something new, with its [food].
  final Plate? plate;
  final Food? food;

  /// For something that is there already.
  final Entry? entry;

  @override
  ConsumerState<_AmountForm> createState() => _AmountFormState();
}

class _AmountFormState extends ConsumerState<_AmountForm> {
  late Food food;
  late Measure measure;
  late final TextEditingController _count;
  late int day, minute;
  bool _all = false, _marks = false, _saving = false, _failed = false;

  /// Whether the values are the ones of the food, and not the copy an entry keeps.
  bool get _new => widget.entry == null;

  @override
  void initState() {
    super.initState();
    final e = widget.entry, p = widget.plate, pantry = ref.read(pantryProvider);
    day = e?.day ?? p!.day.number;
    minute = e?.minute ?? p!.minute;
    if (e != null) {
      food = Food(key: e.food ?? 'o', name: e.name, per100: e.per100, ml: e.ml);
      measure = e.amount.measure;
      _count = TextEditingController(text: countText(e.amount.count));
    } else {
      food = widget.food!;
      final last = (ref.read(recentFood).value ?? const []).where((e) => e.food == food.key).lastOrNull?.amount;
      final measures = _measures(pantry);
      measure = last != null && measures.contains(last.measure) ? last.measure : measures.first;
      _count = TextEditingController(text: countText(last?.measure == measure ? last!.count : _first(measure)));
    }
  }

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  static double _first(Measure m) => m.plain ? 100 : 1;

  List<Measure> _measures(Pantry? pantry) {
    final e = widget.entry;
    // An entry does not remember the measures of its food.
    final all = pantry?.measuresOf(e == null ? food : pantry.byKey(e.food) ?? food) ?? measuresFor(food.measures, ml: food.ml);
    // The measure it was counted in stays, also when its food is gone.
    return e == null || all.contains(e.amount.measure) ? all : [e.amount.measure, ...all.where((m) => m.name != e.amount.measure.name)];
  }

  Amount? get amount => switch (parseCount(_count.text)) {
    final count? => Amount(count, measure),
    null => null,
  };

  void _choose(Measure m) => setState(() {
    final grams = amount?.grams;
    // From cups to grams it stays as much as it was. The other way round nobody wants 0.63 cups.
    _count.text = countText(m.plain && grams != null ? grams.roundToDouble().clamp(1, 10000) : _first(m));
    measure = m;
  });

  void _step(int by) => setState(() {
    final step = measure.plain ? 10.0 : .5, now = parseCount(_count.text) ?? 0;
    final next = by > 0 ? (now / step).floorToDouble() * step + step : (now / step).ceilToDouble() * step - step;
    if (next > 0) _count.text = countText(next);
  });

  Future<void> _save() async {
    final amount = this.amount;
    if (amount == null) return setState(() => _marks = true);
    // Pressed twice, it would be eaten twice.
    if (_saving) return;
    _saving = true;
    final entry = Entry(
      id: widget.entry?.id ?? newId(),
      day: day,
      minute: minute,
      name: food.name,
      amount: amount,
      per100: food.per100,
      ml: food.ml,
      food: widget.entry == null ? food.key : widget.entry!.food,
      photo: widget.entry?.photo ?? widget.plate?.photo,
    );
    final done = await stored(() => _new ? addTo(ref, widget.plate!, entry) : ref.read(foodStore).change(entry));
    _saving = done;
    if (!mounted) return;
    done ? Navigator.pop(context, true) : setState(() => _failed = true);
  }

  Future<void> _remove() async {
    if (_saving) return;
    _saving = true;
    final store = ref.read(foodStore), home = lasting(context), name = food.name;
    final Removed removed;
    try {
      removed = await store.remove([widget.entry!.id]);
    } catch (_) {
      _saving = false;
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (!mounted) return;
    Navigator.pop(context);
    if (home.mounted) say(home, '$name deleted.', undo: () => store.putBack(removed));
  }

  /// Deletes the food itself. What was eaten of it keeps its own values.
  Future<void> _removeFood() async {
    if (_saving) return;
    _saving = true;
    final store = ref.read(foodStore), home = lasting(context), food = this.food;
    final done = await stored(() => store.removeFood(food.key));
    _saving = done;
    if (!mounted) return;
    if (!done) return setState(() => _failed = true);
    Navigator.pop(context);
    if (home.mounted) say(home, '${food.name} deleted.', undo: () => store.saveFood(food));
  }

  Future<void> _removeMeasure() async {
    final done = await stored(() => ref.read(foodStore).removeMeasure(food.key, measure.name));
    if (!mounted) return;
    setState(() => _failed = !done);
    if (done) _choose(food.ml ? Measure.millilitre : Measure.gram);
  }

  Future<void> _correct() async {
    final saved = await openLabel(context, from: food);
    if (saved == null || !mounted) return;
    setState(() {
      food = saved;
      final measures = _measures(ref.read(pantryProvider));
      if (!measures.contains(measure)) {
        measure = measures.first;
        _count.text = countText(_first(measure));
      }
    });
  }

  Future<void> _removePhoto() async {
    final store = ref.read(foodStore), photo = widget.entry!.photo!;
    final yes = await askChoice(
      context,
      title: 'Delete this photo?',
      body: 'It is removed from this device. What you ate stays.',
      answers: {true: 'Delete the photo'},
    );
    if (yes != true || !mounted) return;
    final done = await stored(() => store.removePhoto(photo));
    if (!mounted) return;
    ref.invalidate(photoProvider(photo));
    setState(() => _failed = !done);
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), text = Theme.of(context).textTheme;
    final measures = _measures(ref.watch(pantryProvider)), amount = this.amount, parts = ref.watch(partsProvider);
    final values = food.per100.times((amount?.grams ?? 0) / 100), energy = values[Nutrient.energy];
    final own = (ref.watch(shelfProvider).value?.measures[food.key] ?? const []).any((m) => m.name == measure.name);
    final photo = widget.entry?.photo, bytes = photo == null ? null : ref.watch(photoProvider(photo)).value;
    final source = food.key.length > 1 ? food.source : null;
    Widget round(String key, IconData icon, String label, int by) => IconButton.filledTonal(
      key: ValueKey(key),
      onPressed: () => _step(by),
      icon: Icon(icon, size: 28, color: s.goldInk),
      style: IconButton.styleFrom(backgroundColor: s.gold, minimumSize: const Size.square(56)),
      tooltip: label,
    );
    return Panel(
      title: food.name,
      problem: _failed ? notStored : null,
      action: _new ? 'Add' : 'Save',
      onAction: _save,
      children: [
        if (food.brand.isNotEmpty) Text(food.brand, style: text.bodyLarge),
        if (bytes != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.memory(bytes, height: 220, fit: BoxFit.cover, semanticLabel: 'The photo of this meal'),
          ),
          QuietButton(name: 'remove-photo', label: 'Delete the photo', icon: Icons.hide_image_rounded, onTap: _removePhoto),
        ],
        const FieldLabel('How much?'),
        Row(
          children: [
            round('less', Icons.remove_rounded, 'Less', -1),
            const SizedBox(width: 10),
            Expanded(
              child: Named(
                'How much',
                child: TextField(
                  stylusHandwritingEnabled: false, // PenWriting does this
                  key: const ValueKey('count'),
                  controller: _count,
                  keyboardType: const NumberOrPen(decimal: true),
                  inputFormatters: [LengthLimitingTextInputFormatter(10)],
                  selectAllOnFocus: true,
                  textInputAction: TextInputAction.done,
                  textAlign: TextAlign.center,
                  style: anek(34, weight: 750, color: s.ink, height: 1.15),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            const SizedBox(width: 10),
            round('more', Icons.add_rounded, 'More', 1),
          ],
        ),
        if (amount == null && (_marks || _count.text.trim().isNotEmpty)) const Wrong('Write how much it was, such as 1, 1/2 or 1.5.'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in measures)
              PillChoice(
                key: ValueKey('measure-${m.name}'),
                label: m.plain ? (m.name == 'g' ? 'grams' : 'millilitres') : '${m.name}, ${countLabel(m.weight)} ${food.ml ? 'ml' : 'g'}',
                selected: m == measure,
                onTap: () => _choose(m),
              ),
          ],
        ),
        if (food.key.length > 1)
          Wrap(
            children: [
              QuietButton(
                name: 'new-measure',
                label: 'Another measure',
                icon: Icons.add_rounded,
                onTap: () => openSheet(context, _MeasureSheet(food: food, onSaved: (m) => mounted ? _choose(m) : null)),
              ),
              if (own)
                QuietButton(name: 'remove-measure', label: 'Delete "${measure.name}"', icon: Icons.delete_rounded, onTap: _removeMeasure),
            ],
          ),
        const SizedBox(height: 14),
        Container(
          key: const ValueKey('bite-values'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            border: Border.all(color: s.soft, width: 1.5),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                energy == null ? 'Calories are not known' : Nutrient.energy.show(energy),
                style: anek(energy == null ? 20 : 30, weight: 750, color: s.ink, height: 1.15),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 18,
                runSpacing: 2,
                children: [
                  for (final n in Nutrient.of(NutrientGroup.main).skip(1))
                    Text.rich(
                      TextSpan(
                        text: values[n] == null ? '–' : n.show(values[n]!),
                        style: anek(18, weight: 700, color: s.ink),
                        children: [
                          TextSpan(
                            text: ' ${n.label.toLowerCase()}',
                            style: anek(17, color: s.soft),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              More(
                name: 'all-values',
                label: _all ? 'Show less' : 'Vitamins, minerals and the rest',
                open: _all,
                onTap: () => setState(() => _all = !_all),
              ),
              if (_all) ValuesTable(values: values, groups: NutrientGroup.values.skip(1).toList()),
            ],
          ),
        ),
        if (source != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Text(switch (source) {
              FoodSource.own => 'You typed in these numbers.',
              FoodSource.recipe => 'From the Indian recipe file you imported.',
              FoodSource.product => 'From Open Food Facts, where anyone can type in a label. Compare it with your packet.',
              FoodSource.usda => 'From the food tables of the USDA.',
              FoodSource.ifct => 'From the Indian food composition tables.',
            }, style: text.bodySmall),
          ),
        if (source == FoodSource.recipe && (food.per100[Nutrient.fat] ?? 0) > 25)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text('The recipe counts all the oil it is fried in. What you eat is probably less.', style: text.bodySmall),
          ),
        if (_new && (source == FoodSource.product || source == FoodSource.own))
          QuietButton(
            name: 'correct-food',
            label: source == FoodSource.own ? 'Change this food' : 'My packet says something else',
            icon: Icons.edit_rounded,
            onTap: _correct,
          ),
        if (_new && source == FoodSource.own)
          QuietButton(name: 'delete-food', label: 'Delete this food', icon: Icons.delete_rounded, onTap: _removeFood, danger: true),
        const SizedBox(height: 14),
        Pair(
          FieldButton(
            key: const ValueKey('eaten-at'),
            label: 'Eaten at',
            value: clock(minute),
            icon: Icons.schedule_rounded,
            onTap: () async {
              final t = await pickTime(context, minute, help: 'Eaten at');
              if (t != null && mounted) setState(() => minute = parts.startOn(t));
            },
          ),
          FieldButton(
            key: const ValueKey('eaten-on'),
            label: 'Day',
            value: Day(day) == ref.watch(todayProvider) ? 'Today' : Day(day).shortLabel,
            icon: Icons.calendar_today_rounded,
            onTap: () async {
              final d = await pickDay(context, Day(day), last: ref.read(todayProvider));
              if (d != null && mounted) setState(() => day = d.number);
            },
          ),
        ),
        if (!_new) ...[
          const SizedBox(height: 10),
          QuietButton(name: 'remove-entry', label: 'Delete from this day', icon: Icons.delete_rounded, onTap: _remove, danger: true),
        ],
      ],
    );
  }
}

/// A measure of this kitchen, such as the steel cup, for one food.
class _MeasureSheet extends ConsumerStatefulWidget {
  const _MeasureSheet({required this.food, required this.onSaved});
  final Food food;
  final ValueChanged<Measure> onSaved;
  @override
  ConsumerState<_MeasureSheet> createState() => _MeasureSheetState();
}

class _MeasureSheetState extends ConsumerState<_MeasureSheet> {
  final _name = TextEditingController();
  double? _weight;
  String? _problem;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim(), weight = _weight ?? 0;
    if (name.isEmpty || const {'g', 'ml'}.contains(name.toLowerCase())) return setState(() => _problem = 'Write a name, such as my bowl.');
    if (weight <= 0 || weight > 5000) return setState(() => _problem = 'Write how much fits into it.');
    if (_saving) return;
    _saving = true;
    final measure = Measure(name, weight);
    final done = await stored(() => ref.read(foodStore).saveMeasure(widget.food.key, measure));
    _saving = done;
    if (!mounted) return;
    if (!done) return setState(() => _problem = notStored);
    Navigator.pop(context);
    widget.onSaved(measure);
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.food.ml ? 'ml' : 'g';
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Another measure', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text('It is kept for ${widget.food.name}. A kitchen scale helps.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          WordField(name: 'measure-name', label: 'Name', hint: 'My bowl, a ladle, half a plate', text: _name),
          const SizedBox(height: 12),
          NumberField(name: 'measure-weight', label: 'One of it is', value: null, unit: unit, last: true, onChanged: (v, _) => _weight = v),
          if (_problem case final words?) Wrong(words),
          const SizedBox(height: 18),
          FilledButton(key: const ValueKey('save-measure'), onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}

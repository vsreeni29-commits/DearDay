import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../core/db/database.dart' show newId;
import '../../theme/sky.dart';
import '../rules/barcode.dart';
import '../rules/day.dart';
import '../rules/food.dart';
import '../rules/habits.dart';
import '../rules/nutrients.dart';
import '../state.dart';
import 'amount_form.dart';
import 'fields.dart';
import 'label_form.dart';
import 'photo_page.dart';
import 'plate.dart';
import 'recipes_panel.dart';

const _hint = 'Name, brand or barcode';

/// Finds foods and adds them to [plate]. It stays open for the next one, or with [once] closes after the first.
Future<void> openFinder(BuildContext context, Plate plate, {String text = '', bool once = false}) =>
    openPanel<void>(context, _Finder(plate: plate, text: text, once: once));

class _Finder extends ConsumerStatefulWidget {
  const _Finder({required this.plate, required this.text, required this.once});
  final Plate plate;
  final String text;
  final bool once;
  @override
  ConsumerState<_Finder> createState() => _FinderState();
}

class _FinderState extends ConsumerState<_Finder> {
  late final _text = TextEditingController(text: widget.text);
  bool _failed = false, _saving = false;

  /// What was found for the words just now.
  (String, Pantry?, List<Food>) _found = ('', null, const []);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  List<Food> _find(Pantry pantry, List<Used> used) {
    final words = _text.text.trim();
    if (_found.$1 != words || _found.$2 != pantry) {
      _found = (words, pantry, pantry.find(words, often: {for (final u in used) ?u.key: u.times}));
    }
    return _found.$3;
  }

  Future<void> _take(Food food) async {
    endTyping();
    final added = await openAmount(context, widget.plate, food);
    if (added && mounted) _done();
  }

  void _done() => widget.once ? Navigator.pop(context) : setState(_text.clear);

  Future<void> _again(Used u) async {
    if (_saving) return;
    _saving = true;
    final e = u.last, plate = widget.plate;
    final again = Entry(
      id: newId(),
      day: plate.day.number,
      minute: plate.minute,
      name: e.name,
      amount: e.amount,
      per100: e.per100,
      ml: e.ml,
      food: e.food,
      photo: plate.photo,
    );
    final done = await stored(() => addTo(ref, plate, again));
    _saving = false;
    if (!mounted) return;
    setState(() => _failed = !done);
    if (done) _done();
  }

  Future<void> _label(String? code) async {
    final words = _text.text.trim();
    final food = await openLabel(context, barcode: code, name: code == null && Barcode.read(words) == null ? words : '');
    if (food != null && mounted) await _take(food);
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), plate = widget.plate, words = _text.text.trim();
    final pantry = ref.watch(pantryProvider), used = ref.watch(usualFood(plate.part));
    final digits = RegExp(r'^[\d\s-]{8,}$').hasMatch(words), code = digits ? Barcode.read(words) : null;
    final product = code == null ? null : pantry?.byBarcode(code);
    final found = pantry == null || words.isEmpty || digits ? const <Food>[] : _find(pantry, used);
    Widget note(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
      child: Text(text, style: anek(18, color: s.ink, height: 1.3)),
    );
    Widget row(Food f) => FoodRow(
      key: ValueKey('food-${f.key}'),
      name: f.name,
      below: [if (f.brand.isNotEmpty) f.brand, f.source.label].join('. '),
      end: f.per100[Nutrient.energy] == null ? '–' : Nutrient.energy.show(f.per100[Nutrient.energy]!),
      endBelow: 'in 100 ${f.ml ? 'ml' : 'g'}',
      onTap: () => _take(f),
    );
    // Above an open keyboard a small screen has room for the button or for what was found. The cross at the top closes the page too.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final tight = keyboard > 0 && MediaQuery.sizeOf(context).height - keyboard < 420 * MediaQuery.textScalerOf(context).scale(1);
    return ListenableBuilder(
      listenable: plate,
      builder: (context, _) => Panel(
        title: 'Add food',
        problem: _failed ? notStored : null,
        action: widget.once || tight ? null : 'Done',
        onAction: () => Navigator.pop(context),
        // The same name from the start on: a field whose name comes and goes loses letters while a screen reader is on.
        fixed: Named(
          _hint,
          child: TextField(
            stylusHandwritingEnabled: false, // PenWriting does this
            key: const ValueKey('find-food'),
            controller: _text,
            textInputAction: TextInputAction.search,
            style: anek(21, weight: 600, color: s.ink),
            decoration: InputDecoration(
              hint: ExcludeSemantics(child: Text(_hint, style: Theme.of(context).inputDecorationTheme.hintStyle)),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: words.isEmpty
                  ? null
                  : IconButton(onPressed: () => setState(_text.clear), icon: const Icon(Icons.backspace_rounded), tooltip: 'Clear'),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        children: [
          if (plate.added.isNotEmpty && !widget.once) AddedFoods(plate: plate),
          if (words.isEmpty) ...[
            if (used.isNotEmpty) ...[
              FieldLabel('Often in the ${plate.part.label.toLowerCase()}'),
              for (final u in used.take(10))
                FoodRow(
                  name: u.name,
                  below: u.last.howMuch,
                  end: u.values[Nutrient.energy] == null ? '–' : Nutrient.energy.show(u.values[Nutrient.energy]!),
                  onTap: () {
                    final food = pantry?.byKey(u.key);
                    food == null ? _again(u) : _take(food);
                  },
                  button: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: IconButton(
                      key: ValueKey('again-${u.key ?? u.name}'),
                      onPressed: () => _again(u),
                      icon: Icon(Icons.add_rounded, color: s.goldInk),
                      style: IconButton.styleFrom(backgroundColor: s.gold, minimumSize: const Size.square(48)),
                      tooltip: 'Add ${u.name} again',
                    ),
                  ),
                ),
            ] else
              note('Type what you ate, in English or in Hindi, such as "banana" or "bhindi".'),
            const SizedBox(height: 10),
            if (plate.picture == null)
              QuietButton(
                name: 'find-camera',
                label: 'With the camera',
                icon: Icons.photo_camera_rounded,
                onTap: () async {
                  await photograph(context, ref, plate);
                  if (mounted) setState(() {});
                },
              ),
            QuietButton(name: 'find-label', label: 'Type in a label', icon: Icons.receipt_long_rounded, onTap: () => _label(null)),
            QuietButton(
              name: 'find-recipes',
              label: (pantry?.shelf.recipes ?? 0) > 0
                  ? 'Indian recipes, ${pantry!.shelf.recipes} there'
                  : 'Bring in a thousand Indian recipes',
              icon: Icons.menu_book_rounded,
              onTap: () => openRecipes(context),
            ),
          ] else if (pantry == null)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (digits) ...[
            if (product != null)
              row(product)
            else if (code == null)
              note('These digits do not fit together. Compare them with the packet.')
            else ...[
              note('This barcode is not known yet. Type in its label once, and the app knows it from then on.'),
              FilledButton(key: const ValueKey('find-label'), onPressed: () => _label(code), child: const Text('Type in the label')),
            ],
          ] else ...[
            if (found.isEmpty)
              note('Nothing is called "$words". Try another word, or type it in yourself.')
            else
              for (final f in found) row(f),
            QuietButton(
              name: 'find-label',
              label: found.isEmpty ? 'Type it in yourself' : 'Not there? Type it in yourself',
              icon: Icons.receipt_long_rounded,
              onTap: () => _label(null),
            ),
          ],
        ],
      ),
    );
  }
}

/// What was added from here, with a way to take each back.
class AddedFoods extends ConsumerWidget {
  const AddedFoods({super.key, required this.plate});
  final Plate plate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const ValueKey('added'),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        decoration: BoxDecoration(color: s.gold, borderRadius: BorderRadius.circular(22)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final e in plate.added)
              Row(
                children: [
                  Icon(Icons.check_rounded, color: s.goldInk),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('${e.name}, ${e.amount.label}', style: anek(18, weight: 650, color: s.goldInk, height: 1.2)),
                  ),
                  IconButton(
                    onPressed: () async {
                      if (await stored(() => ref.read(foodStore).remove([e.id]))) plate.takeBack(e);
                    },
                    icon: Icon(Icons.close_rounded, color: s.goldInk),
                    tooltip: 'Remove ${e.name}',
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

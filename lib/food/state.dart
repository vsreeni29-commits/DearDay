import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/state.dart';
import '../core/day_time.dart';
import '../core/settings.dart';
import 'rules/amount.dart';
import 'rules/catalogue.dart';
import 'rules/day.dart';
import 'rules/food.dart';
import 'rules/habits.dart';
import 'rules/needs.dart';
import 'rules/nutrients.dart';
import 'rules/search.dart';
import 'rules/targets.dart';
import 'rules/weight.dart';
import 'store.dart';

final foodStore = Provider((ref) => FoodStore(ref.watch(platformProvider).db));

/// What was eaten from one day to another, both included.
final foodDays = StreamProvider.autoDispose.family<List<Entry>, (Day, Day)>(
  (ref, range) => ref.watch(foodStore).watchDays(range.$1, range.$2),
);

/// The same with nothing but the calories, for many months at once.
final calorieDays = StreamProvider.autoDispose.family<List<Entry>, (Day, Day)>(
  (ref, range) => ref.watch(foodStore).watchCalories(range.$1, range.$2),
);
final shownFood = Provider.autoDispose<DayOfFood?>((ref) {
  final day = ref.watch(shownDay), entries = ref.watch(foodDays((day, day))).value;
  return entries == null ? null : DayOfFood(entries);
});
final targetsProvider = StreamProvider((ref) => ref.watch(foodStore).watchTargets());

/// What the targets are worked out from, and the owner's own numbers above them.
final personsProvider = StreamProvider<Persons>((ref) => ref.watch(foodStore).watchPersons());
final shownTargets = Provider.autoDispose<Map<Nutrient, Target>>((ref) {
  final own = ref.watch(targetsProvider).value, persons = ref.watch(personsProvider).value;
  return own == null || persons == null ? const {} : targetsOn(ref.watch(shownDay), own, persons);
});

/// Whether the owner was not asked for a goal yet.
final aimUnasked = Provider.autoDispose<bool>((ref) {
  final persons = ref.watch(personsProvider).value, settings = ref.watch(settingsProvider).value;
  return persons != null && persons.all.isEmpty && settings != null && settings[SettingsStore.aimLater] == null;
});

/// New targets that wait for the owner's yes, because of a new weight or a new year.
final proposalProvider = Provider.autoDispose<Proposal?>((ref) {
  final own = ref.watch(targetsProvider).value, persons = ref.watch(personsProvider).value, weights = ref.watch(weightsProvider).value;
  final today = ref.watch(todayProvider);
  return own == null || persons == null || weights == null ? null : proposal(persons, weights, today, own: own.on(today));
});
final waistsProvider = StreamProvider<List<Waisted>>((ref) => ref.watch(foodStore).watchWaists());
final weightsProvider = StreamProvider<List<Weighed>>((ref) => ref.watch(foodStore).watchWeights());
final shelfProvider = StreamProvider<Shelf>((ref) => ref.watch(foodStore).watchShelf());
final anyFood = StreamProvider<bool>((ref) => ref.watch(foodStore).watchAny());

/// The foods that came with the app and what finds them.
typedef BuiltIn = ({Catalogue foods, Catalogue products, FoodSearch foodSearch, FoodSearch productSearch});

BuiltIn openBuiltIn((Uint8List, Uint8List) files) {
  final foods = Catalogue.read(files.$1), products = Catalogue.read(files.$2);
  return (foods: foods, products: products, foodSearch: FoodSearch(foods.all), productSearch: FoodSearch(products.all));
}

/// Read once, when food is looked for the first time.
final builtInProvider = FutureProvider<BuiltIn>((ref) async {
  // The viewer of the browser preview hands out text, but no archives. tool/build_preview.sh writes them as text.
  Future<Uint8List> file(String name) async => kIsWeb
      ? base64.decode(await rootBundle.loadString('assets/food/$name.txt', cache: false))
      : Uint8List.sublistView(await rootBundle.load('assets/food/$name.gz'));
  return compute(openBuiltIn, (await file('foods'), await file('products')), debugLabel: 'foods');
});

final _ownSearch = Provider((ref) => FoodSearch(ref.watch(shelfProvider).value?.foods ?? const []));

/// Every food there is. Null until the built-in ones are read.
final pantryProvider = Provider<Pantry?>((ref) {
  final built = ref.watch(builtInProvider).value, shelf = ref.watch(shelfProvider).value;
  return built == null || shelf == null ? null : Pantry(built, shelf, ref.watch(_ownSearch));
});

class Pantry {
  const Pantry(this._built, this.shelf, this._own);
  final BuiltIn _built;
  final Shelf shelf;
  final FoodSearch _own;

  List<Food> find(String text, {Map<String, int> often = const {}, int most = 60}) =>
      FoodSearch.among([_own, _built.foodSearch, _built.productSearch], text, often: often, most: most);

  Food? byKey(String? key) => key == null ? null : shelf.byKey(key) ?? _built.foods.byKey(key) ?? _built.products.byKey(key);

  /// What the owner typed in counts more than what was built in.
  Food? byBarcode(String code) => shelf.byBarcode(code) ?? _built.products.byBarcode(code);

  /// What [food] can be counted in, with the measures the owner added first.
  List<Measure> measuresOf(Food food) {
    final own = shelf.measures[food.key] ?? const [];
    return measuresFor([
      ...own,
      for (final m in food.measures)
        if (!own.any((o) => o.name == m.name)) m,
    ], ml: food.ml);
  }
}

/// How far back the app looks for what is eaten often.
const _habitDays = 60;

/// What was eaten in the last weeks, for the foods that are offered first.
final recentFood = StreamProvider.autoDispose<List<Entry>>((ref) {
  final today = ref.watch(todayProvider);
  return ref.watch(foodStore).watchDays(today.add(-_habitDays), today.add(1));
});
final usualFood = Provider.autoDispose.family<List<Used>, DayPart>(
  (ref, part) => usual(ref.watch(recentFood).value ?? const [], part, ref.watch(partsProvider)),
);

final photoProvider = FutureProvider.autoDispose.family<Uint8List?, String>((ref, id) => ref.watch(foodStore).photo(id));

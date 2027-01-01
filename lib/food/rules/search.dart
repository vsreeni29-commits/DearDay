import 'dart:math';

import 'food.dart';
import 'nutrients.dart';

/// Words that mean the same food. Typing one of them finds the others too.
const _same = [
  ['eggplant', 'brinjal', 'aubergine', 'baingan', 'vankaya', 'kathirikai'],
  ['yogurt', 'yoghurt', 'curd', 'dahi', 'thayir', 'perugu'],
  ['roti', 'chapati', 'chapathi', 'chappatti', 'chapatti', 'chappathi', 'phulka', 'rotli'],
  ['paratha', 'parantha', 'parotta', 'porotta'],
  ['okra', 'ladyfinger', 'bhindi', 'vendakkai', 'bendakaya'],
  ['chickpea', 'chana', 'channa', 'chole', 'garbanzo', 'chholay'],
  ['lentil', 'dal', 'dhal', 'daal', 'dahl', 'parippu', 'pappu'],
  ['masoor', 'masur'],
  ['toor', 'tur', 'arhar', 'tuvar', 'thuvaram'],
  ['urad', 'urid', 'ulundu'],
  ['potato', 'aloo', 'alu', 'urulaikizhangu'],
  ['cauliflower', 'gobi', 'gobhi'],
  ['cabbage', 'pattagobhi'],
  ['spinach', 'palak'],
  ['fenugreek', 'methi'],
  ['peanut', 'groundnut', 'moongphali', 'verkadalai'],
  ['coriander', 'cilantro', 'dhania'],
  ['onion', 'pyaz', 'pyaaz'],
  ['tomato', 'tamatar'],
  ['garlic', 'lahsun'],
  ['ginger', 'adrak'],
  ['rice', 'chawal', 'sadam', 'annam'],
  ['wheat', 'atta', 'gehu', 'gehun'],
  ['semolina', 'rava', 'sooji', 'suji', 'rawa'],
  ['upma', 'uppuma', 'uppma'],
  ['idli', 'idly'],
  ['dosa', 'dosai', 'dose', 'thosai'],
  ['vada', 'vadai', 'wada'],
  ['sambar', 'sambhar'],
  ['biryani', 'biriyani', 'briyani'],
  ['pulao', 'pulav', 'pilaf'],
  ['puri', 'poori'],
  ['papad', 'pappadam', 'papadum', 'appalam'],
  ['pakora', 'pakoda', 'bhajji', 'bhajiya'],
  ['kheer', 'payasam'],
  ['egg', 'anda', 'muttai'],
  ['omelet', 'omelette', 'omlet'],
  ['milk', 'doodh', 'paal'],
  ['buttermilk', 'chaas', 'chaach', 'mor'],
  ['tea', 'chai'],
  ['coffee', 'kaapi'],
  ['jaggery', 'gur', 'gud', 'vellam'],
  ['sugar', 'cheeni'],
  ['banana', 'kela'],
  ['mango', 'aam'],
  ['apple', 'seb'],
  ['grape', 'angoor'],
  ['papaya', 'papita'],
  ['coconut', 'nariyal', 'thengai'],
  ['corn', 'maize', 'makka', 'bhutta'],
  ['kidney', 'rajma'],
  ['mung', 'moong'],
  ['millet', 'bajra', 'ragi', 'jowar'],
  ['almond', 'badam'],
  ['cashew', 'kaju'],
  ['walnut', 'akhrot'],
  ['raisin', 'kishmish'],
  ['mushroom', 'khumb'],
  ['pea', 'matar', 'mattar'],
  ['carrot', 'gajar'],
  ['radish', 'mooli'],
  ['cucumber', 'kheera'],
  ['capsicum', 'pepper'],
  ['chicken', 'murgh'],
  ['fish', 'machli', 'meen'],
  ['shrimp', 'prawn', 'jhinga'],
  ['mutton', 'lamb', 'goat'],
  ['oat', 'oatmeal', 'porridge'],
  ['cookie', 'biscuit'],
  ['cilantro', 'kothimbir'],
];

/// What is eaten often, among thousands of foods with almost the same name.
const _everyday = {
  'Egg, whole, boiled or poached', 'Egg omelet or scrambled egg', 'Tea, hot, with milk', 'Tea, hot, leaf, black', //
  'Tea, hot, leaf, green',
  'Coffee, brewed',
  'Milk, whole',
  'Milk, low fat (1%)',
  'Yogurt, whole milk, plain',
  'Buttermilk',
  'Rice, white, cooked', //
  'Rice, brown, cooked',
  'Bread, chappatti or roti',
  'Bread, paratha',
  'Bread, naan',
  'Bread, white',
  'Bread, whole wheat',
  'Idli',
  'Dosa, plain', //
  'Dal', 'Cheese, paneer', 'Chicken curry', 'Fish curry', 'Vegetable curry', 'Lentil curry', 'Potato, boiled, usual kind', 'Banana, raw', //
  'Apple, raw',
  'Mango, raw',
  'Orange, raw',
  'Papaya, raw',
  'Grapes, raw',
  'Guava, raw',
  'Pineapple, raw',
  'Watermelon, raw',
  'Pomegranate, raw', //
  'Tomatoes, raw', 'Onions, raw', 'Cucumber, raw', 'Carrots, raw', 'Oatmeal, usual kind', 'Butter, usual kind', 'Ghee, clarified butter', //
  'Sugar, white, granulated or lump',
  'Peanuts, unroasted',
  'Peanut butter',
  'Almonds, unroasted',
  'Cashews, unroasted',
  'Chickpeas, usual kind', //
  'Chicken breast, skin not eaten', 'Salt, table', 'Water, tap', 'Broccoli, cooked', 'Spinach, raw', //
};

/// Without these, "moong dal" would only find dry dal and fried snacks, which have three times the energy of what is in the bowl.
const _alsoCalled = {'Dal': 'masoor toor moong chana urad'};

const _small = {'with', 'and', 'of', 'in', 'the', 'a', 'or', 'from', 'on', 'to'};

/// A word without its plural, so "eggs" and "egg" are one.
String _stem(String w) {
  if (w.length < 4 || w.endsWith('ss')) return w;
  if (w.endsWith('oes')) return w.substring(0, w.length - 2);
  if (w.endsWith('ies')) return '${w.substring(0, w.length - 3)}y';
  return w.endsWith('s') ? w.substring(0, w.length - 1) : w;
}

final _cut = RegExp(r"[^\p{L}\p{N}%]+", unicode: true);
List<String> _words(String text) => [
  for (final w in text.toLowerCase().replaceAll(RegExp("['’]"), '').split(_cut))
    if (w.isNotEmpty) _stem(w),
];

class _Word {
  _Word(this.text);
  final String text;

  /// Pairs of a food and how far from the start of its name the word stands. Names it can only be found by stand further away.
  final List<int> at = [];
}

/// Finds a food by the starts of its words, in any order.
class FoodSearch {
  FoodSearch(Iterable<Food> foods) : foods = foods is List<Food> ? foods : foods.toList() {
    final all = <String, _Word>{};
    _base = List.filled(this.foods.length, 0);
    _keys = List.filled(this.foods.length, '');
    for (final (i, f) in this.foods.indexed) {
      final seen = <String>{};
      _keys[i] = f.key;
      var place = 0;
      for (final (text, more) in [(f.name, 0), (f.brand, 5), (f.also, 4)]) {
        for (final w in _words(text)) {
          if (seen.add(w)) (all[w] ??= _Word(w)).at.addAll([i, more + min(place, 9)]);
          if (!_small.contains(w)) place++;
        }
        // "Banana, raw" is a banana. "Banana chips" are not.
        if (more == 0) {
          final first = _words(text.split(',').first).where((w) => !_small.contains(w)).length;
          _base[i] = place * .1 + min(first, 4) * .25 + _rank(f);
        }
        place = 0;
      }
      if (f.source == FoodSource.usda) {
        for (final w in _words(_alsoCalled[f.name] ?? '')) {
          if (seen.add(w)) (all[w] ??= _Word(w)).at.addAll([i, 5]);
        }
      }
    }
    _all = all;
    _sorted = all.values.toList()..sort((a, b) => a.text.compareTo(b.text));
  }

  final List<Food> foods;
  late final List<String> _keys;
  late final List<double> _base;
  late final Map<String, _Word> _all;
  late final List<_Word> _sorted;

  static final _special = RegExp('baby ?food|infant|toddler|restaurant|fast food|school|^formula', caseSensitive: false);

  /// What is closest to a plate at home comes first.
  static double _rank(Food f) {
    final from = switch (f.source) {
      FoodSource.own => -1.0,
      FoodSource.recipe => -.6,
      FoodSource.usda => f.key.length == 8 && f.key.startsWith('u2') ? 0.0 : .5,
      FoodSource.ifct => .6,
      FoodSource.product => 1.2,
    };
    return from +
        (_special.hasMatch(f.name) ? 1.5 : 0) -
        (f.source == FoodSource.usda && _everyday.contains(f.name) ? 1.2 : 0) -
        (f.name.endsWith('usual kind') ? .3 : 0);
  }

  /// The words that [typed] can mean, with how well each fits. Smaller is better.
  ({Map<_Word, double> fits, bool known}) _meant(String typed) {
    final fits = <_Word, double>{};
    void add(_Word? w, double cost) {
      if (w != null) fits[w] = min(fits[w] ?? 99, cost);
    }

    Iterable<_Word> starting(String with_) sync* {
      var low = 0, high = _sorted.length;
      while (low < high) {
        final mid = (low + high) >> 1;
        _sorted[mid].text.compareTo(with_) < 0 ? low = mid + 1 : high = mid;
      }
      for (; low < _sorted.length && _sorted[low].text.startsWith(with_); low++) {
        yield _sorted[low];
      }
    }

    for (final w in starting(typed)) {
      add(w, w.text == typed ? 0 : .6 + min(w.text.length - typed.length, 8) * .1);
    }
    // "moong" is a food of its own, and not the start of "moongphali".
    final known = _same.any((group) => group.contains(typed));
    for (final group in _same) {
      final whole = group.contains(typed);
      if (!whole && (known || typed.length < 3 || !group.any((g) => g.startsWith(typed)))) continue;
      for (final g in group) {
        add(_all[g], whole ? .3 : .9);
      }
    }
    return (fits: fits, known: known);
  }

  /// Adds the words that [typed] becomes when a letter is wrong.
  void _mistyped(String typed, Map<_Word, double> fits) {
    void add(_Word? w, double cost) {
      if (w != null) fits[w] = min(fits[w] ?? 99, cost);
    }

    final allowed = typed.length >= 8 ? 2 : 1;
    for (final w in _sorted) {
      if ((w.text.length - typed.length).abs() > allowed) continue;
      final wrong = _distance(typed, w.text, allowed);
      if (wrong <= allowed) add(w, 1.5 + wrong);
    }
    for (final group in _same) {
      if (group.any((g) => (g.length - typed.length).abs() <= allowed && _distance(typed, g, allowed) <= allowed)) {
        for (final g in group) {
          add(_all[g], 3);
        }
      }
    }
  }

  /// The best ones first. [often] says how many times a food was eaten, by its key.
  List<Food> find(String text, {Map<String, int> often = const {}, int most = 60}) => among([this], text, often: often, most: most);

  /// The same over several places at once, as if they were one.
  static List<Food> among(List<FoodSearch> places, String text, {Map<String, int> often = const {}, int most = 60}) {
    final typed = _words(text).toSet(), main = typed.where((w) => !_small.contains(w)).toSet();
    final words = main.isEmpty ? typed : main;
    final sum = [for (final _ in places) <int, double>{}], count = [for (final _ in places) <int, int>{}];
    var known = 0;
    for (final w in words) {
      final meant = [for (final p in places) p._meant(w)];
      var many = 0;
      for (final m in meant) {
        for (final word in m.fits.keys) {
          many += word.at.length ~/ 2;
        }
      }
      // Hardly anything starts like this. Perhaps a letter is wrong.
      if (many <= 4 && w.length >= 4 && !meant.any((m) => m.known)) {
        for (final (i, p) in places.indexed) {
          p._mistyped(w, meant[i].fits);
        }
      }
      var found = false;
      for (final (p, m) in meant.indexed) {
        final here = <int, double>{};
        m.fits.forEach((word, cost) {
          for (var k = 0; k < word.at.length; k += 2) {
            final i = word.at[k], c = cost + word.at[k + 1] * .45;
            final old = here[i];
            if (old == null || c < old) here[i] = c;
          }
        });
        found |= here.isNotEmpty;
        here.forEach((i, c) {
          sum[p][i] = (sum[p][i] ?? 0) + c;
          count[p][i] = (count[p][i] ?? 0) + 1;
        });
      }
      if (found) known++;
    }
    if (known == 0) return const [];
    // Foods with all the words. When there are only a few of them, those with one word less come after them.
    var need = words.length, whole = 0;
    for (final c in count) {
      whole += c.values.where((n) => n == need).length;
    }
    if (whole < 8 && need > 1) need = whole > 0 ? need - 1 : min(need - 1, known);
    final found = <(int, int, double)>[];
    for (final (p, place) in places.indexed) {
      sum[p].forEach((i, c) {
        final missing = words.length - count[p][i]!;
        if (words.length - missing < need) return;
        final times = often.isEmpty ? 0 : often[place._keys[i]] ?? 0;
        found.add((p, i, c + missing * 6 + place._base[i] - (times == 0 ? 0 : 3 + min(times, 20) * .1)));
      });
    }
    found.sort(
      (a, b) => a.$3 != b.$3
          ? a.$3.compareTo(b.$3)
          : a.$1 != b.$1
          ? a.$1 - b.$1
          : a.$2 - b.$2,
    );
    // Many packets are in the list two or three times. One of them is enough.
    final shown = <Object>{}, best = <Food>[];
    for (final (p, i, _) in found) {
      final f = places[p].foods[i];
      if (shown.add((f.name.toLowerCase(), f.per100[Nutrient.energy]?.round(), f.ml, f.source == FoodSource.own ? f.key : ''))) best.add(f);
      if (best.length == most) break;
    }
    return best;
  }
}

/// How many letters have to be added, taken away, changed or swapped with their neighbour. It stops counting above [most].
int _distance(String a, String b, int most) {
  var before = List.filled(b.length + 1, 0), last = List.generate(b.length + 1, (j) => j);
  for (var i = 1; i <= a.length; i++) {
    final now = List.filled(b.length + 1, i);
    var best = i;
    for (var j = 1; j <= b.length; j++) {
      final same = a[i - 1] == b[j - 1];
      var d = min(min(last[j], now[j - 1]) + 1, last[j - 1] + (same ? 0 : 1));
      if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) d = min(d, before[j - 2] + 1);
      now[j] = d;
      best = min(best, d);
    }
    if (best > most) return best;
    before = last;
    last = now;
  }
  return last[b.length];
}

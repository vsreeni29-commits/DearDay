import 'package:flutter/foundation.dart';

import '../../core/day_time.dart';
import 'ledger.dart';
import 'money.dart';

const _accents = {'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'í': 'i', 'î': 'i', 'ï': 'i'};
const _more = {'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ñ': 'n', 'ç': 'c'};
String _plain(String text) => text.toLowerCase().split('').map((c) => _accents[c] ?? _more[c] ?? c).join();

/// What the owner is looking for. Everything that is not set matches.
@immutable
class Search {
  const Search({this.words = '', this.from, this.to, this.min, this.max, this.categories = const {}, this.side, this.kinds = const {}});
  final String words;

  /// Both days and both amounts are included.
  final Day? from, to;
  final int? min, max;
  final Set<String> categories;
  final Side? side;
  final Set<Kind> kinds;

  /// How many limits are set besides the words.
  int get count => [
    from != null || to != null,
    min != null || max != null,
    categories.isNotEmpty,
    side != null,
    kinds.isNotEmpty,
  ].where((set) => set).length;

  bool get active => count > 0 || words.trim().isNotEmpty;

  bool matches(Entry e, String categoryName) {
    if (from != null && e.day < from! || to != null && e.day > to!) return false;
    if (min != null && e.amount < min! || max != null && e.amount > max!) return false;
    if (categories.isNotEmpty && !categories.contains(e.category)) return false;
    if (side != null && e.side != side || kinds.isNotEmpty && !kinds.contains(e.kind)) return false;
    final text = _plain('${e.title} $categoryName');
    return _plain(words).split(RegExp(r'\s+')).every((w) => text.contains(w) || parseRupees(w) == e.amount);
  }

  Search withWords(String words) =>
      Search(words: words, from: from, to: to, min: min, max: max, categories: categories, side: side, kinds: kinds);
}

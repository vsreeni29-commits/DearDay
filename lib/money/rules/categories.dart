import 'package:flutter/foundation.dart' hide Category;

import 'ledger.dart';

/// What money was spent on, or where it came from.
@immutable
class Category {
  const Category(this.id, this.emoji, this.name, {this.words = '', this.income = false, this.hidden = false});
  final String id, emoji, name;

  /// What a sentence may say for it, with commas between.
  final String words;

  /// For money that comes in.
  final bool income;

  /// No longer offered. Older entries still show it.
  final bool hidden;

  Category copyWith({String? emoji, String? name, bool? hidden}) =>
      Category(id, emoji ?? this.emoji, name ?? this.name, words: words, income: income, hidden: hidden ?? this.hidden);
}

/// Used by the app itself.
const cashCategory = 'cash',
    billCategory = 'bill',
    otherCategory = 'other',
    salaryCategory = 'salary',
    loanCategory = 'loans',
    goalCategory = 'goals';

const standardCategories = [
  Category(
    'food',
    '🍛',
    'Food',
    words:
        'food, lunch, dinner, breakfast, brunch, supper, snack, tea, chai, coffee, juice, meal, pizza, burger, biryani, dosa, idli, thali, '
        'ice cream, sweets, cake, restaurant, hotel, cafe, café, canteen, swiggy, zomato, water bottle, drinks',
  ),
  Category(
    'groceries',
    '🥦',
    'Groceries',
    words:
        'grocery, groceries, vegetable, fruit, milk, rice, atta, flour, dal, oil, egg, bread, curd, meat, chicken, fish, supermarket, '
        'kirana, provisions, blinkit, zepto, instamart, bigbasket, dmart, onion, tomato, sugar, salt, masala, ration, '
        'apple, banana, mango, orange, potato, water can',
  ),
  Category(
    'travel',
    '🚌',
    'Travel',
    words:
        'travel, uber, ola, rapido, taxi, cab, auto, rickshaw, bus, train, metro, flight, toll, parking, trip, fare, airport, irctc, '
        'fastag, bus ticket, train ticket, flight ticket',
  ),
  Category('fuel', '⛽', 'Fuel', words: 'fuel, petrol, diesel, cng, petrol pump'),
  Category(
    'rent',
    '🏠',
    'Rent and home',
    words: 'rent, maid, cook, plumber, electrician, carpenter, repair, furniture, maintenance, house, laundry, dhobi, cleaning, ironing',
  ),
  Category(
    'bills',
    '💡',
    'Bills',
    words:
        'bill, electricity, electricity bill, power bill, water bill, phone bill, gas, gas cylinder, cylinder, broadband, wifi, internet, '
        'recharge, mobile recharge, dth, postpaid, insurance, premium, tax',
  ),
  Category(
    'shopping',
    '🛍️',
    'Shopping',
    words:
        'shopping, shoe, shirt, clothes, dress, jeans, saree, kurta, sock, bag, watch, laptop, phone, mobile, headphone, charger, '
        'amazon, flipkart, myntra, meesho, ajio, electronics',
  ),
  Category(
    'health',
    '💊',
    'Health and care',
    words: 'haircut, salon, barber, parlour, medicine, doctor, hospital, clinic, pharmacy, medical, dentist, tablets, checkup, gym, health, blood test, x ray, spectacles',
  ),
  Category(
    'fun',
    '🎬',
    'Fun',
    words: 'movie, cinema, film, netflix, hotstar, spotify, prime, youtube, game, concert, party, outing, book, toy, subscription',
  ),
  Category(
    'family',
    '👪',
    'Family',
    words: 'family, kids, wedding, birthday, mom, mum, mother, dad, father, brother, sister, wife, husband, son, daughter, parents',
  ),
  Category(
    'education',
    '📚',
    'Education',
    words:
        'education, school, college, tuition, course, exam, tuition fees, stationery, notebook, pen, school fees, college fees, textbook',
  ),
  Category(loanCategory, '🏦', 'EMI and loans', words: 'emi, loan, home loan, car loan, personal loan, loan interest'),
  Category(cashCategory, '💵', 'Cash'),
  Category(billCategory, '💳', 'Card bill'),
  Category(salaryCategory, '💼', 'Salary', words: 'salary, wages, bonus, stipend, pay', income: true),
  Category(
    'work',
    '💻',
    'Freelance and business',
    words:
        'freelance, freelancing, freelancer, business, client, commission, consulting, consultancy, project, tuition, side work, side job',
    income: true,
  ),
  Category('rental', '🔑', 'Rent received', words: 'rent, rental, tenant', income: true),
  Category('sold', '🏷️', 'Something sold', words: 'sold, sale', income: true),
  Category('interest', '🪙', 'Interest', words: 'interest, dividend', income: true),
  Category('gift', '🎁', 'Gift', words: 'gift', income: true),
  Category(otherCategory, '📦', 'Other'),
  Category(goalCategory, '🎯', 'Goals'),
];

/// Whether [c] is offered for entries of this [kind].
bool fits(Category c, Kind kind) => switch (kind) {
  Kind.bill => c.id == billCategory,
  Kind.saved || Kind.taken => c.id == goalCategory,
  Kind.income => c.income || c.id == otherCategory,
  _ => !c.income && c.id != billCategory && c.id != goalCategory,
};

List<String> _split(String text) => [
  for (final w in text.toLowerCase().split(RegExp(r'[^\p{L}\p{N}]+', unicode: true)))
    if (w.isNotEmpty) w.length > 3 && w.endsWith('s') && !w.endsWith('ss') ? w.substring(0, w.length - 1) : w,
];

const _strong = {'emi', 'loan'};

/// The category that [text] speaks of, or null. The owner's own names come first, then longer words, then earlier ones.
String? categoryFor(String text, Kind kind, List<Category> categories) {
  final said = _split(text);
  String? found;
  var best = (0, 0, 0);
  void look(Category c, String words, int rank) {
    final wanted = _split(words);
    for (var i = 0; wanted.isNotEmpty && i + wanted.length <= said.length; i++) {
      if (!listEquals(said.sublist(i, i + wanted.length), wanted)) continue;
      final score = (rank, wanted.length, -i);
      if (found == null || _more(score, best)) (found, best) = (c.id, score);
      return;
    }
  }

  for (final c in categories) {
    if (c.hidden || !fits(c, kind)) continue;
    final standard = standardCategories.any((s) => s.id == c.id && s.name == c.name);
    look(c, c.name, standard ? 0 : 2);
    for (final words in c.words.split(',')) {
      // A "laptop EMI" is no shopping.
      look(c, words, _strong.contains(words.trim()) ? 1 : 0);
    }
  }
  return found;
}

bool _more((int, int, int) a, (int, int, int) b) => a.$1 != b.$1
    ? a.$1 > b.$1
    : a.$2 != b.$2
    ? a.$2 > b.$2
    : a.$3 > b.$3;

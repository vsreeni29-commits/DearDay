import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/search.dart';
import 'package:flutter_test/flutter_test.dart';

final day = Day.ymd(2027, 1, 10);

void main() {
  final lunch = Entry(id: '1', day: day, kind: Kind.spent, amount: 25000, side: Side.card, category: 'food', title: 'Lunch at the café');
  final rent = Entry(id: '2', day: day.add(-9), kind: Kind.spent, amount: 1800000, category: 'rent', title: 'Rent');
  final salary = Entry(id: '3', day: day.add(-9), kind: Kind.income, amount: 8500000, category: 'salary', title: 'Salary');
  final bill = Entry(id: '4', day: day.add(-5), kind: Kind.bill, amount: 1250000, category: 'bill', title: '');
  final all = [lunch, rent, salary, bill];
  String names(String category) => {'food': 'Food', 'rent': 'Rent', 'salary': 'Salary', 'bill': 'Card bill'}[category]!;
  String found(Search s) => [
    for (final e in all)
      if (s.matches(e, names(e.category))) e.id,
  ].join();

  test('nothing chosen shows everything', () {
    expect(found(const Search()), '1234');
    expect(const Search().active, false);
  });
  test('words, in any order, large or small, with or without accents', () {
    expect(found(const Search(words: 'LUNCH')), '1');
    expect(found(const Search(words: 'cafe lun')), '1');
    expect(found(const Search(words: 'card bill')), '4', reason: 'the category counts as a word');
    expect(found(const Search(words: 'xyz')), '');
    expect(const Search(words: '  ').active, false);
  });
  test('an amount as a word', () {
    expect(found(const Search(words: '250')), '1');
    expect(found(const Search(words: '18,000')), '2');
  });
  test('days, both included', () {
    expect(found(Search(from: day.add(-9), to: day.add(-5))), '234');
    expect(found(Search(from: day)), '1');
    expect(found(Search(to: day.add(-6))), '23');
  });
  test('amounts, both included', () {
    expect(found(const Search(min: 25000, max: 1250000)), '14');
    expect(found(const Search(min: 1250001)), '23');
  });
  test('categories', () => expect(found(const Search(categories: {'food', 'rent'})), '12'));
  test('debit or credit card', () {
    expect(found(const Search(side: Side.card)), '1');
    expect(found(const Search(side: Side.debit)), '234');
  });
  test('kinds', () => expect(found(const Search(kinds: {Kind.income})), '3'));
  test('all together', () {
    final s = Search(words: 're', from: day.add(-9), max: 1800000, categories: const {'rent'}, side: Side.debit, kinds: const {Kind.spent});
    expect(found(s), '2');
    expect(s.active, true);
    expect(s.count, 5, reason: 'how many limits are set, without the words');
  });
}

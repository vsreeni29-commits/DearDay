import 'dart:math';

import 'package:dear_day/money/rules/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Rupees are shown', () {
    test('with Indian commas', () {
      expect(rupees(0), '₹0');
      expect(rupees(25000), '₹250');
      expect(rupees(100000), '₹1,000');
      expect(rupees(12500000), '₹1,25,000');
      expect(rupees(1234567800), '₹1,23,45,678');
    });
    test('with paise only when there are some', () {
      expect(rupees(125050), '₹1,250.50');
      expect(rupees(5), '₹0.05');
    });
    test('below zero', () => expect(rupees(-125050), '-₹1,250.50'));
    test('without commas in a field that is being changed', () {
      expect(plainRupees(12500000), '125000');
      expect(plainRupees(125050), '1250.50');
    });
  });

  group('Rupees are read', () {
    for (final (text, paise) in [
      ('250', 25000),
      ('0', 0),
      ('1250.5', 125050),
      ('1250.50', 125050),
      ('.75', 75),
      ('1,250', 125000),
      ('1,25,000', 12500000),
      ('125,000', 12500000),
      (' ₹ 250 ', 25000),
      ('Rs. 250', 25000),
      ('Rs 250/-', 25000),
      ('INR 250', 25000),
      ('250 rupees', 25000),
      ('2k', 200000),
      ('2.5K', 250000),
      ('1.5 lakh', 15000000),
      ('2 lakhs', 20000000),
      ('1L', 10000000),
      ('1 crore', 1000000000),
      ('250.', 25000),
    ]) {
      test('"$text"', () => expect(parseRupees(text), paise));
    }
    for (final text in ['', ' ', 'abc', '-250', '1.234', '1..5', '12 34', '1,2', '₹', 'k', '1,25,00', '99999999999', '1.005k5']) {
      test('"$text" is not an amount', () => expect(parseRupees(text), null));
    }
    test('what is shown can be read again, for 20,000 random amounts', () {
      final random = Random(1);
      for (var i = 0; i < 20000; i++) {
        final paise = random.nextInt(1 << 31) * (random.nextInt(4) + 1);
        expect(parseRupees(rupees(paise)), paise);
        expect(parseRupees(plainRupees(paise)), paise);
      }
    });
  });
}

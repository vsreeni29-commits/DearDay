import 'dart:io';
import 'dart:typed_data';

import 'package:dear_day/food/rules/amount.dart';
import 'package:dear_day/food/rules/barcode.dart';
import 'package:dear_day/food/rules/catalogue.dart';
import 'package:dear_day/food/rules/food.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/rules/search.dart';
import 'package:flutter_test/flutter_test.dart';

Food food(String key, String name, {String brand = '', String also = ''}) =>
    Food(key: key, name: name, brand: brand, also: also, per100: const Values({Nutrient.energy: 100}));

void main() {
  group('finding among a few', () {
    final search = FoodSearch([
      food('u1', 'Egg, whole, boiled'),
      food('u2', 'Eggplant, cooked'),
      food('u3', 'Yogurt, whole milk, plain'),
      food('u4', 'Bread, chappatti or roti'),
      food('u5', 'Banana chips'),
      food('u6', 'Banana, raw'),
      food('u7', 'Ice cream, banana split with nuts and cherries'),
      food('i1', 'Bengal gram, dal, raw (Indian)', also: 'chana dal kadale bele'),
      food('p1', 'Maggi 2-Minute Masala Noodles', brand: 'Nestle'),
      food('u8', 'Sweet potato, baked'),
      food('u9', 'Potato, boiled'),
    ]);
    List<String> find(String words) => [for (final f in search.find(words)) f.key];

    test('the start of a word is enough, in any order and without commas', () {
      expect(find('ban'), containsAllInOrder(['u6', 'u7']));
      expect(find('raw banana').first, 'u6');
      expect(find('boiled egg').first, 'u1');
      expect(find('EGG').first, 'u1');
      expect(find('mag nood').first, 'p1');
      expect(find('nestle'), ['p1']);
    });

    test('the food itself comes before what only has it inside', () {
      expect(find('banana').first, 'u6');
      expect(find('potato').first, 'u9');
      expect(find('egg'), containsAllInOrder(['u1', 'u2']));
    });

    test('Indian and English names find the same', () {
      expect(find('curd'), ['u3']);
      expect(find('dahi'), ['u3']);
      expect(find('brinjal'), ['u2']);
      expect(find('chapati'), ['u4']);
      expect(find('roti'), ['u4']);
      expect(find('aloo').first, 'u9');
      expect(find('chana dal').first, 'i1');
      expect(find('kadale'), ['i1']);
    });

    test('a word that is nowhere finds nothing, and one that is typed wrong finds the nearest', () {
      expect(find('xyzzy'), isEmpty);
      expect(find(''), isEmpty);
      expect(find('  ,  '), isEmpty);
      expect(find('yoghurt'), ['u3']);
      expect(find('bannana').first, 'u6');
      expect(find('noodels'), ['p1']);
    });

    test('what was eaten before comes first', () {
      expect(
        [
          for (final f in search.find('banana', often: {'u5': 4})) f.key,
        ].first,
        'u5',
      );
    });
  });

  group('barcodes', () {
    test('the last digit says whether it was read right', () {
      for (final good in ['8901058000290', '4006381333931', '96385074', '036000291452', '5901234123457']) {
        expect(Barcode.read(good), isNotNull, reason: good);
      }
      for (final bad in ['8901058000291', '123', '', '89010580002900', 'abcdefghijklm', '96385075']) {
        expect(Barcode.read(bad), isNull, reason: bad);
      }
    });

    test('the American twelve digits are the same as the thirteen with a zero', () {
      expect(Barcode.read('036000291452'), '0036000291452');
      expect(Barcode.read('0036000291452'), '0036000291452');
      expect(Barcode.read(' 8901 0580 00290 '), '8901058000290');
    });
  });

  group('the built-in foods', () {
    late final Catalogue foods, products;
    setUpAll(() {
      foods = Catalogue.read(File('assets/food/foods.gz').readAsBytesSync());
      products = Catalogue.read(File('assets/food/products.gz').readAsBytesSync());
    });

    test('are all there', () {
      expect(foods.length, 13657);
      expect(products.length, 14769);
    });

    test('can be read unpacked too, as the browser preview has them', () {
      final file = gzip.decode(File('assets/food/products.gz').readAsBytesSync());
      final same = Catalogue.read(Uint8List.fromList(file));
      expect(same.length, products.length);
      final (a, b) = (same.all.last, products.all.last);
      expect([a.key, a.name, a.brand, a.per100[Nutrient.energy]], [b.key, b.name, b.brand, b.per100[Nutrient.energy]]);
    });

    test('have the values of their sources', () {
      final egg = foods.byKey('u171287')!;
      expect(egg.name, 'Egg, whole, raw, fresh');
      expect(egg.per100[Nutrient.energy], 143);
      expect(egg.per100[Nutrient.choline], closeTo(293.8, 1e-9));
      expect(egg.per100[Nutrient.selenium], closeTo(30.7, 1e-9));
      expect(egg.measures, contains(const Measure('large', 50)));
      expect(egg.source, FoodSource.usda);

      final spinach = foods.byKey('iC033')!;
      expect(spinach.per100[Nutrient.iron], closeTo(2.95, 1e-9));
      expect(spinach.per100[Nutrient.carbs], closeTo(2.05 + 2.38, .01), reason: 'with its fibre');
      expect(spinach.per100[Nutrient.choline], isNull);
      expect(spinach.source, FoodSource.ifct);

      final milk = foods.byKey('iL002')!;
      expect(milk.per100[Nutrient.cholesterol], isNull, reason: 'milk has some, the table has not measured it');
      expect(foods.byKey('iA015')!.per100[Nutrient.cholesterol], 0, reason: 'rice has none');
    });

    test('can all be read, and no value is impossible', () {
      for (final all in [foods, products]) {
        for (var i = 0; i < all.length; i++) {
          final f = all[i];
          expect(f.name, isNotEmpty);
          expect(f.per100[Nutrient.energy], inInclusiveRange(0, 905), reason: f.name);
          for (final n in [Nutrient.protein, Nutrient.fat, Nutrient.carbs, Nutrient.fibre]) {
            final v = f.per100[n];
            if (v != null) expect(v, inInclusiveRange(0, 101), reason: '${f.name}, ${n.label}');
          }
          for (final m in f.measures) {
            expect(m.weight, greaterThan(0), reason: f.name);
          }
        }
      }
    });

    test('a product is found by its barcode, and drinks are in millilitres', () {
      final some = [for (var i = 0; i < products.length; i += 500) products[i]];
      for (final p in some) {
        expect(products.byBarcode(p.barcode!)!.name, p.name);
      }
      expect(products.byBarcode('5901234123457'), isNull);
      expect(some.where((p) => p.ml), isNotEmpty);
      expect(some.every((p) => p.source == FoodSource.product), isTrue);
    });

    test('what people eat here is found in the first few', () {
      final search = FoodSearch([...foods.all, ...products.all]);
      const wanted = {
        'idli': 'Idli', 'dosa': 'Dosa, plain', 'sambar': 'Sambar, vegetable stew', 'dal': 'Dal', 'roti': 'Bread, chappatti or roti', //
        'chapati': 'Bread, chappatti or roti', 'paneer': 'Cheese, paneer', 'palak paneer': 'Palak Paneer', 'samosa': 'Samosa', //
        'chicken curry': 'Chicken curry', 'chicken biryani': 'Biryani with chicken', 'upma': 'Upma', 'vada': 'Vada', //
        'naan': 'Bread, naan', 'paratha': 'Bread, paratha', 'ghee': 'Ghee, clarified butter', 'papad': 'Papad, grilled or broiled', //
        'boiled egg': 'Egg, whole, boiled or poached', 'banana': 'Banana, raw', 'curd': 'Yogurt, whole milk, plain', //
        'cooked rice': 'Rice, white, cooked', 'apple': 'Apple, raw', 'almonds': 'Almonds, unroasted', 'peanut butter': 'Peanut butter', //
        'milk': 'Milk, whole',
        'oats': 'Oatmeal',
        'tea': 'Tea, hot',
        'coffee': 'Coffee, brewed',
        'aloo': 'Potato',
        'omelette': 'Egg omelet', //
      };
      final lost = <String, List<String>>{};
      for (final MapEntry(key: words, value: name) in wanted.entries) {
        final found = [for (final f in search.find(words).take(8)) f.name];
        if (!found.any((f) => f.startsWith(name))) lost[words] = found;
      }
      expect(lost, isEmpty);
    });

    test('everyday food comes first, and nothing stands there twice', () {
      final search = FoodSearch([...foods.all, ...products.all]);
      const first = {
        'egg': 'Egg, whole, boiled or poached',
        'tea': 'Tea, hot, with milk',
        'chai': 'Tea, hot, with milk',
        'rice': 'Rice, white, cooked', //
        'milk': 'Milk, whole', 'curd': 'Yogurt, whole milk, plain', 'apple': 'Apple, raw', 'omelette': 'Egg omelet or scrambled egg', //
        'mango': 'Mango, raw',
        'potato': 'Potato, boiled, usual kind',
        'banana': 'Banana, raw',
        'dosa': 'Dosa, plain',
        'salt': 'Salt, table', //
      };
      expect({for (final w in first.keys) w: search.find(w).first.name}, first);
      for (final w in ['egg', 'maggi', 'coffee', 'paneer', 'butter', 'bread']) {
        final shown = [for (final f in search.find(w)) '${f.name.toLowerCase()} ${f.per100[Nutrient.energy]!.round()} ${f.ml}'];
        expect(shown.toSet(), hasLength(shown.length), reason: w);
      }
    });

    test('a cooked dal comes before packets of dry dal and fried snacks, whichever dal it is', () {
      final search = FoodSearch([...foods.all, ...products.all]);
      const kinds = [
        'masoor dal',
        'masur dal',
        'toor dal',
        'tur dal',
        'arhar dal',
        'moong dal',
        'mung dal',
        'chana dal',
        'urad dal',
        'moong dhal',
      ];
      for (final words in kinds) {
        final found = search.find(words);
        expect(found.first.name, 'Dal', reason: words);
        expect(found.any((f) => f.source == FoodSource.product), isTrue, reason: 'the packets are still there for $words');
      }
      // The grain alone, and a packet with its brand, are still found first by their own words.
      expect(search.find('moong').first.name, startsWith('Mung'));
      expect(search.find('chana').first.name, startsWith('Chickpeas'));
      expect(search.find('moong dal haldiram').first.source, FoodSource.product);
    });

    test('a word too many, or one that is typed wrong, still finds something', () {
      final search = FoodSearch([...foods.all, ...products.all]);
      List<String> names(String words) => [for (final f in search.find(words).take(8)) f.name];
      expect(names('black coffee'), contains('Coffee, brewed'));
      expect(names('homemade dosa'), contains('Dosa, plain'));
      expect(names('paratta').join(), contains('paratha'));
      expect(search.find('noodels').length, greaterThan(20));
      expect(names('brocoli'), contains('Broccoli, cooked'));
    });

    test('finding takes no longer than a blink', () {
      final search = FoodSearch([...foods.all, ...products.all]);
      final watch = Stopwatch()..start();
      const words = ['b', 'ba', 'ban', 'bana', 'banan', 'banana', 'chicken curry', 'masala do', 'yoghurt', 'qqqq'];
      for (final w in words) {
        search.find(w);
      }
      expect(watch.elapsedMilliseconds / words.length, lessThan(60));
    });
  });

  test('several places are searched as if they were one', () {
    final foods = Catalogue.read(File('assets/food/foods.gz').readAsBytesSync()).all;
    final own = [food('o1', 'My dosa'), food('o2', 'Protein bar', brand: 'Home'), food('r1', 'Plain dosa')];
    final one = FoodSearch([...foods, ...own]), places = [FoodSearch(foods), FoodSearch(own)];
    for (final words in ['dosa', 'plain dosa', 'egg', 'eg', 'bannana', 'protein', 'home bar', 'curd rice', 'dossa', 'qwertz', 'milk 1%']) {
      expect([for (final f in FoodSearch.among(places, words)) f.key], [for (final f in one.find(words)) f.key], reason: words);
    }
    expect(FoodSearch.among(places, 'dosa', often: {'o1': 3}).first.key, 'o1');
  });
}

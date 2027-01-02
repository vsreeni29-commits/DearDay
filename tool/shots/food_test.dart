import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/screens/food_checks.dart';
import '../../test/screens/harness.dart';
import 'shot.dart';

void main() {
  shot('food-tablet', squareTablet, tuesday(14, 40), steps: showFood);
  shot('food-tablet-upright', squareTablet.flipped, tuesday(14, 40), steps: showFood);
  shot('food-tablet-morning', squareTablet, tuesday(9, 30), steps: showFood);
  shot('food-tablet-evening', squareTablet, tuesday(19, 30), steps: showFood);
  shot('food-tablet-night', squareTablet, tuesday(22, 10), steps: showFood);
  shot('food-phone', phone, tuesday(14, 40), steps: showFood);

  /// Opens something on the Food page of the made-up day.
  void open(String name, Future<void> Function(App a) steps, {Size size = squareTablet, DateTime? at}) => shot(
    name,
    size,
    at ?? tuesday(14, 40),
    steps: (a) async {
      await showFood(a);
      await steps(a);
    },
  );
  for (final (end, size) in [('', squareTablet), ('-upright', squareTablet.flipped), ('-phone', phone)]) {
    open('food-find$end', size: size, (a) => a.tap('add-food'));
    open('food-found$end', size: size, (a) async {
      await a.tap('add-food');
      await a.type('find-food', 'curd rice');
    });
    open('food-amount$end', size: size, (a) async {
      await a.tap('add-food');
      await a.type('find-food', 'papaya raw');
      await a.tapText('Papaya, raw');
    });
    open('food-nutrient$end', size: size, (a) => a.tap('nutrient-choline'));
    open('food-targets$end', size: size, (a) => a.tap('targets'));
    open('food-minerals$end', size: size, (a) async {
      await a.tap('targets');
      await a.tap('targets-minerals');
      await reachOnly(a, 'targets-selenium');
    });
    open('food-aim$end', size: size, (a) async {
      await a.tap('targets');
      await a.tap('aim');
    });
    open('food-pace$end', size: size, (a) async {
      await a.tap('targets');
      await a.tap('aim');
      await reachOnly(a, 'pace-steady');
    });
    open('food-result$end', size: size, (a) async {
      await a.tap('targets');
      await a.tap('aim');
      await reachOnly(a, 'aim-result');
    });
    open('food-selenium$end', size: size, (a) => a.tap('nutrient-selenium'));
    open('food-stands$end', size: size, (a) => reachOnly(a, 'day-stands'));
    open('food-waist$end', size: size, (a) => a.tap('measure-waist'));
    open('food-new-weight$end', size: size, (a) async {
      await a.tap('weigh');
      await a.type('weight', '66.8');
      await a.tapText('Save');
      await reachOnly(a, 'new-targets');
    });
    shot('food-first$end', size, tuesday(14, 40), steps: showFood, samples: false);
    open('food-list$end', size: size, (a) => reachOnly(a, 'nutrient-calcium'));
    open('food-weight$end', size: size, (a) => reachOnly(a, 'weigh'));
    open('food-calories$end', size: size, (a) async {
      await reachOnly(a, 'calories-columns');
      await a.tester.tapAt(a.tester.getCenter(find.byKey(const ValueKey('calories-columns'))) + const Offset(60, 0));
      await a.settle();
    });
    open('food-camera$end', size: size, (a) => a.tap('camera'));
    open('food-photo$end', size: size, (a) async {
      await a.tap('camera');
      await a.tap('shoot');
      await a.wait(700);
    });
    open('food-label$end', size: size, (a) async {
      await a.tap('add-food');
      await a.tap('find-label');
    });
    open('food-recipes$end', size: size, (a) async {
      await a.tap('add-food');
      await a.tap('find-recipes');
    });
  }
}

Future<void> reachOnly(App a, String key) async {
  await a.tester.ensureVisible(find.byKey(ValueKey(key), skipOffstage: false));
  await a.settle();
}

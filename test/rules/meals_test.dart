import 'package:dear_day/food/rules/meals.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which activities are meals, so that food can be logged from them.
void main() {
  for (final (name, emoji) in [
    ('Breakfast', '⭐'),
    ('BREAKFAST + news', '📰'),
    ('Lunch break', '💼'),
    ('Team lunch', '👥'),
    ('Birthday dinner', '🎂'),
    ('Tea and a stretch', '🫖'),
    ('Chai with Dadi', '⭐'),
    ('Evening snacks', '🍎'),
    ('Tiffin', '⭐'),
    ('Nashta', '⭐'),
    ('Khana khane ka samay', '⭐'),
    ('Eat something', '⭐'),
    ('Pre-workout meal', '🏋️'),
    ('Coffee', '☕'),
    ('Dinner, then a walk', '🚶'),
    ('With Meera', '🍽️'),
    ('Sunday', '🍛'),
    ('Sunday', '🍽'),
  ]) {
    test('"$name" $emoji is a meal', () => expect(isMeal(name, emoji), isTrue));
  }

  for (final (name, emoji) in [
    ('Badminton', '🏸'),
    ('Cook dinner', '🍳'),
    ('Cooking', '🍛'),
    ('Make breakfast for the kids', '🍳'),
    ('Prepare lunch', '🍱'),
    ('Lunch prep', '🍱'),
    ('Pack the tiffin', '🍱'),
    ('Buy snacks', '🛒'),
    ('Order dinner', '🥡'),
    ('Plan the meals', '🗓️'),
    ('Wash the dishes after lunch', '🍽️'),
    ('Dishes', '🍽️'),
    ('Book a table for dinner', '📞'),
    ('Steam the shirts', '👔'),
    ('Team meeting', '👥'),
    ('Launch the page', '🚀'),
    ('Theatre', '🎭'),
    ('Birthday', '🎂'),
    ('Groceries', '🍎'),
    ('', '⭐'),
  ]) {
    test('"$name" $emoji is not a meal', () => expect(isMeal(name, emoji), isFalse));
  }
}

const _meals = {
  'breakfast', 'brunch', 'lunch', 'dinner', 'supper', 'snack', 'snacks', 'tiffin', 'nashta', 'naashta', 'khana', 'meal', 'meals', 'eat', //
  'eating', 'tea', 'chai', 'coffee', 'dessert', 'buffet', 'feast', 'picnic', 'iftar', 'sehri', 'suhoor',
};

/// With one of these it is work for a meal, or after it.
const _chores = {
  'cook', 'cooking', 'bake', 'baking', 'make', 'making', 'prepare', 'preparing', 'prep', 'pack', 'packing', 'buy', 'buying', 'order', //
  'shop', 'shopping', 'groceries', 'plan', 'planning', 'book', 'booking', 'reserve', 'pay', 'wash', 'washing', 'dishes', 'clean',
  'cleaning', 'serve', 'deliver', 'recipe', 'recipes',
};

const _plates = {
  '🍽',
  '🍴',
  '🥢',
  '🍛',
  '🍲',
  '🥗',
  '🍱',
  '🍜',
  '🥣',
  '🍚',
  '🥪',
  '🍕',
  '🍔',
  '🌮',
  '🌯',
  '🥘',
  '🫕',
  '🥞',
  '🍝',
  '☕',
  '🍵',
  '🫖',
};

/// Whether an activity is a meal, so that food can be logged from it. Its words come first. The emoji decides when they say nothing.
bool isMeal(String name, String emoji) {
  final words = RegExp('[a-z]+').allMatches(name.toLowerCase()).map((m) => m[0]!).toSet();
  if (words.any(_chores.contains)) return false;
  return words.any(_meals.contains) || _plates.contains(emoji.replaceAll('\uFE0F', ''));
}

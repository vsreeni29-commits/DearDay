import 'package:dear_day/food/rules/amount.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a count is read the way people write it', () {
    const all = {
      '2': 2.0, '1.5': 1.5, '1,5': 1.5, '.5': .5, '1/2': .5, '1 1/2': 1.5, '½': .5, '1½': 1.5, '2 ¼': 2.25, '¾': .75, //
      ' 3 ': 3.0, '150': 150.0, '0,25': .25, '1/3': 1 / 3, '2 1/4': 2.25, '1,250': 1250.0, '10 1/2': 10.5,
    };
    for (final MapEntry(:key, :value) in all.entries) {
      expect(parseCount(key), closeTo(value, 1e-9), reason: '"$key"');
    }
  });

  test('what could be meant in two ways, or is no amount, is not guessed', () {
    for (final t in ['', 'two', '1.500', '1/0', '-2', '0', '1 2', '1/2/3', '1.2.3', '1.5 1/2', '99999', '5 g', '1,25,000']) {
      expect(parseCount(t), isNull, reason: '"$t"');
    }
  });

  test('a count is written short', () {
    expect(countLabel(2), '2');
    expect(countLabel(1.5), '1½');
    expect(countLabel(.25), '¼');
    expect(countLabel(.75), '¾');
    expect(countLabel(1 / 3), '⅓');
    expect(countLabel(2 / 3), '⅔');
    expect(countLabel(1.2), '1.2');
    expect(countLabel(150), '150');
    expect(countLabel(37.25), '37.25');
    expect(countLabel(.164), '0.16');
  });

  test('a field shows a count with plain digits, and reads it again as the same', () {
    for (final v in [2.0, 1.5, .25, 150.0, 37.25, 1.2]) {
      expect(parseCount(countText(v)), closeTo(v, 1e-9));
    }
    expect(countText(1.5), '1.5');
  });

  test('an amount says its measure, and the grams when the measure is another one', () {
    expect(const Amount(150, Measure.gram).label, '150 g');
    expect(const Amount(200, Measure.millilitre).label, '200 ml');
    expect(const Amount(1.5, Measure('cup', 200)).label, '1½ cups');
    expect(const Amount(1, Measure('cup', 200)).label, '1 cup');
    expect(const Amount(.5, Measure('cup', 200)).label, '½ cup');
    expect(const Amount(3, Measure('piece', 40)).label, '3 pieces');
    expect(const Amount(2, Measure('medium (7" to 7-7/8" long)', 118)).label, '2 medium');
    expect(const Amount(2, Measure('cup, sliced', 150)).label, '2 cups, sliced');
    expect(const Amount(2, Measure('tbsp', 15)).label, '2 tbsp');
    expect(const Amount(2, Measure('glass', 250)).label, '2 glasses');
    expect(const Amount(2, Measure('slice', 30)).label, '2 slices');
    expect(const Amount(2, Measure('large', 50)).label, '2 large');
    expect(const Amount(2, Measure('vada', 50)).label, '2 vadas');
    expect(const Amount(2, Measure('small bowl', 150)).label, '2 small bowls');
    expect(const Amount(2, Measure('sandwich', 80)).label, '2 sandwiches');
    expect(const Amount(2, Measure('pastry', 80)).label, '2 pastries');
    expect(const Amount(1.5, Measure('cup', 200)).grams, 300);
  });

  test('the measures of a food start with the one it is counted in most easily, and always know grams', () {
    final milk = measuresFor(const [Measure('tbsp', 15), Measure('cup', 244)], ml: false);
    expect([for (final m in milk) m.name], ['cup', 'tbsp', 'g']);
    expect(
      [
        for (final m in measuresFor(const [Measure('serving', 30)], ml: true)) m.name,
      ],
      ['serving', 'ml'],
    );
    expect([for (final m in measuresFor(const [], ml: false)) m.name], ['g']);
  });
}

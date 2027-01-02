import 'package:dear_day/reflect/rules/taps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TwoTaps taps;
  setUp(() => taps = TwoTaps());
  Duration ms(int n) => Duration(milliseconds: n);

  /// One touch of [pointer] from [from] for [long] ms.
  bool touch(int from, {int long = 60, double x = 0, double y = 0, int pointer = 1}) {
    taps.down(pointer, ms(from), x, y);
    return taps.up(pointer, ms(from + long), x, y);
  }

  test('two quick taps on one spot are meant', () {
    expect(touch(0), isFalse);
    expect(touch(180, x: 10, y: -8), isTrue);
  });

  test('a third tap begins anew', () => expect([touch(0), touch(180), touch(360), touch(540)], [false, true, false, true]));

  test('one tap is not, nor two that are slow, far apart or long', () {
    expect([touch(0), touch(500)], [false, false]);
    taps = TwoTaps();
    expect([touch(0), touch(180, x: 40)], [false, false]);
    taps = TwoTaps();
    expect([touch(0, long: 400), touch(500)], [false, false]);
    taps = TwoTaps();
    expect([touch(0), touch(180, long: 400)], [false, false]);
  });

  test('a touch that slides is no tap', () {
    touch(0);
    taps.down(1, ms(150), 0, 0);
    taps.move(1, 60, 0);
    taps.move(1, 2, 0);
    expect(taps.up(1, ms(210), 2, 0), isFalse);
    expect(touch(300), isFalse);
  });

  test('beside a resting hand nothing is meant', () {
    taps.down(9, ms(0), 300, 200);
    expect([touch(100), touch(250)], [false, false]);
    taps.up(9, ms(400), 300, 200);
    expect([touch(500), touch(650)], [false, true]);
  });

  test('a hand that lands between two taps spoils them', () {
    touch(0);
    touch(100, pointer: 2, x: 300);
    expect(touch(200), isFalse);
  });

  test('a touch that is broken off counts for nothing', () {
    touch(0);
    taps.down(1, ms(150), 0, 0);
    taps.cancel(1);
    expect(touch(250), isFalse);
  });
}

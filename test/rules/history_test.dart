import 'package:dear_day/reflect/rules/history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('goes back and forward', () {
    final h = History('');
    expect((h.canUndo, h.canRedo), (false, false));
    h
      ..record('a')
      ..record('ab');
    expect(h.undo(), 'a');
    expect(h.undo(), '');
    expect(h.canUndo, isFalse);
    expect(h.redo(), 'a');
    expect(h.redo(), 'ab');
    expect(h.canRedo, isFalse);
  });

  test('something new after going back takes the place of what was undone', () {
    final h = History('')
      ..record('a')
      ..undo()
      ..record('b');
    expect(h.canRedo, isFalse);
    expect(h.undo(), '');
  });

  test('typing without a pause is one step', () {
    final h = History('')
      ..record('H', group: 1)
      ..record('He', group: 1)
      ..record('Hey', group: 1)
      ..record('Hey you', group: 2);
    expect(h.undo(), 'Hey');
    expect(h.undo(), '');
  });

  test('something else in between ends the step', () {
    final h = History('')
      ..record('H', group: 1)
      ..record('H+ink')
      ..record('He+ink', group: 1);
    expect(h.undo(), 'H+ink');
    expect(h.undo(), 'H');
  });

  test('typing on after undo does not change what was undone to', () {
    final h = History('')
      ..record('a', group: 1)
      ..record('b')
      ..undo()
      ..record('ac', group: 1);
    expect(h.undo(), 'a');
  });

  test('the same again is not a step', () {
    final h = History('a')..record('a');
    expect(h.canUndo, isFalse);
  });

  test('the oldest steps go when there are very many', () {
    final h = History(0, limit: 50);
    for (var i = 1; i <= 500; i++) {
      h.record(i);
    }
    var steps = 0;
    while (h.canUndo) {
      h.undo();
      steps++;
    }
    expect((steps, h.now), (50, 450));
  });
}

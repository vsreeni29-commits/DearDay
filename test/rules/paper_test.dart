import 'package:dear_day/reflect/rules/paper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Width of the paper', () {
    test('is the same however the tablet is held', () {
      expect(paperWidth(1400, 990, 1, turns: true), 990);
      expect(paperWidth(990, 1400, 1, turns: true), 990);
      expect(paperWidth(2000, 1600, 1, turns: true), 1000);
    });

    test('larger text gets fewer words on a line', () {
      expect(paperWidth(1400, 990, 2, turns: true), 495);
      expect(paperWidth(390, 844, 1, turns: true), 390);
      expect(paperWidth(360, 640, 2, turns: true), 200, reason: 'never so narrow that a long word is cut');
    });

    test('follows the window on Windows', () {
      expect(paperWidth(1440, 900, 1, turns: false), 1000);
      expect(paperWidth(900, 600, 1, turns: false), 750);
    });
  });

  group('How large it is shown', () {
    test('fills the screen both ways', () {
      expect(paperScale(990, 1400, 1), closeTo(1.414, .001));
      expect(paperScale(990, 990, 1), 1);
    });

    test('text never gets tiny, and never huge', () {
      expect(paperScale(990, 390, 1), .75);
      expect(paperScale(390, 1400, 1), 1.6);
      expect(paperScale(195, 390, 2), 2);
    });
  });

  group('How long it is', () {
    test('a new page fits the screen without scrolling', () => expect(paperLines(text: 0, ink: 0, room: 600), 18));
    test('there is always room below the last word', () => expect(paperLines(text: 17, ink: 0, room: 600), 26));
    test('and below the last stroke', () => expect(paperLines(text: 2, ink: 32 * 20.5, room: 600), 30));
    test('even on a tiny screen', () => expect(paperLines(text: 9, ink: 0, room: 40), 12));
  });

  group('Empty lines', () {
    int lines(String t) => '\n'.allMatches(t).length + 1;
    test('fill the page below the words', () {
      expect(fillPage('One\nTwo', 6, lines), 'One\nTwo\n\n\n\n');
      expect(fillPage('', 3, lines), '\n\n');
      expect(fillPage('One\n\n\n\n', 3, lines), 'One\n\n');
      expect(fillPage('One\nTwo\nThree', 2, lines), 'One\nTwo\nThree');
    });

    test('leave a space after the last word alone, so the cursor behind it stays on its line', () {
      expect(fillPage('One ', 3, lines), 'One \n\n');
      expect(fillPage('One \n\n\n\n', 3, lines), 'One \n\n');
      expect(fillPage('One\n  ', 4, lines), 'One\n  \n\n');
    });

    test('are not saved', () {
      expect(written('One\n\nTwo \n\n\n'), 'One\n\nTwo');
      expect(written('\n\n\n'), '');
    });

    test('above and between the words are', () => expect(written('\n\nOne\n\n\nTwo\n'), '\n\nOne\n\n\nTwo'));
  });
}

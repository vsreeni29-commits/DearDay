import 'dart:math';

import 'package:dear_day/reflect/rules/ink.dart';
import 'package:flutter_test/flutter_test.dart';

Spot at(double x, double y, [double p = .5]) => (x: x, y: y, p: p);
var _ids = 0;
String nextId() => 'new-${_ids++}';
Stroke stroke(List<Spot> spots, {double width = 4, int z = 0, int colour = 0}) =>
    Stroke(id: nextId(), z: z, colour: colour, width: width, spots: spots);
Stroke line(double x1, double y1, double x2, double y2, {double step = 4}) {
  final n = max(1, (sqrt(pow(x2 - x1, 2) + pow(y2 - y1, 2)) / step).ceil());
  return stroke([for (var i = 0; i <= n; i++) at(x1 + (x2 - x1) * i / n, y1 + (y2 - y1) * i / n)]);
}

double distance(Spot a, Spot b) => sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2));

/// Every point along a stroke, half a unit apart.
Iterable<Spot> along(Stroke s) sync* {
  if (s.spots.length == 1) yield s.spots.first;
  for (var i = 1; i < s.spots.length; i++) {
    final a = s.spots[i - 1], b = s.spots[i], n = max(1, (distance(a, b) * 2).ceil());
    for (var k = 0; k <= n; k++) {
      yield at(a.x + (b.x - a.x) * k / n, a.y + (b.y - a.y) * k / n);
    }
  }
}

/// How often a closed line goes round a point.
int turns(List<(double, double)> shape, double x, double y) {
  var n = 0;
  for (var i = 0; i < shape.length; i++) {
    final (ax, ay) = shape[i];
    final (bx, by) = shape[(i + 1) % shape.length];
    final side = (bx - ax) * (y - ay) - (x - ax) * (by - ay);
    if (ay <= y && by > y && side > 0) n++;
    if (ay > y && by <= y && side < 0) n--;
  }
  return n;
}

bool inked(Shape s, double x, double y) =>
    s.dots.any((d) => pow(d.x - x, 2) + pow(d.y - y, 2) <= d.r * d.r + 1e-6) || turns(s.body, x, y) != 0;

/// Something like handwriting: a pen that changes direction all the time.
List<Spot> scribble(Random r, int n, {double step = 3}) {
  var x = r.nextDouble() * 900, y = r.nextDouble() * 3000 - 20, way = r.nextDouble() * 2 * pi;
  return [
    for (var i = 0; i < n; i++)
      () {
        way += r.nextInt(12) == 0 ? pi * (r.nextDouble() + .5) : (r.nextDouble() - .5) * .8;
        x += cos(way) * step * (r.nextDouble() + .3);
        y += sin(way) * step * (r.nextDouble() + .3);
        return at(x, y, r.nextDouble());
      }(),
  ];
}

void main() {
  group('Saving points', () {
    test('a stroke comes back as it was, to a tenth of a unit', () {
      final r = Random(1);
      for (var i = 0; i < 300; i++) {
        final spots = scribble(r, 1 + r.nextInt(200), step: r.nextInt(5) == 0 ? 400 : 3), back = unpack(pack(spots));
        expect(back.length, spots.length);
        for (final (k, s) in spots.indexed) {
          expect((back[k].x - s.x).abs(), lessThanOrEqualTo(.0501), reason: 'x of point $k');
          expect((back[k].y - s.y).abs(), lessThanOrEqualTo(.0501), reason: 'y of point $k');
          expect((back[k].p - s.p).abs(), lessThanOrEqualTo(.002), reason: 'pressure of point $k');
        }
      }
    });

    test('saving twice changes nothing more', () {
      final once = pack(scribble(Random(2), 500));
      expect(pack(unpack(once)), once);
    });

    test('handwriting stays small', () => expect(pack(scribble(Random(3), 1000)).length, lessThan(4000)));

    test('a cut off or empty record gives the points that are there', () {
      final all = pack([at(1, 2), at(3, 4), at(5, 6)]);
      expect(unpack(all.sublist(0, all.length - 1)).length, 2);
      expect(unpack(all.sublist(0, 0)), isEmpty);
    });
  });

  group('Points that are kept while writing', () {
    test('the pen resting in one place adds nothing', () {
      final spots = [at(10, 10)];
      addSpot(spots, at(10.2, 10.1));
      expect(spots.length, 1);
      addSpot(spots, at(12, 10));
      expect(spots.length, 2);
    });

    test('pressing harder in one place makes the dot thicker', () {
      final spots = [at(10, 10, .1)];
      addSpot(spots, at(10.1, 10, .8));
      expect(spots.single.p, .8);
    });

    test('what is shown while writing is what is saved', () {
      final spots = <Spot>[];
      for (final s in scribble(Random(4), 300)) {
        addSpot(spots, s);
      }
      final back = unpack(pack(spots));
      for (final (i, s) in spots.indexed) {
        expect(back[i].x, closeTo(s.x, 1e-9));
        expect(back[i].y, closeTo(s.y, 1e-9));
      }
    });
  });

  group('The eraser', () {
    test('takes the middle out of a line and leaves two', () {
      final before = [line(0, 100, 200, 100)];
      final after = rub(before, at(100, 80), at(100, 120), 10, nextId);
      expect(after.length, 2);
      expect(after.first.spots.first.x, 0);
      expect(after.first.spots.last.x, closeTo(90, 1.1));
      expect(after.last.spots.first.x, closeTo(110, 1.1));
      expect(after.last.spots.last.x, 200);
      expect({for (final s in after) s.id}, hasLength(2));
      expect(after.map((s) => s.id), isNot(contains(before.single.id)));
      expect(after.every((s) => s.width == 4 && s.z == 0), isTrue);
    });

    test('a quick stroke with few points is cut in the right place too', () {
      final after = rub(
        [
          stroke([at(0, 0), at(200, 0)]),
        ],
        at(100, -5),
        at(100, 5),
        10,
        nextId,
      );
      expect(after.length, 2);
      expect(after.first.spots.last.x, closeTo(90, 1.1));
      expect(after.last.spots.first.x, closeTo(110, 1.1));
    });

    test('away from any ink it changes nothing at all', () {
      final before = [line(0, 100, 200, 100)];
      expect(identical(rub(before, at(100, 300), at(300, 300), 10, nextId), before), isTrue);
    });

    test('a dot goes when it is touched', () {
      expect(
        rub(
          [
            stroke([at(50, 50)]),
          ],
          at(45, 50),
          at(45, 50),
          10,
          nextId,
        ),
        isEmpty,
      );
      expect(
        rub(
          [
            stroke([at(50, 50)]),
          ],
          at(30, 50),
          at(30, 50),
          10,
          nextId,
        ),
        hasLength(1),
      );
    });

    test('the strokes it does not touch stay the same ones, in the same order', () {
      final a = line(0, 10, 100, 10), b = line(0, 60, 100, 60), c = line(0, 110, 100, 110);
      final after = rub([a, b, c], at(50, 50), at(50, 70), 5, nextId);
      expect(identical(after.first, a), isTrue);
      expect(identical(after.last, c), isTrue);
      expect(after, hasLength(4));
    });

    test('random rubbing takes all ink inside its reach, and none outside', () {
      final r = Random(5);
      for (var i = 0; i < 400; i++) {
        final before = [for (var k = 0; k < 4; k++) stroke(scribble(r, 1 + r.nextInt(60), step: r.nextInt(3) == 0 ? 25 : 3))];
        final near = before[r.nextInt(4)].spots.last, reach = 4 + r.nextDouble() * 20;
        final a = at(near.x + r.nextDouble() * 30 - 15, near.y + r.nextDouble() * 30 - 15), b = at(a.x + r.nextDouble() * 60, a.y + 10);
        final after = rub(before, a, b, reach, nextId);
        double away(Spot s) {
          final dx = b.x - a.x, dy = b.y - a.y, t = (((s.x - a.x) * dx + (s.y - a.y) * dy) / (dx * dx + dy * dy)).clamp(0.0, 1.0);
          return distance(s, at(a.x + dx * t, a.y + dy * t));
        }

        for (final s in after.expand(along)) {
          expect(away(s), greaterThan(reach - .3), reason: 'ink left under the eraser in round $i');
        }
        final left = [for (final s in after) ...along(s)];
        for (final s in before.expand(along)) {
          if (away(s) > reach + 1.5) expect(left.any((o) => distance(o, s) < .8), isTrue, reason: 'ink lost in round $i');
        }
      }
    });
  });

  group('The shape of a stroke', () {
    test('a dot is a round spot, thicker with more pressure', () {
      final light = shapeOf([at(5, 5, 0)], 4), hard = shapeOf([at(5, 5, 1)], 4);
      expect(light.body, isEmpty);
      expect(light.dots.single.r, 1);
      expect(hard.dots.single.r, 3);
    });

    test('a straight line is as wide as the pen', () {
      final s = shapeOf(line(0, 0, 100, 0).spots, 4);
      expect(inked(s, 50, 1.9), isTrue);
      expect(inked(s, 50, -1.9), isTrue);
      expect(inked(s, 50, 2.2), isFalse);
      expect(inked(s, 101.5, 0), isTrue, reason: 'round end');
    });

    test('no gap anywhere, also in loops and sharp corners', () {
      final r = Random(6);
      for (var i = 0; i < 300; i++) {
        final spots = scribble(r, 2 + r.nextInt(80), step: 2), shape = shapeOf(spots, 5);
        for (final (k, s) in spots.indexed) {
          expect(inked(shape, s.x, s.y), isTrue, reason: 'point $k of round $i');
        }
      }
    });

    test('nothing is inked far from the pen', () {
      final r = Random(7);
      for (var i = 0; i < 100; i++) {
        final spots = scribble(r, 40, step: 3), shape = shapeOf(spots, 4);
        for (final (x, y) in shape.body) {
          expect(spots.map((s) => distance(s, at(x, y))).reduce(min), lessThan(3 + 4), reason: 'round $i');
        }
      }
    });
  });

  test('the edges of a stroke count its thickness', () {
    final b = stroke([at(10, 20, 1), at(30, 5, 1)], width: 4).edges;
    expect((b.left, b.top, b.right, b.bottom), (7, 2, 33, 23));
  });
}

import 'dart:math' as math;
import 'dart:typed_data';

/// Where the pen was, in units of the paper, and how hard it pressed, from 0 to 1.
typedef Spot = ({double x, double y, double p});

typedef Edges = ({double left, double top, double right, double bottom});

/// The outline of a stroke, and the round spots that belong to it. Ink is where either of them is.
typedef Shape = ({List<(double, double)> body, List<({double x, double y, double r})> dots});

/// One line of ink, from where the pen touched the paper to where it left it. It never changes.
class Stroke {
  Stroke({required this.id, required this.z, required this.colour, required this.width, required this.spots});
  final String id;

  /// Its place in the pile. Later strokes lie on earlier ones.
  final int z;
  final int colour;
  final double width;
  final List<Spot> spots;

  late final Shape shape = shapeOf(spots, width);

  late final Edges edges = () {
    var l = double.infinity, t = double.infinity, r = double.negativeInfinity, b = double.negativeInfinity;
    for (final s in spots) {
      final w = _radius(width, s.p);
      l = math.min(l, s.x - w);
      t = math.min(t, s.y - w);
      r = math.max(r, s.x + w);
      b = math.max(b, s.y + w);
    }
    return (left: l, top: t, right: r, bottom: b);
  }();
}

/// The edges of a whole drawing. Null without ink.
Edges? edgesOf(Iterable<Stroke> strokes) => strokes.isEmpty
    ? null
    : strokes
          .map((s) => s.edges)
          .reduce(
            (a, b) => (
              left: math.min(a.left, b.left),
              top: math.min(a.top, b.top),
              right: math.max(a.right, b.right),
              bottom: math.max(a.bottom, b.bottom),
            ),
          );

double _radius(double width, double pressure) => width / 2 * (.5 + pressure);
double _far(Spot a, Spot b) => math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

Spot _saved(Spot s) => (x: (s.x * 10).round() / 10, y: (s.y * 10).round() / 10, p: (s.p.clamp(0, 1) * 255).round() / 255);

/// Adds where the pen is now, unless it has hardly moved.
void addSpot(List<Spot> spots, Spot next) {
  final s = _saved(next);
  if (spots.isEmpty || _far(spots.last, s) >= .8) {
    spots.add(s);
  } else if (s.p > spots.last.p) {
    spots.last = (x: spots.last.x, y: spots.last.y, p: s.p);
  }
}

// Saving: each point as the difference from the one before it, in tenths of a unit, then one byte of pressure.

Uint8List pack(List<Spot> spots) {
  final out = BytesBuilder(copy: false);
  void number(int v) {
    var n = v < 0 ? -2 * v - 1 : 2 * v;
    while (n > 127) {
      out.addByte(n % 128 + 128);
      n = n ~/ 128;
    }
    out.addByte(n);
  }

  var x = 0, y = 0;
  for (final s in spots) {
    final nx = (s.x * 10).round(), ny = (s.y * 10).round();
    number(nx - x);
    number(ny - y);
    out.addByte((s.p.clamp(0, 1) * 255).round());
    (x, y) = (nx, ny);
  }
  return out.toBytes();
}

/// Reads as many whole points as there are.
List<Spot> unpack(Uint8List bytes) {
  final spots = <Spot>[];
  var at = 0, x = 0, y = 0;
  int? number() {
    var n = 0, unit = 1;
    while (at < bytes.length) {
      final b = bytes[at++];
      n += b % 128 * unit;
      if (b < 128) return n.isOdd ? -(n + 1) ~/ 2 : n ~/ 2;
      unit *= 128;
    }
    return null;
  }

  while (at < bytes.length) {
    final dx = number(), dy = number();
    if (dx == null || dy == null || at >= bytes.length) break;
    x += dx;
    y += dy;
    spots.add((x: x / 10, y: y / 10, p: bytes[at++] / 255));
  }
  return spots;
}

/// What is left after the eraser went from [a] to [b]. It takes the ink within [reach] and nothing else.
/// Returns the same list when it touched nothing.
List<Stroke> rub(List<Stroke> strokes, Spot a, Spot b, double reach, String Function() newId) {
  final dx = b.x - a.x, dy = b.y - a.y, length2 = dx * dx + dy * dy;
  bool under(double x, double y) {
    final t = length2 == 0 ? 0.0 : (((x - a.x) * dx + (y - a.y) * dy) / length2).clamp(0.0, 1.0);
    final ox = x - a.x - dx * t, oy = y - a.y - dy * t;
    return ox * ox + oy * oy <= reach * reach;
  }

  final left = math.min(a.x, b.x) - reach, right = math.max(a.x, b.x) + reach;
  final top = math.min(a.y, b.y) - reach, bottom = math.max(a.y, b.y) + reach;
  List<Stroke>? after;
  for (final (i, s) in strokes.indexed) {
    final e = s.edges;
    final pieces = e.left > right || e.right < left || e.top > bottom || e.bottom < top ? null : _cut(s.spots, under);
    if (pieces == null) {
      after?.add(s);
      continue;
    }
    after ??= strokes.sublist(0, i);
    for (final p in pieces) {
      after.add(Stroke(id: newId(), z: s.z, colour: s.colour, width: s.width, spots: p));
    }
  }
  return after ?? strokes;
}

/// The pieces of a line that are not under the eraser, or null when none of it is.
List<List<Spot>>? _cut(List<Spot> spots, bool Function(double x, double y) under) {
  final pieces = <List<Spot>>[];
  var touched = under(spots.first.x, spots.first.y);
  var piece = touched ? <Spot>[] : [spots.first];
  void end() {
    // Less than a unit is only the rest of the cut.
    if (piece.length > 1 && _far(piece.first, piece.last) + (piece.length - 2) >= 1) pieces.add(piece);
    piece = [];
  }

  for (var i = 1; i < spots.length; i++) {
    final from = spots[i - 1], to = spots[i], steps = math.max(1, (_far(from, to) * 4).ceil());
    Spot? last;
    for (var k = 1; k <= steps; k++) {
      final t = k / steps;
      final s = k == steps
          ? to
          : _saved((x: from.x + (to.x - from.x) * t, y: from.y + (to.y - from.y) * t, p: from.p + (to.p - from.p) * t));
      if (under(s.x, s.y)) {
        touched = true;
        if (last != null) piece.add(last);
        end();
        last = null;
      } else if (k == steps || piece.isEmpty) {
        piece.add(s);
        last = null;
      } else {
        last = s;
      }
    }
  }
  if (!touched) return null;
  end();
  return pieces;
}

/// Rounds the corners between points that are far apart, so quick writing looks smooth.
List<Spot> _smooth(List<Spot> spots) {
  if (spots.length < 3) return spots;
  Spot middle(Spot a, Spot b) => (x: (a.x + b.x) / 2, y: (a.y + b.y) / 2, p: (a.p + b.p) / 2);
  final out = [spots.first];
  for (var i = 1; i < spots.length - 1; i++) {
    final a = i == 1 ? spots.first : middle(spots[i - 1], spots[i]), c = spots[i];
    final b = i == spots.length - 2 ? spots.last : middle(spots[i], spots[i + 1]);
    final steps = ((_far(a, c) + _far(c, b)) / 2.5).ceil().clamp(1, 24);
    for (var k = 1; k <= steps; k++) {
      final t = k / steps, u = 1 - t;
      out.add((
        x: u * u * a.x + 2 * u * t * c.x + t * t * b.x,
        y: u * u * a.y + 2 * u * t * c.y + t * t * b.y,
        p: u * u * a.p + 2 * u * t * c.p + t * t * b.p,
      ));
    }
  }
  return out;
}

/// The outline of a stroke. Its ends and sharp corners are round spots of their own.
Shape shapeOf(List<Spot> raw, double width) {
  final spots = <Spot>[];
  for (final s in _smooth(raw)) {
    if (spots.isEmpty || _far(spots.last, s) > .05) spots.add(s);
  }
  ({double x, double y, double r}) dot(Spot s) => (x: s.x, y: s.y, r: _radius(width, s.p));
  if (spots.length == 1) {
    return (body: const [], dots: [dot(spots.first)]);
  }
  final left = <(double, double)>[], right = <(double, double)>[], dots = [dot(spots.first), dot(spots.last)];
  var before = 0.0;
  for (var i = 0; i < spots.length; i++) {
    final a = spots[math.max(0, i - 1)], b = spots[math.min(spots.length - 1, i + 1)], s = spots[i], r = _radius(width, s.p);
    if (i < spots.length - 1) {
      final way = math.atan2(b.y - s.y, b.x - s.x);
      if (i > 0 && math.cos(way - before) < .9) {
        dots.add(dot(s));
        // Both directions count at a sharp corner, so the outline does not get thin there.
        for (final w in [before, way]) {
          left.add((s.x - math.sin(w) * r, s.y + math.cos(w) * r));
          right.add((s.x + math.sin(w) * r, s.y - math.cos(w) * r));
        }
        before = way;
        continue;
      }
      before = way;
    }
    final far = _far(a, b), way = far < .01 ? before : math.atan2(b.y - a.y, b.x - a.x);
    left.add((s.x - math.sin(way) * r, s.y + math.cos(way) * r));
    right.add((s.x + math.sin(way) * r, s.y - math.cos(way) * r));
  }
  return (body: [...left, ...right.reversed], dots: dots);
}

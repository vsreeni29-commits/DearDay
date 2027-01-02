/// Tells two quick taps of a finger on one spot from a hand that rests on the paper or brushes it.
class TwoTaps {
  static const longest = Duration(milliseconds: 300), pause = Duration(milliseconds: 350);
  static const near = 24.0;

  final _down = <int, ({Duration at, double x, double y})>{};
  ({Duration at, double x, double y})? _first;

  /// Whether the touch that is going on can still be a tap.
  bool _tap = false;

  void down(int pointer, Duration at, double x, double y) {
    _tap = _down.isEmpty;
    _down[pointer] = (at: at, x: x, y: y);
    final first = _first;
    if (!_tap || (first != null && (at - first.at > pause || _far(first, x, y)))) _first = null;
  }

  void move(int pointer, double x, double y) {
    final from = _down[pointer];
    if (from != null && _far(from, x, y)) _tap = false;
  }

  /// Whether this was the second of two taps.
  bool up(int pointer, Duration at, double x, double y) {
    move(pointer, x, y);
    final from = _down.remove(pointer);
    if (from == null || !_tap || at - from.at > longest) {
      _first = null;
      return false;
    }
    final second = _first != null;
    _first = second ? null : (at: at, x: from.x, y: from.y);
    return second;
  }

  void cancel(int pointer) {
    _down.remove(pointer);
    _tap = false;
    _first = null;
  }

  static bool _far(({Duration at, double x, double y}) a, double x, double y) =>
      (a.x - x) * (a.x - x) + (a.y - y) * (a.y - y) > near * near;
}

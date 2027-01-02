/// Every state the page was in, to go back and forward.
class History<T> {
  History(T start, {this.limit = 300}) : _all = [start];
  final int limit;
  final List<T> _all;
  int _at = 0;
  Object? _group;

  T get now => _all[_at];
  bool get canUndo => _at > 0;
  bool get canRedo => _at < _all.length - 1;

  /// Changes that follow each other with the same [group] count as one step.
  void record(T state, {Object? group}) {
    if (state == now) return;
    _all.removeRange(_at + 1, _all.length);
    if (group != null && group == _group) {
      _all[_at] = state;
      return;
    }
    _group = group;
    _all.add(state);
    if (_all.length > limit + 1) _all.removeAt(0);
    _at = _all.length - 1;
  }

  T undo() => _go(-1);
  T redo() => _go(1);

  T _go(int by) {
    _group = null;
    _at = (_at + by).clamp(0, _all.length - 1);
    return now;
  }
}

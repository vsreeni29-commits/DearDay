import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/db/database.dart' show newId;
import 'rules/history.dart';
import 'rules/ink.dart';
import 'rules/paper.dart';
import 'rules/reflection.dart';
import 'rules/span.dart';

/// Everything on the page that can be undone.
typedef Content = ({String text, List<Stroke> strokes, String? mood, List<String> reactions});

/// The page while it is being written. It saves itself.
class PageModel extends ChangeNotifier {
  PageModel(Reflection r, {required this.save, required this.remove, this.onProblem})
    : _of = r,
      _history = History((text: r.text, strokes: r.strokes, mood: r.mood, reactions: r.reactions));

  static const saveAfter = Duration(milliseconds: 600), typingPause = Duration(milliseconds: 1200), wristTime = Duration(milliseconds: 700);

  final Future<void> Function(Reflection r) save;
  final Future<void> Function(String id) remove;

  /// Told when saving did not work. The page keeps what is on it and tries again after the next change.
  final void Function(Object error)? onProblem;

  Reflection _of;
  final History<Content> _history;
  Timer? _saveSoon, _typing;
  int _typed = 0;
  bool _changed = false, _closed = false, _deleted = false, _failed = false;
  Future<void> _saving = Future.value();

  /// Lines of ink from a finger that may turn out to be a wrist.
  final _fingerMarks = <String, Timer>{};

  Content get now => _history.now;
  Span get span => _of.span;
  double get paper => _of.paper;

  /// Whether the last try to save did not work, so leaving would lose something.
  bool get failed => _failed;
  bool get canUndo => _history.canUndo;
  bool get canRedo => _history.canRedo;
  Reflection get reflection => _of.copyWith(text: now.text, strokes: now.strokes, mood: now.mood, reactions: now.reactions);

  /// Fits the paper to the screen. Paper with ink on it keeps its width.
  void fitPaper(double width) {
    if (now.strokes.isEmpty && !canUndo && !canRedo) _of = _of.copyWith(paper: width);
  }

  set span(Span span) {
    if (span == _of.span) return;
    _of = _of.copyWith(span: span);
    _touch();
  }

  void type(String text) {
    final words = written(text);
    if (words == now.text) return;
    _typing?.cancel();
    _typing = Timer(typingPause, () => _typed++);
    _set((text: words, strokes: now.strokes, mood: now.mood, reactions: now.reactions), group: ('typing', _typed));
  }

  void draw(List<Spot> spots, {required int colour, required double width, bool finger = false}) {
    if (spots.isEmpty) return;
    final id = newId();
    if (finger) _fingerMarks[id] = Timer(wristTime, () => _fingerMarks.remove(id));
    _ink([
      ...now.strokes,
      Stroke(id: id, z: (now.strokes.lastOrNull?.z ?? -1) + 1, colour: colour, width: width, spots: List.unmodifiable(spots)),
    ]);
  }

  /// Rubs from [a] to [b]. Everything with the same [stroke] is undone at once.
  void rubOut(Spot a, Spot b, double reach, {required Object stroke}) {
    final left = rub(now.strokes, a, b, reach, newId);
    if (!identical(left, now.strokes)) _ink(left, group: ('rubbing', stroke));
  }

  /// What a finger drew just before the pen came was a wrist.
  void penArrived() {
    if (_fingerMarks.isEmpty) return;
    final wrist = {..._fingerMarks.keys};
    for (final t in _fingerMarks.values) {
      t.cancel();
    }
    _fingerMarks.clear();
    _ink([
      for (final s in now.strokes)
        if (!wrist.contains(s.id)) s,
    ]);
  }

  void setMood(String? mood) => _set((text: now.text, strokes: now.strokes, mood: mood, reactions: now.reactions));
  void react(String emoji) => _set((text: now.text, strokes: now.strokes, mood: now.mood, reactions: [...now.reactions, emoji]));
  void unreact(int index) => _set((text: now.text, strokes: now.strokes, mood: now.mood, reactions: [...now.reactions]..removeAt(index)));

  void undo() => _go(_history.undo);
  void redo() => _go(_history.redo);

  void _go(Content Function() step) {
    step();
    _touch();
  }

  void _ink(List<Stroke> strokes, {Object? group}) =>
      _set((text: now.text, strokes: strokes, mood: now.mood, reactions: now.reactions), group: group);

  void _set(Content content, {Object? group}) {
    if (content == now) return;
    _history.record(content, group: group);
    _touch();
  }

  void _touch() {
    _changed = true;
    _saveSoon?.cancel();
    _saveSoon = Timer(saveAfter, saveNow);
    if (!_closed) notifyListeners();
  }

  /// Saves what has changed, after whatever is being saved already.
  Future<void> saveNow() {
    _saveSoon?.cancel();
    if (!_changed || _deleted) return _saving;
    _changed = false;
    final r = reflection;
    return _saving = _saving.then((_) async {
      try {
        await (r.isEmpty ? remove(r.id) : save(r));
        _setFailed(false);
      } catch (e) {
        _changed = true;
        _setFailed(true);
        onProblem?.call(e);
      }
    });
  }

  void _setFailed(bool failed) {
    if (failed == _failed) return;
    _failed = failed;
    if (!_closed) notifyListeners();
  }

  Future<void> delete() {
    _deleted = true;
    _saveSoon?.cancel();
    return _saving = _saving.then((_) => remove(_of.id));
  }

  @override
  void dispose() {
    _closed = true;
    saveNow();
    _typing?.cancel();
    for (final t in _fingerMarks.values) {
      t.cancel();
    }
    super.dispose();
  }
}

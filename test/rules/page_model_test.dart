import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/reflect/page_model.dart';
import 'package:dear_day/reflect/rules/ink.dart';
import 'package:dear_day/reflect/rules/reflection.dart';
import 'package:dear_day/reflect/rules/span.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

Spot at(double x, double y) => (x: x, y: y, p: .5);
final line = [for (var i = 0; i <= 20; i++) at(i * 10, 50)];
const empty = Reflection(id: 'r', day: Day(20000), span: Span(600, 660));

void main() {
  late List<Reflection> saved;
  late List<String> removed;
  late List<Object> problems;
  var broken = false;
  setUp(() {
    (saved, removed, problems) = ([], [], []);
    broken = false;
  });

  PageModel open([Reflection r = empty]) => PageModel(
    r,
    save: (r) async => broken ? throw StateError('disk full') : saved.add(r),
    remove: (id) async => removed.add(id),
    onProblem: problems.add,
  );

  test(
    'saves soon after the last change, once',
    () => fakeAsync((time) {
      final page = open()
        ..type('One')
        ..setMood('😊');
      time.elapse(const Duration(milliseconds: 500));
      page.type('One two');
      time.elapse(const Duration(milliseconds: 500));
      expect(saved, isEmpty);
      time.elapse(const Duration(milliseconds: 150));
      expect((saved.single.text, saved.single.mood), ('One two', '😊'));
      time.elapse(const Duration(minutes: 5));
      expect(saved, hasLength(1), reason: 'nothing runs while nobody writes');
    }),
  );

  test(
    'leaving the page saves at once',
    () => fakeAsync((time) {
      open()
        ..type('One')
        ..dispose();
      time.flushMicrotasks();
      expect(saved.single.text, 'One');
      expect(time.pendingTimers, isEmpty);
    }),
  );

  test(
    'opening and leaving without writing saves nothing',
    () => fakeAsync((time) {
      open()
        ..fitPaper(990)
        ..type('\n\n  \n')
        ..dispose();
      time.flushMicrotasks();
      expect([...saved, ...removed], isEmpty);
    }),
  );

  test(
    'a page that was emptied is not kept',
    () => fakeAsync((time) {
      final page = open()..type('One');
      time.elapse(const Duration(seconds: 1));
      page
        ..type('')
        ..dispose();
      time.flushMicrotasks();
      expect(removed, ['r']);
    }),
  );

  test(
    'when saving fails it says so and tries again with the next change',
    () => fakeAsync((time) {
      final page = open()..type('One');
      broken = true;
      time.elapse(const Duration(seconds: 1));
      expect(problems, hasLength(1));
      broken = false;
      page.type('One two');
      time.elapse(const Duration(seconds: 1));
      expect(saved.single.text, 'One two');
    }),
  );

  test(
    'a deleted page does not come back',
    () => fakeAsync((time) {
      open()
        ..type('One')
        ..delete()
        ..dispose();
      time.elapse(const Duration(seconds: 2));
      expect(saved, isEmpty);
      expect(removed, ['r']);
    }),
  );

  test(
    'undo goes back through words, ink, rubbing, mood and reactions',
    () => fakeAsync((time) {
      final page = open()..type('One');
      time.elapse(const Duration(seconds: 2));
      page
        ..type('One two')
        ..draw(line, colour: 1, width: 3)
        ..setMood('😊')
        ..react('💪')
        ..react('🌿')
        ..unreact(0);
      for (var x = 40.0; x < 140; x += 20) {
        page.rubOut(at(x, 50), at(x + 20, 50), 8, stroke: 'first');
      }
      expect(page.now.strokes, hasLength(2));
      expect(page.now.reactions, ['🌿']);
      page.undo();
      expect(page.now.strokes.single.spots, line, reason: 'one stroke of the eraser is one step');
      page.undo();
      expect(page.now.reactions, ['💪', '🌿']);
      page
        ..undo()
        ..undo()
        ..undo();
      expect((page.now.mood, page.now.reactions.length, page.now.strokes.length), (null, 0, 1));
      page.undo();
      expect((page.now.strokes.length, page.now.text), (0, 'One two'));
      page.undo();
      expect(page.now.text, 'One');
      while (page.canRedo) {
        page.redo();
      }
      expect((page.now.strokes.length, page.now.reactions.join(), page.now.mood), (2, '🌿', '😊'));
      page.dispose();
    }),
  );

  test(
    'later ink lies on top, also after rubbing',
    () => fakeAsync((time) {
      final page = open()
        ..draw(line, colour: 1, width: 3)
        ..draw(line, colour: 2, width: 3)
        ..rubOut(at(100, 50), at(100, 50), 5, stroke: 1)
        ..draw(line, colour: 3, width: 3);
      expect([for (final s in page.now.strokes) (s.z, s.colour)], [(0, 1), (0, 1), (1, 2), (1, 2), (2, 3)]);
      page.dispose();
    }),
  );

  test(
    'a wrist that lands just before the pen leaves nothing',
    () => fakeAsync((time) {
      final page = open()..draw(line, colour: 0, width: 3, finger: true);
      time.elapse(const Duration(milliseconds: 900));
      page.draw(line, colour: 0, width: 3, finger: true);
      time.elapse(const Duration(milliseconds: 300));
      page.penArrived();
      expect(page.now.strokes, hasLength(1), reason: 'the older line was meant');
      time.elapse(const Duration(seconds: 1));
      page.penArrived();
      expect(page.now.strokes, hasLength(1));
      page.dispose();
    }),
  );

  test('the paper keeps its width as soon as there is ink', () {
    final page = open()
      ..fitPaper(990)
      ..fitPaper(390)
      ..draw(line, colour: 0, width: 3)
      ..fitPaper(990);
    expect(page.paper, 390);
    page
      ..undo()
      ..fitPaper(990);
    expect(page.paper, 390, reason: 'redo could bring the ink back');
    page.dispose();
  });
}

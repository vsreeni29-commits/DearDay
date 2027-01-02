import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/pen.dart';
import '../rules/taps.dart';

/// Keeps the hand off the words. Once a pen is in use, a touch of the hand does not reach [child] any more:
/// it cannot move the cursor, choose words or raise the keyboard. Two quick taps on one spot are meant.
///
/// Android shows the pen to the keyboard app only, from the first stroke until the writing ends. The page
/// then cannot see that someone is writing, but the hand still arrives here.
class HandsOff extends SingleChildRenderObjectWidget {
  const HandsOff({super.key, required this.wanted, required this.writing, required this.onTwoTaps, required super.child});

  final ValueGetter<bool> wanted;

  /// Whether something is being written just now. The hand does not move the page either then.
  final ValueGetter<bool> writing;

  /// Where on the screen a finger tapped twice.
  final ValueChanged<Offset> onTwoTaps;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHandsOff(this);

  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) => (renderObject as _RenderHandsOff).widget = this;
}

class _Hand extends BoxHitTestEntry {
  _Hand(super.target, super.localPosition);
}

class _RenderHandsOff extends RenderProxyBox {
  _RenderHandsOff(this.widget);
  HandsOff widget;

  final _taps = TwoTaps();

  /// Wins against moving the page.
  final _hold = EagerGestureRecognizer();

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!PenFirst.byHand || !widget.wanted() || !size.contains(position)) return super.hitTest(result, position: position);
    result.add(_Hand(this, position));
    return true;
  }

  @override
  void handleEvent(PointerEvent event, covariant BoxHitTestEntry entry) {
    if (entry is! _Hand) return;
    final Offset(:dx, :dy) = event.position;
    switch (event) {
      case PointerDownEvent():
        if (widget.writing()) _hold.addPointer(event);
        _taps.down(event.pointer, event.timeStamp, dx, dy);
      case PointerMoveEvent():
        _taps.move(event.pointer, dx, dy);
      case PointerUpEvent():
        if (_taps.up(event.pointer, event.timeStamp, dx, dy)) widget.onTwoTaps(event.position);
      case PointerCancelEvent():
        _taps.cancel(event.pointer);
      default:
    }
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }
}

/// The handles of chosen words, without the one under the cursor while [hidden]. That one lies just where
/// the hand rests, and dragging it moves the cursor.
// The other class still builds an older menu for copying. Flutter's own field uses this one too.
// ignore: deprecated_member_use
class HandlesOfWords extends MaterialTextSelectionHandleControls {
  HandlesOfWords({required this.hidden});
  final ValueGetter<bool> hidden;

  @override
  Size getHandleSize(double textLineHeight) => hidden() ? Size.zero : super.getHandleSize(textLineHeight);

  @override
  Widget buildHandle(BuildContext context, TextSelectionHandleType type, double textHeight, [VoidCallback? onTap]) =>
      hidden() ? const SizedBox.shrink() : super.buildHandle(context, type, textHeight, onTap);
}

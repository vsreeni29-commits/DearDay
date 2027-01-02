import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DelayedMultiDragGestureRecognizer, MultiDragGestureRecognizer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/day_time.dart';
import '../theme/sky.dart';
import 'state.dart';

/// The [style] for [text] in a place that is [room] wide. A word that would be cut in two makes it smaller,
/// down to half.
TextStyle wholeWords(BuildContext context, String text, TextStyle style, double room) {
  final measured = TextPainter(
    text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final longest = measured.minIntrinsicWidth + 1;
  measured.dispose();
  return longest <= room ? style : style.copyWith(fontSize: style.fontSize! * math.max(room / longest * .98, .5));
}

/// A few views to choose from, such as Day, Week and Month.
class ViewSwitch<T extends Enum> extends StatelessWidget {
  const ViewSwitch({super.key, required this.sky, required this.views, required this.view, required this.onChanged, this.background});
  final Sky sky;
  final Map<T, String> views;
  final T view;
  final ValueChanged<T> onChanged;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      // Larger would not fit beside the two round buttons on a phone.
      maxScaleFactor: MediaQuery.sizeOf(context).width >= 900 ? 1.4 : 1.1,
      child: Material(
        color: background ?? sky.deep,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final MapEntry(key: v, value: label) in views.entries)
              Semantics(
                selected: v == view,
                button: true,
                child: InkWell(
                  key: ValueKey('view-${v.name}'),
                  onTap: () => onChanged(v),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: v == view ? sky.gold : null, borderRadius: BorderRadius.circular(24)),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      style: anek(17, weight: v == view ? 700 : 550, color: v == view ? sky.goldInk : Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A round button that stays readable on any sky.
class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.icon, required this.label, required this.onTap, required this.sky, this.background});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Sky sky;
  final Color? background;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: label,
    icon: Icon(icon, size: 24),
    style: IconButton.styleFrom(backgroundColor: background ?? sky.deep, foregroundColor: Colors.white, minimumSize: const Size(48, 48)),
  );
}

/// A pill with an icon, such as "Add".
class PillButton extends StatelessWidget {
  const PillButton({super.key, required this.label, required this.icon, required this.onTap, required this.fill, required this.ink});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color fill, ink;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onTap,
    icon: Icon(icon, size: 24),
    label: Text(label, softWrap: false),
    style: FilledButton.styleFrom(
      backgroundColor: fill,
      foregroundColor: ink,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.fromLTRB(14, 8, 20, 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
  );
}

/// Monday to Sunday, sitting on the front hill. Swipe for other weeks.
class WeekStrip extends ConsumerWidget {
  const WeekStrip({super.key, required this.sky});
  final Sky sky;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(shownDay), today = ref.watch(todayProvider);
    void move(int days) => ref.read(placeProvider.notifier).goTo(day.add(days));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() > 200) move(v < 0 ? 7 : -7);
      },
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Row(children: [for (var i = 0; i < 7; i++) Expanded(child: _day(context, ref, day.monday.add(i), day, today))]),
      ),
    );
  }

  Widget _day(BuildContext context, WidgetRef ref, Day d, Day shown, Day today) {
    final on = d == shown;
    final ink = on ? sky.goldInk : Colors.white;
    return Semantics(
      button: true,
      selected: on,
      label: '${d.weekdayName} ${d.label}${d == today ? ', today' : ''}',
      excludeSemantics: true,
      onTap: () => ref.read(placeProvider.notifier).goTo(d),
      child: InkWell(
        key: ValueKey('strip-${d.number}'),
        borderRadius: BorderRadius.circular(16),
        onTap: () => ref.read(placeProvider.notifier).goTo(d),
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: on ? sky.gold : null,
            borderRadius: BorderRadius.circular(16),
            border: d == today && !on ? Border.all(color: sky.gold, width: 2) : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(d.weekdayName[0], style: anek(15, weight: 600, color: ink)),
                const SizedBox(height: 2),
                Text('${d.dayOfMonth}', style: anek(19, weight: 700, color: ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The round tick beside an activity. Ticking it sends out a small burst of sun rays.
class TickButton extends StatefulWidget {
  const TickButton({
    super.key,
    required this.name,
    required this.done,
    required this.ring,
    required this.fill,
    required this.ink,
    required this.onTap,
  });
  final String name;
  final bool done;
  final Color ring, fill, ink;
  final VoidCallback onTap;

  @override
  State<TickButton> createState() => _TickButtonState();
}

class _TickButtonState extends State<TickButton> with SingleTickerProviderStateMixin {
  late final _burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 420), value: 1);

  @override
  void didUpdateWidget(TickButton old) {
    super.didUpdateWidget(old);
    if (widget.done && !old.done && old.name == widget.name && !MediaQuery.disableAnimationsOf(context)) _burst.forward(from: 0);
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    checked: widget.done,
    label: widget.done ? '${widget.name}, done' : 'Mark ${widget.name} done',
    excludeSemantics: true,
    onTap: widget.onTap,
    child: InkResponse(
      onTap: widget.onTap,
      radius: 28,
      child: SizedBox.square(
        dimension: 48,
        child: AnimatedBuilder(
          animation: _burst,
          builder: (_, _) => CustomPaint(painter: _TickPainter(widget, _burst.value)),
        ),
      ),
    ),
  );
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.w, this.t);
  final TickButton w;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (!w.done) {
      canvas.drawCircle(
        c,
        20.75,
        line
          ..color = w.ring
          ..strokeWidth = 2.5,
      );
      return;
    }
    if (t < 1) {
      line
        ..color = w.fill.withValues(alpha: 1 - t)
        ..strokeWidth = 3;
      for (var i = 0; i < 10; i++) {
        final d = Offset.fromDirection(i * math.pi / 5);
        canvas.drawLine(c + d * (24 + 8 * t), c + d * (24 + 16 * t), line);
      }
    }
    canvas.drawCircle(c, 22 * (.7 + .3 * Curves.easeOutBack.transform(t)), Paint()..color = w.fill);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 7, c.dy + .5)
        ..lineTo(c.dx - 2.5, c.dy + 5)
        ..lineTo(c.dx + 7, c.dy - 4.5),
      line
        ..color = w.ink
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.t != t || old.w.done != w.done || old.w.fill != w.fill || old.w.ring != w.ring;
}

/// Where to go on after a question. The page behind it is built anew when the tablet is turned or the keyboard opens,
/// and what was pressed is gone then. With its own context the answer would be lost.
BuildContext lasting(BuildContext context) => Navigator.of(context).context;

/// Puts the last message away. It would lie over the Save button of a form that opens right after it.
void _quiet(BuildContext context) => ScaffoldMessenger.of(context).hideCurrentSnackBar();

/// Opens [page] over the whole phone, or as a window in the middle of a wide screen.
Future<T?> openPanel<T>(BuildContext context, Widget page) {
  _quiet(context);
  return isWide(context)
      ? showDialog<T>(
          context: context,
          builder: (context) => Dialog(
            clipBehavior: Clip.antiAlias,
            // On a tablet held sideways the keyboard leaves little room.
            insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: MediaQuery.viewInsetsOf(context).bottom > 0 ? 8 : 24),
            // It has to move with the keyboard. When it follows later, the field being typed in ends up behind the keyboard.
            insetAnimationDuration: Duration.zero,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 580, maxHeight: 780), child: page),
          ),
        )
      : Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));
}

/// Shows details that fit in a small window, or on a sheet that slides up on a phone.
Future<void> openSheet(BuildContext context, Widget page) {
  _quiet(context);
  return isWide(context)
      ? showDialog(
          context: context,
          builder: (context) => Dialog(
            clipBehavior: Clip.antiAlias,
            insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: MediaQuery.viewInsetsOf(context).bottom > 0 ? 8 : 24),
            insetAnimationDuration: Duration.zero,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: page),
          ),
        )
      : showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (context) => Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
            child: page,
          ),
        );
}

/// The frame for everything opened with [openPanel].
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.title,
    required this.children,
    this.action,
    this.onAction,
    this.trailing,
    this.problem,
    this.fixed,
    this.actionKey,
  });
  final String title;

  /// Stays where it is while the rest scrolls below it.
  final Widget? fixed;

  /// Stands above the main button.
  final String? problem;
  final List<Widget> children;

  /// The main button at the bottom. It is greyed out without [onAction].
  final String? action;
  final Key? actionKey;
  final VoidCallback? onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    // On narrow phones seven day buttons only fit side by side with a thinner margin.
    final side = MediaQuery.sizeOf(context).width < 380 ? 12.0 : 20.0;
    final theme = Theme.of(context);
    // The home page lifts its messages above the row at its bottom. Here is no such row, and higher up they would lie on what is pressed.
    return Theme(
      data: theme.copyWith(snackBarTheme: theme.snackBarTheme.copyWith(insetPadding: const EdgeInsets.fromLTRB(15, 5, 15, 10))),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded, size: 28),
                      tooltip: 'Close',
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) => Semantics(
                          header: true,
                          child: Text(title, style: wholeWords(context, title, Theme.of(context).textTheme.headlineSmall!, box.maxWidth)),
                        ),
                      ),
                    ),
                    ?trailing,
                  ],
                ),
              ),
              if (fixed case final top?) Padding(padding: EdgeInsets.fromLTRB(side, 8, side, 8), child: top),
              Expanded(
                // Everything is there from the start, so a form can lead to a field that is out of sight.
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(side, 8, side, 28),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                ),
              ),
              if (problem case final words?)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(side, 8, side, 0),
                    child: Text(words, style: anek(18, weight: 650, color: Theme.of(context).colorScheme.error)),
                  ),
                ),
              if (action != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(side, 8, side, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(key: actionKey, onPressed: onAction, child: Text(action!)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A heading above a group of fields.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Semantics(header: true, child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
  );
}

/// One choice out of several, as pills that wrap.
class Pills<T> extends StatelessWidget {
  const Pills({super.key, required this.options, required this.value, required this.onChanged});
  final Map<T, String> options;
  final T? value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final MapEntry(key: option, value: label) in options.entries)
        PillChoice(label: label, selected: option == value, onTap: () => onChanged(option)),
    ],
  );
}

class PillChoice extends StatelessWidget {
  const PillChoice({super.key, required this.label, required this.selected, required this.onTap, this.semanticLabel, this.emoji});

  /// Stands before the label. It is not read out.
  final String? emoji;
  final String label;
  final String? semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      onTap: semanticLabel == null ? null : onTap,
      child: Material(
        color: selected ? s.gold : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: selected ? s.gold : s.soft, width: 2),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (emoji case final e?) ...[ExcludeSemantics(child: Text(e, style: anek(17))), const SizedBox(width: 6)],
                    Flexible(
                      child: Text(
                        label,
                        style: anek(17, weight: selected ? 700 : 550, color: selected ? s.goldInk : s.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A field that opens something when pressed, such as a date.
class FieldButton extends StatelessWidget {
  const FieldButton({super.key, required this.label, required this.value, required this.onTap, this.icon});
  final String label, value;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Material(
      color: Theme.of(context).inputDecorationTheme.fillColor,
      borderRadius: BorderRadius.circular(20),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: anek(15, color: s.soft)),
                      Text(value, style: anek(20, weight: 650, color: s.ink)),
                    ],
                  ),
                ),
                if (icon != null) Icon(icon, color: s.soft),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A question with clear answers. Returns null when it is closed without one.
Future<T?> askChoice<T>(BuildContext context, {required String title, required String body, required Map<T, String> answers}) =>
    showDialog<T>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(body),
            const SizedBox(height: 18),
            for (final MapEntry(:key, :value) in answers.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, key),
                  child: Text(value, textAlign: TextAlign.center),
                ),
              ),
            OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ],
        ),
      ),
    );

/// What a form says when its change is not stored. It stays open, so nothing has to be entered again.
const notStored = 'That could not be saved. Try again.';

/// Does [work] and tells whether it is stored.
Future<bool> stored(Future<void> Function() work) async {
  try {
    await work();
    return true;
  } catch (e) {
    debugPrint('Not saved: $e');
    return false;
  }
}

/// A short message near the bottom. With [undo] it can be taken back while it shows.
void say(BuildContext context, String message, {VoidCallback? undo}) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(message),
      persist: false,
      duration: Duration(seconds: undo == null ? 4 : 8),
      action: undo == null ? null : _Undo(undo),
    ),
  );

/// The button of a message, with room around its word also when text is large. Flutter's own has none above and below it.
class _Undo extends SnackBarAction {
  const _Undo(VoidCallback undo) : super(label: 'Undo', onPressed: undo);
  @override
  State<SnackBarAction> createState() => _UndoState();
}

class _UndoState extends State<SnackBarAction> {
  bool _pressed = false;

  void _press() {
    setState(() => _pressed = true);
    widget.onPressed();
    ScaffoldMessenger.of(context).hideCurrentSnackBar(reason: SnackBarClosedReason.action);
  }

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: _pressed ? null : _press,
    style: ButtonStyle(
      foregroundColor: WidgetStatePropertyAll(Theme.of(context).snackBarTheme.actionTextColor),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
    ),
    child: Text(widget.label),
  );
}

/// Puts the keyboard away for good before a day, a time or a month is chosen. Otherwise it would come back afterwards and lie over
/// the rest of the form. What was chosen with the keys of a computer keeps its place.
void endTyping() {
  final focus = FocusManager.instance.primaryFocus;
  if (focus?.context?.findAncestorStateOfType<EditableTextState>() != null) focus!.unfocus();
}

Future<int?> pickTime(BuildContext context, int minute, {String? help}) async {
  endTyping();
  final m = minute % minutesInDay;
  final t = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
    helpText: help,
  );
  return t == null ? null : t.hour * 60 + t.minute;
}

Future<Day?> pickDay(BuildContext context, Day day, {Day? first, Day? last}) async {
  endTyping();
  final from = first ?? day.add(-3650), to = last ?? day.add(3650);
  final shown = day < from
      ? from
      : day > to
      ? to
      : day;
  final d = await showDatePicker(context: context, initialDate: shown.date, firstDate: from.date, lastDate: to.date);
  return d == null ? null : Day.of(d);
}

/// How long to press before something is lifted. Flutter waits 0.5 seconds, but Android 16 already calls 0.4 a long press.
/// Someone who then moves on would scroll the page instead.
const longPress = Duration(milliseconds: 400);

/// Two fields beside each other, or below each other when the text is large.
class Pair extends StatelessWidget {
  const Pair(this.a, this.b, {super.key});
  final Widget a, b;
  @override
  Widget build(BuildContext context) => MediaQuery.textScalerOf(context).scale(16) > 22
      ? Column(children: [a, const SizedBox(height: 10), b])
      : Row(
          children: [
            Expanded(child: a),
            const SizedBox(width: 10),
            Expanded(child: b),
          ],
        );
}

/// Words with a number at their end. When the longest word has no room beside the number, the number stands below.
class WordsAndNumber extends StatelessWidget {
  const WordsAndNumber({super.key, required this.words, required this.number, this.between = 10});
  final Text words, number;

  /// The least room between the two.
  final double between;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      double width(Text text, double Function(TextPainter p) of) {
        final painter = TextPainter(
          text: TextSpan(style: DefaultTextStyle.of(context).style.merge(text.style), text: text.data, children: [?text.textSpan]),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final width = of(painter);
        painter.dispose();
        return width;
      }

      final beside = width(words, (p) => p.minIntrinsicWidth) + width(number, (p) => p.width) + between + 2 <= box.maxWidth;
      if (!beside) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [words, number]);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(child: words),
          SizedBox(width: between),
          number,
        ],
      );
    },
  );
}

/// A heading over one half of a page.
class PaneTitle extends StatelessWidget {
  const PaneTitle({super.key, required this.title, required this.below, this.trailing});
  final String title, below;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: anek(28, weight: 700, width: 112, color: s.ink, height: 1.05)),
                ),
                const SizedBox(height: 3),
                Text(below, style: anek(16, color: s.soft)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Something the app offers. Nothing happens until a button is pressed.
class Offer extends StatelessWidget {
  const Offer({super.key, required this.text, required this.buttons, this.margin = const EdgeInsets.fromLTRB(14, 6, 14, 8)});
  final String text;
  final Map<String, VoidCallback> buttons;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Container(
      margin: margin,
      padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
      decoration: BoxDecoration(color: s.gold, borderRadius: BorderRadius.circular(24)),
      // The buttons move below the words when there is no room beside them.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 6, 8, 6),
            child: Text(text, style: anek(17, weight: 600, color: s.goldInk, height: 1.25)),
          ),
          Align(
            widthFactor: 1,
            heightFactor: 1,
            alignment: Alignment.centerRight,
            child: Wrap(
              alignment: WrapAlignment.end,
              children: [
                for (final MapEntry(key: label, value: onTap) in buttons.entries)
                  TextButton(
                    onPressed: onTap,
                    style: const ButtonStyle(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: anek(18, weight: 750, color: s.goldInk),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for permission the first time a reminder is wanted.
Future<void> askForReminders(BuildContext context, WidgetRef ref) async {
  final device = ref.read(platformProvider).reminders;
  if (!device.available || await device.allowed() || await device.ask()) return;
  if (context.mounted) {
    say(context, 'Saved, but this device blocks reminders from Dear Day. Allow notifications for Dear Day in the device settings.');
  }
}

/// Lifts a row of a list after [longPress].
class LongPressToDrag extends ReorderableDragStartListener {
  const LongPressToDrag({super.key, required super.index, required super.child});
  @override
  MultiDragGestureRecognizer createRecognizer() => DelayedMultiDragGestureRecognizer(debugOwner: this, delay: longPress);
}

/// Lifts a row of a list at once.
class DragHandle extends StatelessWidget {
  const DragHandle({super.key, required this.index, required this.colour});
  final int index;
  final Color colour;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: SizedBox.square(
        dimension: 48,
        child: Icon(Icons.drag_indicator_rounded, color: colour, size: 26, semanticLabel: 'Drag to change the order'),
      ),
    ),
  );
}

/// How a row looks while it is dragged.
class LiftedRow extends StatelessWidget {
  const LiftedRow({super.key, required this.sky, required this.child});
  final Sky sky;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: sky.ground,
    elevation: 8,
    shadowColor: sky.deep,
    borderRadius: BorderRadius.circular(24),
    child: SkyScope(sky: sky, child: child),
  );
}

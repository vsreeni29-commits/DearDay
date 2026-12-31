import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/pen.dart';
import '../../app/state.dart';
import '../../core/settings.dart';
import '../../theme/sky.dart';
import '../page_model.dart';
import '../rules/ink.dart' show edgesOf;
import '../rules/paper.dart';
import '../rules/reflection.dart';
import '../state.dart';
import 'hands.dart';
import 'ink.dart';
import 'parchment.dart';
import 'sheets.dart';
import 'tools.dart';

Future<void> openReflection(BuildContext context, Reflection r) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => WritingPage(reflection: r)));

/// The words on the paper, measured in units of the paper. Everything is given, so nothing comes from the theme.
final _words = anek(textSize, weight: 480, color: paperInk, height: 1).copyWith(letterSpacing: 0, wordSpacing: 0);
const _line = StrutStyle(
  fontFamily: 'Anek',
  fontSize: textSize,
  height: lineHeight / textSize,
  leadingDistribution: TextLeadingDistribution.even,
  forceStrutHeight: true,
);
const _cursor = 2.0;

/// How many lines [text] takes on paper of this width.
int countLines(String text, double paper) {
  final p = TextPainter(
    text: TextSpan(text: text, style: _words),
    strutStyle: _line,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: textWidth(paper) - _cursor - 1);
  final n = (p.height / lineHeight).round();
  p.dispose();
  return n;
}

/// One reflection on a full screen of parchment.
class WritingPage extends ConsumerStatefulWidget {
  const WritingPage({super.key, required this.reflection});
  final Reflection reflection;

  @override
  ConsumerState<WritingPage> createState() => _WritingPageState();
}

class _WritingPageState extends ConsumerState<WritingPage> {
  late final PageModel model;
  late final AppLifecycleListener _life;

  /// On a tablet the keyboard would cover half of the paper before anyone asked for it.
  late final bool _typesAtOnce = defaultTargetPlatform != TargetPlatform.android && widget.reflection.isEmpty;
  final _text = TextEditingController(), _focus = FocusNode(), _scroll = ScrollController(), _sideways = ScrollController();

  late final Map<String, String> _saved = ref.read(settingsProvider).value ?? const {};
  late int _colour = (int.tryParse(_saved[SettingsStore.inkColour] ?? '') ?? 0) % inkColours.length;
  late double _width = switch (double.tryParse(_saved[SettingsStore.inkWidth] ?? '')) {
    final w? when inkWidths.containsKey(w) => w,
    _ => 3.5,
  };

  /// Whether a stylus was ever used here. A finger then only moves the page.
  late bool _stylus = _saved.containsKey(SettingsStore.stylusUsed);
  bool _fingerAnyway = false, _open = false, _away = false, _leaving = false;
  Tool _tool = Tool.words;
  int _lines = 1;
  Timer? _fillSoon;

  /// Whether a pen was used since this page was opened. The hand then no longer moves the cursor.
  bool _penHere = false;

  /// Runs while the text pen writes and a little longer.
  Timer? _writing;
  late final _handles = HandlesOfWords(hidden: () => _penHere && _text.selection.isCollapsed);

  @override
  void initState() {
    super.initState();
    final store = ref.read(reflectionStore);
    model = PageModel(
      widget.reflection,
      save: store.save,
      remove: store.remove,
      onProblem: (_) {
        if (mounted) say(context, 'This could not be saved. Check that the device has free space.');
      },
    )..addListener(_changed);
    _text.text = model.now.text;
    _life = AppLifecycleListener(onInactive: model.saveNow, onHide: model.saveNow);
    for (final s in [_scroll, _sideways]) {
      s.addListener(() {
        final away = _scroll.offset > 90 || _sideways.offset > 60;
        if (away != _away) setState(() => _away = away);
      });
    }
    _focus.addListener(() => _focus.hasFocus ? null : _fillLater());
    PenFirst.ask(this);
  }

  @override
  void dispose() {
    PenFirst.leave(this);
    _fillSoon?.cancel();
    _writing?.cancel();
    _life.dispose();
    model.dispose();
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    _sideways.dispose();
    super.dispose();
  }

  void _changed() {
    final words = model.now.text, old = written(_text.text);
    if (old != words) {
      // The cursor goes to where the words changed.
      var same = 0;
      while (same < math.min(old.length, words.length) && old[old.length - 1 - same] == words[words.length - 1 - same]) {
        same++;
      }
      var at = words.length - same;
      if (at > 0 && at < words.length && words.codeUnitAt(at) & 0xFC00 == 0xDC00) at++;
      _text.value = TextEditingValue(
        text: _filled(words),
        selection: TextSelection.collapsed(offset: at),
      );
    }
    _fillLater();
    setState(() {});
  }

  String _filled(String text) => fillPage(text, _lines, (t) => countLines(t, model.paper));

  /// Gives the text empty lines down to the end of the paper, so a pen can write on each of them.
  /// It waits for a pause, because Android's keyboard should not see the text change while it writes.
  void _fillLater() {
    _fillSoon?.cancel();
    _fillSoon = Timer(_focus.hasFocus ? const Duration(milliseconds: 900) : Duration.zero, _fill);
  }

  void _fill() {
    if (!mounted) return;
    final now = _text.value, full = _filled(now.text);
    if (full == now.text || now.selection.end > full.length) return;
    // A word that is not finished yet. The next change or the end of typing comes back here.
    if (_focus.hasFocus && now.composing.isValid && !now.composing.isCollapsed) return;
    _text.value = now.copyWith(text: full);
  }

  void _pen(PointerEvent e) {
    if (e.kind != PointerDeviceKind.stylus && e.kind != PointerDeviceKind.invertedStylus) return;
    model.penArrived();
    _penHere = true;
    if (_tool == Tool.words) _penWrites();
    if (_stylus) return;
    setState(() => _stylus = true);
    _remember(SettingsStore.stylusUsed, 'yes');
  }

  void _penWrites() {
    _writing?.cancel();
    _writing = Timer(const Duration(milliseconds: 1500), () => _writing = null);
  }

  void _typed(String text) {
    // Without a keyboard on the screen the words come from the pen, which Android does not show the page meanwhile.
    if (_penHere && MediaQuery.viewInsetsOf(context).bottom < 100) {
      PenFirst.near();
      _penWrites();
    }
    model.type(text);
  }

  /// A finger tapped twice, so it means this spot.
  void _cursorTo(Offset at) {
    final field = _focus.context?.findAncestorStateOfType<EditableTextState>();
    if (field == null) return;
    field.renderEditable.selectPositionAt(from: at, cause: SelectionChangedCause.tap);
    field.requestKeyboard();
  }

  void _remember(String key, String value) => ref.read(settingsStore).write({key: value});

  void _use(Tool tool) {
    if (tool != Tool.words) _focus.unfocus();
    setState(() => _tool = tool);
  }

  Future<void> _mood() async {
    final answer = await pickMood(context, model.now.mood);
    if (answer != null && mounted) model.setMood(answer.$1);
  }

  Future<void> _time() async {
    final span = await pickSpan(context, widget.reflection.day, current: model.span);
    if (span != null && mounted) model.span = span;
  }

  Future<void> _react() async {
    final e = await pickEmoji(context);
    if (e != null && mounted) model.react(e);
  }

  Future<void> _emoji() async {
    final e = await pickEmoji(context);
    if (e == null || !mounted) return;
    final text = _text.text, words = written(text).length, at = _text.selection;
    final from = at.isValid ? at.start : words, to = at.isValid ? at.end : words;
    _text.value = TextEditingValue(
      text: text.replaceRange(from, to, e),
      selection: TextSelection.collapsed(offset: from + e.length),
    );
    model.type(_text.text);
  }

  /// Stays on the page when it cannot be saved, unless the owner gives it up.
  Future<void> _leave() async {
    // Pressed twice, it would also close what is under the page.
    if (_leaving) return;
    _leaving = true;
    await model.saveNow();
    if (!mounted) return;
    if (model.failed) {
      final yes = await askChoice(
        context,
        title: 'This page is not saved',
        body: 'Saving did not work. Check that the device has free space, then press Done again.',
        answers: {true: 'Leave and lose the last changes'},
      );
      if (yes != true) _leaving = false;
      if (yes != true || !mounted) return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final yes = await askChoice(
      context,
      title: 'Delete this reflection?',
      body: 'Its text, drawings and emoji are removed for good.',
      answers: {true: 'Delete it'},
    );
    if (yes != true || !mounted) return;
    unawaited(model.delete());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final sky = SkyScope.of(context), media = MediaQuery.of(context);
    final scaler = media.textScaler.scale(16) / 16, wide = media.size.width >= wideFrom;
    final across = media.size.width - media.padding.horizontal;
    model.fitPaper(paperWidth(media.size.width, media.size.height, scaler, turns: defaultTargetPlatform == TargetPlatform.android));
    final paper = model.paper, scale = paperScale(paper, across, scaler), now = model.now;
    // Paper that is wider than the screen moves sideways, all of it.
    final body = paper * scale, sheet = math.max(across, body);
    final head = _headHeight(context, wide), foot = wide ? 112.0 : 92.0;
    _lines = math.max(
      paperLines(
        text: now.text.isEmpty ? 0 : countLines(now.text, paper),
        ink: edgesOf(now.strokes)?.bottom ?? 0,
        room: (media.size.height - media.padding.vertical - head - foot) / scale,
      ),
      1,
    );
    final typed = countLines(_text.text, paper), lines = math.max(_lines, typed);
    if (typed < _lines && !(_fillSoon?.isActive ?? false)) _fillLater();
    final margin = (sheet - body) / 2 + marginAt(paper) * scale;

    final page = SizedBox(
      width: body,
      height: lines * lineHeight * scale,
      child: FittedBox(
        fit: BoxFit.fill,
        child: SizedBox(
          width: paper,
          height: lines * lineHeight,
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(child: CustomPaint(painter: const _RuledLines())),
              ),
              // Always there, so nothing after it starts anew when the hint comes or goes, least of all a stroke.
              Positioned(
                left: textLeft(paper),
                top: 0,
                child: ExcludeSemantics(
                  child: Text(
                    now.text.isEmpty && now.strokes.isEmpty ? 'Write here' : '',
                    style: _words.copyWith(color: paperSoft),
                    strutStyle: _line,
                    textScaler: TextScaler.noScaling,
                  ),
                ),
              ),
              Positioned.fill(
                child: HandsOff(
                  wanted: () => _penHere && _tool == Tool.words,
                  writing: () => _writing != null,
                  onTwoTaps: _cursorTo,
                  child: Stack(
                    children: [Positioned(left: textLeft(paper), top: 0, width: textWidth(paper), child: _field(lines))],
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(key: const ValueKey('ink'), painter: InkPainter(now.strokes)),
                  ),
                ),
              ),
              if (_tool != Tool.words)
                Positioned.fill(
                  child: InkSurface(
                    model: model,
                    eraser: _tool == Tool.eraser,
                    colour: _colour,
                    width: _width,
                    fingerDraws: !_stylus || _fingerAnyway,
                    onScroll: (by) => _scroll.jumpTo((_scroll.offset - by).clamp(0, _scroll.position.maxScrollExtent)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return PopScope(
      // Back saves first, like Done.
      canPop: false,
      onPopInvokedWithResult: (left, _) => left ? null : _leave(),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyZ, control: true): model.undo,
          const SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true): model.redo,
          const SingleActivator(LogicalKeyboardKey.keyY, control: true): model.redo,
        },
        child: Focus(
          autofocus: !_typesAtOnce,
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: Colors.transparent,
              statusBarIconBrightness: sky.onSky == Colors.white ? Brightness.light : Brightness.dark,
            ),
            child: Scaffold(
              backgroundColor: sky.sky,
              body: Stack(
                children: [
                  Positioned.fill(child: _Backdrop(sky: sky)),
                  Listener(
                    onPointerDown: _pen,
                    onPointerHover: _pen,
                    child: SafeArea(
                      bottom: false,
                      child: LayoutBuilder(
                        builder: (context, box) => ScrollConfiguration(
                          // The pen only writes, and a mouse chooses text. Both would move the page otherwise.
                          behavior: ScrollConfiguration.of(context)
                              .copyWith(dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.trackpad}),
                          child: SingleChildScrollView(
                            key: const ValueKey('page'),
                            controller: _scroll,
                            child: SingleChildScrollView(
                              controller: _sideways,
                              scrollDirection: Axis.horizontal,
                              child: Parchment(
                                scale: wide ? 1 : .55,
                                child: CustomPaint(
                                  painter: _MarginLine(margin, from: wide ? 34 : head - 6),
                                  child: Container(
                                    width: sheet,
                                    constraints: BoxConstraints(minHeight: box.maxHeight),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        // What is left over goes above the reactions, so the lines never move.
                                        Column(
                                          children: [
                                            Container(
                                              height: head,
                                              alignment: Alignment.topLeft,
                                              child: SizedBox(
                                                width: across,
                                                child: _head(
                                                  context,
                                                  wide: wide,
                                                  left: math.max(margin, wide ? 84 : 66),
                                                  gap: math.max(6, (textLeft(paper) - marginAt(paper)) * scale),
                                                ),
                                              ),
                                            ),
                                            Listener(onPointerDown: (_) => _open ? setState(() => _open = false) : null, child: page),
                                          ],
                                        ),
                                        _foot(wide: wide, left: margin + (wide ? 22 : 10), height: foot),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_away)
                    Positioned(
                      top: media.padding.top + 10,
                      right: 12 + media.padding.right,
                      child: RoundButton(icon: Icons.check_rounded, label: 'Done', sky: sky, onTap: _leave),
                    ),
                  Positioned(
                    left: 12 + media.padding.left,
                    right: 12 + media.padding.right,
                    bottom: 14 + (media.viewInsets.bottom > 0 ? 0 : media.padding.bottom),
                    child: _toolCorner(sky),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(int lines) => Semantics(
    label: 'Your reflection',
    child: IgnorePointer(
      ignoring: _tool != Tool.words,
      child: TextField(
        key: const ValueKey('words'),
        stylusHandwritingEnabled: false, // PenWriting does this
        controller: _text,
        focusNode: _focus,
        selectionControls: defaultTargetPlatform == TargetPlatform.android ? _handles : null,
        autofocus: _typesAtOnce,
        decoration: null,
        style: _words,
        strutStyle: _line,
        minLines: lines,
        maxLines: null,
        cursorColor: const Color(0xFF97181C),
        cursorWidth: _cursor,
        cursorHeight: 23,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
        onChanged: _typed,
      ),
    ),
  );

  double _headHeight(BuildContext context, bool wide) {
    final s = MediaQuery.textScalerOf(context);
    return wide
        ? 40 + s.scale(44) * 1.05 + math.max(48, s.scale(20) * 1.25 + 12) + 18
        : 22 + s.scale(29) * 1.05 + math.max(48, s.scale(17) * 1.25 + 12) + 10;
  }

  /// The mood in the margin, the day and the time, and the way out.
  Widget _head(BuildContext context, {required bool wide, required double left, required double gap}) {
    final sky = SkyScope.of(context), day = widget.reflection.day, mood = model.now.mood;
    final size = wide ? 62.0 : 44.0;
    return Padding(
      padding: EdgeInsets.only(top: wide ? 40 : 22, right: wide ? 52 : 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: left,
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.only(right: wide ? 12 : 4),
                child: Semantics(
                  button: true,
                  label: mood == null ? 'Add how you felt' : 'You felt ${moods[mood] ?? mood}. Press to change',
                  excludeSemantics: true,
                  onTap: _mood,
                  child: InkResponse(
                    key: const ValueKey('mood'),
                    onTap: _mood,
                    child: SizedBox.square(
                      dimension: math.max(size, 48),
                      child: Center(
                        child: mood == null
                            ? Icon(Icons.add_reaction_outlined, size: size * .62, color: paperSoft)
                            : Text(mood, style: emojiStyle(size * .84), textScaler: TextScaler.noScaling),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Semantics(
                    header: true,
                    child: Text(day.weekdayName, style: anek(wide ? 44 : 29, weight: 750, width: 112, color: paperInk, height: 1.05)),
                  ),
                ),
                InkWell(
                  key: const ValueKey('time'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: _time,
                  child: Semantics(
                    button: true,
                    hint: 'Change the time',
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${wide ? day.label : day.shortLabel.substring(4)}, ${model.span.label}',
                              style: anek(wide ? 20 : 17, weight: 600, color: paperInk, height: 1.25),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.edit_rounded, size: wide ? 19 : 17, color: paperSoft),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (wide)
            PillButton(
              key: const ValueKey('done'),
              label: 'Done',
              icon: Icons.check_rounded,
              onTap: _leave,
              fill: sky.deep,
              ink: Colors.white,
            )
          else
            RoundButton(key: const ValueKey('done'), icon: Icons.check_rounded, label: 'Done', sky: sky, onTap: _leave),
        ],
      ),
    );
  }

  /// The reactions below everything.
  Widget _foot({required bool wide, required double left, required double height}) {
    Widget pill(Key key, String label, Widget child, VoidCallback onTap) => Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: paperLight.withValues(alpha: .5),
        shape: const StadiumBorder(side: BorderSide(color: Color(0xFF8A5A2E), width: 2)),
        child: InkWell(
          key: key,
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(width: 62, height: 48, child: Center(child: child)),
        ),
      ),
    );
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: height),
      alignment: Alignment.topLeft,
      // Leaves room for the round buttons.
      padding: EdgeInsets.fromLTRB(left, 14, wide ? 160 : 84, wide ? 50 : 30),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, e) in model.now.reactions.indexed)
            pill(
              ValueKey('reaction-$i'),
              'Reaction $e. Press to remove',
              Text(e, style: emojiStyle(26), textScaler: TextScaler.noScaling),
              () => model.unreact(i),
            ),
          pill(const ValueKey('react'), 'Add a reaction', const Icon(Icons.add_rounded, size: 26, color: paperInk), _react),
        ],
      ),
    );
  }

  Widget _toolCorner(Sky sky) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      if (_open) ...[
        ToolTray(
          tool: _tool,
          onTool: _use,
          colour: _colour,
          onColour: (c) {
            setState(() => _colour = c);
            _remember(SettingsStore.inkColour, '$c');
          },
          width: _width,
          onWidth: (w) {
            setState(() => _width = w);
            _remember(SettingsStore.inkWidth, '$w');
          },
          finger: _stylus ? _fingerAnyway : null,
          onFinger: (on) => setState(() => _fingerAnyway = on),
          onUndo: model.canUndo ? model.undo : null,
          onRedo: model.canRedo ? model.redo : null,
          onEmoji: _emoji,
          onDelete: _delete,
        ),
        const SizedBox(height: 10),
      ],
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_open && model.canUndo) ...[
            RoundButton(key: const ValueKey('undo'), icon: Icons.undo_rounded, label: 'Undo', sky: sky, onTap: model.undo),
            const SizedBox(width: 10),
          ],
          IconButton(
            key: const ValueKey('tools'),
            onPressed: () => setState(() => _open = !_open),
            tooltip: _open ? 'Close the tools' : '${_tool.label}. Open the tools',
            icon: Icon(_open ? Icons.close_rounded : _tool.icon, size: 30),
            style: IconButton.styleFrom(backgroundColor: sky.deep, foregroundColor: Colors.white, minimumSize: const Size(60, 60)),
          ),
        ],
      ),
    ],
  );
}

/// The sky behind the torn edges, in three flat bands.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.sky});
  final Sky sky;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(flex: 45, child: ColoredBox(color: sky.sky)),
      Expanded(flex: 27, child: ColoredBox(color: sky.hills[0])),
      Expanded(flex: 28, child: ColoredBox(color: sky.deep)),
    ],
  );
}

/// The lines to write on, in units of the paper.
class _RuledLines extends CustomPainter {
  const _RuledLines();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = paperLine
      ..strokeWidth = 1.1;
    for (var y = 26.0; y < size.height; y += lineHeight) {
      canvas.drawLine(Offset(20, y), Offset(size.width - 20, y), line);
    }
  }

  @override
  bool shouldRepaint(_RuledLines old) => false;
}

class _MarginLine extends CustomPainter {
  const _MarginLine(this.x, {required this.from});
  final double x, from;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawLine(
    Offset(x, from),
    Offset(x, size.height - 34),
    Paint()
      ..color = paperMargin
      ..strokeWidth = 1.8,
  );

  @override
  bool shouldRepaint(_MarginLine old) => old.x != x || old.from != from;
}

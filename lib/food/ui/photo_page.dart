import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/state.dart';
import '../../theme/sky.dart';
import '../eyes.dart';
import '../open_picture.dart';
import '../pictures.dart';
import '../rules/dishes.dart';
import '../rules/picture.dart';
import '../rules/scan.dart';
import '../state.dart';
import 'amount_form.dart';
import 'fields.dart';
import 'find_food.dart';
import 'label_form.dart';
import 'plate.dart';

/// The camera: for a barcode, which it finds by itself, or for a photo of a meal.
Future<void> photograph(BuildContext context, WidgetRef ref, Plate plate) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  return Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => PhotoPage(plate: plate)));
}

class PhotoPage extends ConsumerStatefulWidget {
  const PhotoPage({super.key, required this.plate});
  final Plate plate;
  @override
  ConsumerState<PhotoPage> createState() => _PhotoPageState();
}

class _PhotoPageState extends ConsumerState<PhotoPage> {
  // Both are needed when the page is closed, and asking for them then is too late.
  late final Pictures _pictures;
  late final Eyes _eyes;

  /// Someone who allows the camera in the settings of the device comes back to a page that has it.
  late final AppLifecycleListener _life;
  LiveCamera? _live;
  StreamSubscription<String>? _codes;
  CameraTrouble? _trouble;

  ui.Image? _shown;
  Box? _box;
  List<Dish>? _guesses;
  bool _looking = false, _busy = false, _starting = false;
  String? _problem;

  /// A barcode that leads to a form, so that the same packet in front of the camera does not open a second one.
  String? _handled;

  Pixels? get _picture => widget.plate.picture;

  @override
  void initState() {
    super.initState();
    _pictures = ref.read(platformProvider).pictures;
    _eyes = ref.read(platformProvider).eyes;
    _life = AppLifecycleListener(onShow: () => _trouble == null || _picture != null || _busy ? null : _start());
    _start();
  }

  @override
  void dispose() {
    _life.dispose();
    _codes?.cancel();
    _live?.close();
    _shown?.dispose();
    // The model needs a lot of memory. It is only there while this page is.
    _eyes.rest();
    super.dispose();
  }

  Future<void> _start() async {
    if (!_pictures.camera || _starting || _live != null) return;
    _starting = true;
    LiveCamera? live;
    CameraTrouble? trouble;
    try {
      live = await _pictures.open();
    } on CameraTrouble catch (t) {
      trouble = t;
    } catch (e) {
      debugPrint('No camera: $e');
      trouble = CameraTrouble.other;
    }
    _starting = false;
    if (!mounted) return unawaited(live?.close());
    setState(() {
      _live = live;
      _trouble = trouble;
    });
    _codes = live?.codes.listen(_code);
  }

  Future<void> _stop() async {
    final live = _live;
    await _codes?.cancel();
    _codes = null;
    if (live == null) return;
    setState(() => _live = null);
    await live.close();
  }

  /// A barcode is never guessed: it leads to exactly its product, or to its label.
  Future<void> _code(String code) async {
    if (_busy || !mounted || code == _handled || ModalRoute.of(context)?.isCurrent == false) return;
    final pantry = ref.read(pantryProvider);
    if (pantry == null) return;
    _handled = code;
    final food =
        pantry.byBarcode(code) ??
        switch (await askChoice(
          context,
          title: 'A new barcode',
          body: '$code is not known yet. Type in its label once, and the app knows it from then on.',
          answers: {true: 'Type in the label'},
        )) {
          true when mounted => await openLabel(context, barcode: code),
          _ => null,
        };
    if (food != null && mounted) await openAmount(context, widget.plate, food);
    if (mounted) setState(() {});
  }

  Future<void> _shoot() async {
    final live = _live;
    if (_busy || live == null) return;
    setState(() => _busy = true);
    Uint8List? bytes;
    try {
      bytes = await live.shoot();
    } catch (e) {
      debugPrint('No picture: $e');
    }
    if (!mounted) return;
    await _stop();
    await _take(bytes);
  }

  Future<void> _choose() async {
    if (_busy) return;
    setState(() => _busy = true);
    Uint8List? bytes;
    var failed = false;
    try {
      bytes = await _pictures.choose();
    } catch (e) {
      debugPrint('No picture: $e');
      failed = true;
    }
    if (!mounted) return;
    if (bytes == null && !failed) return setState(() => _busy = false);
    await _stop();
    await _take(bytes);
  }

  Future<void> _take(Uint8List? bytes) async {
    final picture = bytes == null ? null : await openPicture(bytes);
    if (!mounted) return;
    if (picture == null) {
      setState(() {
        _busy = false;
        _problem = 'That picture could not be opened. Take another one.';
      });
      return _start();
    }
    final shown = await _image(picture);
    if (!mounted) return shown.dispose();
    setState(() {
      _shown?.dispose();
      _shown = shown;
      _busy = false;
      _problem = null;
      _box = null;
      _guesses = null;
      widget.plate
        ..picture = picture
        ..photo = null;
    });
    // A photo of a packet is a barcode too.
    final code = await compute(readBarcode, picture, debugLabel: 'barcode');
    if (!mounted || _picture != picture) return;
    if (code != null) {
      _handled = null;
      await _code(code);
      if (!mounted || _picture != picture) return;
      if (widget.plate.added.any((e) => e.photo == widget.plate.photo && e.photo != null)) return;
    }
    await _look();
  }

  static Future<ui.Image> _image(Pixels p) {
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(p.rgba, p.width, p.height, ui.PixelFormat.rgba8888, done.complete);
    return done.future;
  }

  /// Names what is in the picture, or in the box drawn around one dish.
  Future<void> _look() async {
    final picture = _picture, box = _box;
    if (picture == null) return;
    setState(() => _looking = true);
    List<Dish>? guesses;
    try {
      guesses = await _eyes.look(picture, box: box ?? Box.whole);
    } catch (e) {
      debugPrint('Nothing recognised: $e');
    }
    if (!mounted || _picture != picture || _box != box) return;
    setState(() {
      _looking = false;
      _guesses = guesses ?? const [];
    });
  }

  void _boxed(Box? box) {
    setState(() => _box = box);
    _look();
  }

  Future<void> _find(String words) async {
    await openFinder(context, widget.plate, text: words, once: true);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _again() async {
    setState(() {
      _shown?.dispose();
      _shown = null;
      _box = null;
      _guesses = null;
      _handled = null;
      widget.plate
        ..picture = null
        ..photo = null;
    });
    await _start();
  }

  @override
  Widget build(BuildContext context) {
    // The foods have to be there when a barcode comes along.
    ref.watch(pantryProvider);
    final s = SkyScope.of(context), plate = widget.plate;
    return Scaffold(
      backgroundColor: s.deep,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final beside = box.maxWidth > box.maxHeight * 1.05 && box.maxWidth >= 320 + 340 * scale;
            final view = _shown == null
                ? _view(s)
                : _BoxedPicture(image: _shown!, box: _box, onBox: _boxed, colour: s.gold, ground: s.deep);
            final side = Material(
              color: s.ground,
              borderRadius: beside
                  ? const BorderRadius.horizontal(left: Radius.circular(32))
                  : const BorderRadius.vertical(top: Radius.circular(32)),
              clipBehavior: Clip.antiAlias,
              child: ListenableBuilder(listenable: plate, builder: (context, _) => _words(s)),
            );
            final close = Padding(
              padding: const EdgeInsets.all(10),
              child: RoundButton(
                icon: Icons.close_rounded,
                label: 'Close',
                sky: s,
                background: Colors.black54,
                onTap: () => Navigator.maybePop(context),
              ),
            );
            final picture = Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Center(child: view),
                  ),
                ),
                Align(alignment: Alignment.topLeft, child: close),
              ],
            );
            return beside
                ? Row(
                    children: [
                      Expanded(child: picture),
                      SizedBox(width: math.min(box.maxWidth * .42, 300 + 130 * scale), child: side),
                    ],
                  )
                : Column(
                    children: [
                      Expanded(flex: 5, child: picture),
                      Expanded(
                        flex: scale > 1.5 ? 6 : (_picture == null ? 2 : 4),
                        child: SizedBox(width: double.infinity, child: side),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }

  Widget _view(Sky s) {
    if (_live case final live?) {
      return ClipRRect(
        key: const ValueKey('live-camera'),
        borderRadius: BorderRadius.circular(24),
        child: Semantics(label: 'What the camera sees', child: live.view),
      );
    }
    final words = switch (_trouble) {
      CameraTrouble.notAllowed => 'Dear Day may not use the camera. Allow it in the settings of your device, under Apps, Dear Day, Permissions. You can also choose a picture.',
      CameraTrouble.other => 'The camera does not answer. Another app may be using it. You can also choose a picture.',
      null when !_pictures.camera => 'Choose a picture of your meal or of a barcode.',
      null => '',
    };
    return words.isEmpty
        ? const CircularProgressIndicator(color: Colors.white)
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 60),
            child: SingleChildScrollView(
              child: Text(
                words,
                textAlign: TextAlign.center,
                style: anek(20, weight: 550, color: Colors.white, height: 1.35),
              ),
            ),
          );
  }

  Widget _words(Sky s) {
    final plate = widget.plate, guesses = _guesses, text = Theme.of(context).textTheme;
    Widget head(String title, String words) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: anek(28, weight: 700, width: 112, color: s.ink, height: 1.1)),
          ),
          const SizedBox(height: 4),
          Text(words, style: text.bodyLarge),
        ],
      ),
    );
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (plate.added.isNotEmpty) AddedFoods(plate: plate),
                if (_problem case final words?) Padding(padding: const EdgeInsets.only(bottom: 10), child: Wrong(words)),
                if (_picture == null) ...[
                  head('Point the camera at your meal', 'Or at a barcode. The app reads that by itself, without a photo.'),
                  if (_live != null)
                    FilledButton.icon(
                      key: const ValueKey('shoot'),
                      onPressed: _busy ? null : _shoot,
                      icon: const Icon(Icons.photo_camera_rounded),
                      label: const Text('Take the photo'),
                    ),
                  QuietButton(
                    name: 'choose-picture',
                    label: 'Choose a picture',
                    icon: Icons.photo_library_rounded,
                    onTap: _busy ? null : _choose,
                  ),
                ] else ...[
                  if (_looking)
                    Semantics(
                      liveRegion: true,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Row(
                          children: [
                            const SizedBox.square(dimension: 30, child: CircularProgressIndicator()),
                            const SizedBox(width: 14),
                            Expanded(child: Text('Looking at it', style: text.bodyLarge)),
                          ],
                        ),
                      ),
                    )
                  else if (guesses != null) ...[
                    if (guesses.isEmpty)
                      head('What is it?', 'The app could not name it. Look for it yourself.')
                    else ...[
                      head(
                        plate.added.isEmpty ? 'What is it?' : 'What else is there?',
                        _box == null
                            ? 'These are guesses. With more than one dish, draw a box around one of them.'
                            : 'These are guesses for what is in the box.',
                      ),
                      for (final d in guesses)
                        FoodRow(key: ValueKey('guess-${d.name}'), name: d.name, below: '', onTap: () => _find(d.words)),
                    ],
                  ],
                  QuietButton(name: 'other-food', label: 'Something else', icon: Icons.search_rounded, onTap: () => _find('')),
                  if (_box != null)
                    QuietButton(
                      name: 'whole-picture',
                      label: 'Look at the whole picture',
                      icon: Icons.fullscreen_rounded,
                      onTap: () => _boxed(null),
                    ),
                  QuietButton(name: 'again', label: 'Another picture', icon: Icons.replay_rounded, onTap: _again),
                  const SizedBox(height: 8),
                  Text(
                    'The photo is read on this device and never leaves it. A small copy stays with what you add.',
                    style: text.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
        if (plate.added.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(key: const ValueKey('photo-done'), onPressed: () => Navigator.pop(context), child: const Text('Done')),
            ),
          ),
      ],
    );
  }
}

/// The picture, and a box that is drawn on it with a finger or the pen.
class _BoxedPicture extends StatefulWidget {
  const _BoxedPicture({required this.image, required this.box, required this.onBox, required this.colour, required this.ground});
  final ui.Image image;
  final Box? box;
  final ValueChanged<Box?> onBox;
  final Color colour, ground;
  @override
  State<_BoxedPicture> createState() => _BoxedPictureState();
}

class _BoxedPictureState extends State<_BoxedPicture> {
  Offset? _from, _to;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: widget.image.width / widget.image.height,
    child: LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        Offset inside(Offset p) => Offset(p.dx.clamp(0, size.width), p.dy.clamp(0, size.height));
        final drawn = _from == null || _to == null ? null : Rect.fromPoints(_from!, _to!);
        final kept = widget.box;
        return Semantics(
          label: 'Your photo. Draw a box around one dish to look at it alone.',
          image: true,
          child: GestureDetector(
            key: const ValueKey('picture'),
            onPanStart: (d) => setState(() => _from = _to = inside(d.localPosition)),
            onPanUpdate: (d) => setState(() => _to = inside(d.localPosition)),
            onPanCancel: () => setState(() => _from = _to = null),
            onPanEnd: (_) {
              if (_from == null || _to == null) return;
              final drawn = Rect.fromPoints(_from!, _to!);
              setState(() => _from = _to = null);
              // A short line is no box.
              if (drawn.width < 30 || drawn.height < 30) return;
              widget.onBox(Box(drawn.left / size.width, drawn.top / size.height, drawn.width / size.width, drawn.height / size.height));
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: CustomPaint(
                foregroundPainter: _BoxPainter(
                  drawn ??
                      (kept == null
                          ? null
                          : Rect.fromLTWH(
                              kept.left * size.width,
                              kept.top * size.height,
                              kept.width * size.width,
                              kept.height * size.height,
                            )),
                  widget.colour,
                  widget.ground,
                ),
                child: RawImage(image: widget.image, fit: BoxFit.fill, width: size.width, height: size.height),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _BoxPainter extends CustomPainter {
  _BoxPainter(this.box, this.colour, this.ground);
  final Rect? box;
  final Color colour, ground;

  @override
  void paint(Canvas canvas, Size size) {
    if (box case final b?) {
      final shape = RRect.fromRectAndRadius(b, const Radius.circular(18));
      canvas
        ..drawPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(Offset.zero & size)
            ..addRRect(shape),
          Paint()..color = Colors.black.withValues(alpha: .5),
        )
        ..drawRRect(
          shape,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7
            ..color = ground,
        )
        ..drawRRect(
          shape,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = colour,
        );
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) => old.box != box;
}

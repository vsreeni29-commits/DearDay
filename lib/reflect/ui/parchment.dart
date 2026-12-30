import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What is written on parchment, from dark to light.
const paperInk = Color(0xFF3A1F0E), paperSoft = Color(0xFF5C3413), paperLine = Color(0x668A5A2E), paperMargin = Color(0x99A8323A);

/// The plain colour of the parchment, also for the tools that lie on it.
const paperColour = Color(0xFFE8C88C), paperLight = Color(0xFFF7E3B2);

/// The colours of the ink pen.
const inkColours = [
  Color(0xFF3A1F0E), Color(0xFF123F78), Color(0xFF1B5230), //
  Color(0xFF97181C), Color(0xFF552582), Color(0xFF7E3300),
];
const inkNames = ['Brown', 'Blue', 'Green', 'Red', 'Violet', 'Copper'];
final inkWidths = {2.0: 'Thin', 3.5: 'Medium', 6.0: 'Thick'};

/// The pictures that `tool/build_parchment.py` draws. They have two pixels to a unit.
class ParchmentPictures {
  const ParchmentPictures(this.paper, this.stains, this.edges, this.short, this.corners);
  final ui.Image paper, stains;

  /// Edges of 640 units, the same a quarter as long, and corners of 160 units.
  final List<ui.Image> edges, short, corners;

  static Future<ParchmentPictures> load() async {
    Future<ui.Image> read(String name) async {
      final codec = await ui.instantiateImageCodecFromBuffer(await rootBundle.loadBuffer('assets/parchment/$name.webp'));
      return (await codec.getNextFrame()).image;
    }

    const names = ['paper', 'stains', 'edge_a', 'edge_b', 'short_a', 'short_b', 'corner_0', 'corner_1', 'corner_2'];
    final all = await Future.wait(names.map(read));
    return ParchmentPictures(all[0], all[1], all.sublist(2, 4), all.sublist(4, 6), all.sublist(6));
  }
}

final parchmentPictures = FutureProvider<ParchmentPictures>((_) => ParchmentPictures.load());

/// Old parchment with torn edges, of any size, behind [child].
class Parchment extends ConsumerWidget {
  const Parchment({super.key, this.scale = 1, required this.child});

  /// How large its grain and its edges are.
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Stack(
    children: [
      Positioned.fill(
        child: RepaintBoundary(child: CustomPaint(painter: ParchmentPainter(ref.watch(parchmentPictures).value, scale))),
      ),
      child,
    ],
  );
}

class ParchmentPainter extends CustomPainter {
  ParchmentPainter(this.pictures, this.scale);
  final ParchmentPictures? pictures;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final k = math.min(scale, size.shortestSide / 400), all = Offset.zero & size;
    final p = pictures;
    if (p == null) {
      canvas.drawRRect(RRect.fromRectAndRadius(all.deflate(12 * k), Radius.circular(10 * k)), Paint()..color = paperColour);
      return;
    }
    void repeat(ui.Image image, double width) => canvas.drawRect(
      all.deflate(36 * k),
      Paint()
        ..shader = ImageShader(
          image,
          TileMode.repeated,
          TileMode.repeated,
          Matrix4.diagonal3Values(width * k / image.width, width * k / image.width, 1).storage,
          filterQuality: FilterQuality.medium,
        ),
    );
    repeat(p.paper, 640);
    repeat(p.stains, 1040);

    // Pieces that lie next to each other must not have soft borders of their own.
    final paint = Paint()
      ..isAntiAlias = false
      ..filterQuality = FilterQuality.medium;
    void draw(ui.Image image, Rect to) =>
        canvas.drawImageRect(image, Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()), to, paint);
    final corner = (160 * k).roundToDouble();
    void side(double length, int first) {
      // Long pieces, and short ones for the rest, so none is squeezed or stretched much.
      final run = length - 2 * corner, quarters = math.max(1, (run / (160 * k)).round());
      double at(int quarter) => (corner + run * quarter / quarters).roundToDouble();
      for (var i = 0, q = 0; q < quarters; i++) {
        final long = quarters - q >= 4, end = q + (long ? 4 : 1);
        draw((long ? p.edges : p.short)[(i + first) % 2], Rect.fromLTRB(at(q), 0, at(end), 100 * k));
        q = end;
      }
    }

    void turned(int cornerPiece, {double x = 0, double y = 0, bool swap = false, void Function()? then}) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(x > 0 ? -1 : 1, y > 0 ? -1 : 1);
      if (then != null) {
        canvas.save();
        then();
        canvas.restore();
      }
      if (swap) canvas.transform(_swap);
      draw(p.corners[cornerPiece], Rect.fromLTWH(0, 0, corner, corner));
      canvas.restore();
    }

    final w = size.width, h = size.height;
    turned(0, then: () => side(w, 0));
    turned(
      1,
      x: w,
      then: () {
        canvas.transform(_swap);
        side(h, 0);
      },
    );
    turned(1, y: h, swap: true, then: () => side(w, 1));
    turned(2, x: w, y: h);
    canvas.save();
    canvas.transform(_swap);
    side(h, 1);
    canvas.restore();
  }

  /// Across becomes down.
  static final _swap = Float64List.fromList([0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);

  @override
  bool shouldRepaint(ParchmentPainter old) => old.pictures != pictures || old.scale != scale;
}

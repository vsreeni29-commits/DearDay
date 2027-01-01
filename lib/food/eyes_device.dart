import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'eyes.dart';
import 'onnx.dart';
import 'rules/dishes.dart';
import 'rules/picture.dart';

typedef _Ask = ({TransferableTypedData rgba, int width, int height, Box box, SendPort answer});

/// Runs the model that ships with the app beside the page, so that the page never stops.
class DeviceEyes implements Eyes {
  DeviceEyes({required this.model, required this.dishes});
  final Future<Uint8List> Function() model, dishes;

  Future<SendPort>? _helper;
  Dishes? _names;

  @override
  bool get open => true;

  @override
  Future<List<Dish>> look(Pixels picture, {Box box = Box.whole}) async {
    final names = _names ??= Dishes.read(await dishes());
    return names.nearest(await direction(picture, box: box));
  }

  /// Where the model puts the picture: 512 numbers.
  Future<Float32List> direction(Pixels picture, {Box box = Box.whole}) async {
    final answer = ReceivePort();
    try {
      final helper = await (_helper ??= _start());
      helper.send((
        rgba: TransferableTypedData.fromList([picture.rgba]),
        width: picture.width,
        height: picture.height,
        box: box,
        answer: answer.sendPort,
      ));
      return switch (await answer.first) {
        final TransferableTypedData v => v.materialize().asFloat32List(),
        final problem => throw StateError('$problem'),
      };
    } catch (_) {
      _helper = null;
      rethrow;
    } finally {
      answer.close();
    }
  }

  Future<SendPort> _start() async {
    final ready = ReceivePort(), bytes = TransferableTypedData.fromList([await model()]);
    try {
      await Isolate.spawn(_work, (bytes, ready.sendPort), onError: ready.sendPort, debugName: 'eyes');
      return switch (await ready.first) {
        final SendPort port => port,
        final problem => throw StateError('$problem'),
      };
    } finally {
      ready.close();
    }
  }

  static void _work((TransferableTypedData, SendPort) start) {
    final model = OnnxModel.open(start.$1.materialize().asUint8List()), asked = ReceivePort();
    start.$2.send(asked.sendPort);
    asked.listen((ask) {
      if (ask is! _Ask) {
        model.close();
        asked.close();
        (ask as SendPort).send(null);
        return;
      }
      try {
        final seen = modelInput(Pixels(ask.width, ask.height, ask.rgba.materialize().asUint8List()), box: ask.box);
        ask.answer.send(
          TransferableTypedData.fromList([
            model.run(seen, const [1, 3, modelSize, modelSize], 512),
          ]),
        );
      } catch (e) {
        ask.answer.send('$e');
      }
    });
  }

  @override
  Future<void> rest() async {
    final helper = _helper;
    _helper = null;
    if (helper == null) return;
    final done = ReceivePort();
    (await helper).send(done.sendPort);
    await done.first;
  }
}

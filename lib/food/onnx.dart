import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;

typedef _Call1 = Pointer<Void> Function(Pointer<Void>);
typedef _Call1D = Pointer<Void> Function(Pointer<Void>);
typedef _Make = Pointer<Void> Function(Pointer<Pointer<Void>>);
typedef _Out = Pointer<Void> Function(Pointer<Void>, Pointer<Pointer<Void>>);
typedef _Free = Void Function(Pointer<Void>);
typedef _FreeD = void Function(Pointer<Void>);

/// Runs a model with one input and one output through ONNX Runtime, in this process.
///
/// It is version 1.28.0 and has to stay that one: later official builds send data about their use. The Windows build of this one
/// can write events that Windows may collect, the first of them while it starts. See [_quiet].
class OnnxModel {
  OnnxModel._(this._api, this._environment, this._session, this._memory);

  /// The number of the functions in 1.28.
  static const _version = 28;

  final Pointer<Pointer<Void>> _api;
  final Pointer<Void> _environment, _session, _memory;

  static DynamicLibrary _library() {
    if (Platform.isAndroid) return DynamicLibrary.open('libonnxruntime.so');
    // Windows has an older one of the same name for itself, so the one beside the app is named in full.
    if (Platform.isWindows) return DynamicLibrary.open(p.join(p.dirname(Platform.resolvedExecutable), 'onnxruntime.dll'));
    return DynamicLibrary.open(p.absolute('build', 'onnx', 'libonnxruntime.so'));
  }

  static OnnxModel open(Uint8List model) => using((arena) {
    final base = _library().lookupFunction<Pointer<Pointer<Void>> Function(), Pointer<Pointer<Void>> Function()>('OrtGetApiBase')();
    final api = base[0].cast<NativeFunction<Pointer<Pointer<Void>> Function(Uint32)>>().asFunction<Pointer<Pointer<Void>> Function(int)>()(
      _version,
    );
    if (api == nullptr) throw StateError('Another version of ONNX Runtime');
    final made = arena<Pointer<Void>>();
    Pointer<Void> take() => made.value;
    final name = 'dear_day'.toNativeUtf8(allocator: arena);

    _quiet(api);
    _check(
      api,
      _at<Pointer<Void> Function(Int32, Pointer<Utf8>, Pointer<Pointer<Void>>)>(
        api,
        3,
      ).asFunction<Pointer<Void> Function(int, Pointer<Utf8>, Pointer<Pointer<Void>>)>()(3, name, made),
    );
    final environment = take();
    _quiet(api);

    _check(api, _at<_Make>(api, 10).asFunction<_Make>()(made));
    final options = take();
    final set = _at<Pointer<Void> Function(Pointer<Void>, Int32)>(api, 24).asFunction<Pointer<Void> Function(Pointer<Void>, int)>();
    // Four of the cores. More would only take turns with the page.
    _check(api, set(options, 4));
    final entry = _at<Pointer<Void> Function(Pointer<Void>, Pointer<Utf8>, Pointer<Utf8>)>(
      api,
      130,
    ).asFunction<Pointer<Void> Function(Pointer<Void>, Pointer<Utf8>, Pointer<Utf8>)>();
    // The weights are spread out from bytes once, when the model is opened, and not at every look.
    _check(api, entry(options, 'session.disable_quant_qdq'.toNativeUtf8(allocator: arena), '1'.toNativeUtf8(allocator: arena)));

    final bytes = arena<Uint8>(model.length)..asTypedList(model.length).setAll(0, model);
    final create = _at<Pointer<Void> Function(Pointer<Void>, Pointer<Uint8>, Size, Pointer<Void>, Pointer<Pointer<Void>>)>(
      api,
      8,
    ).asFunction<Pointer<Void> Function(Pointer<Void>, Pointer<Uint8>, int, Pointer<Void>, Pointer<Pointer<Void>>)>();
    _check(api, create(environment, bytes, model.length, options, made));
    final session = take();
    _at<_Free>(api, 100).asFunction<_FreeD>()(options);

    _check(
      api,
      _at<Pointer<Void> Function(Int32, Int32, Pointer<Pointer<Void>>)>(
        api,
        69,
      ).asFunction<Pointer<Void> Function(int, int, Pointer<Pointer<Void>>)>()(0, 0, made),
    );
    return OnnxModel._(api, environment, session, take());
  });

  /// Gives [input] of the given [shape] to "x" and returns the first [length] numbers of "y".
  Float32List run(Float32List input, List<int> shape, int length) => using((arena) {
    _quiet(_api);
    final numbers = arena<Float>(input.length)..asTypedList(input.length).setAll(0, input);
    final sizes = arena<Int64>(shape.length)..asTypedList(shape.length).setAll(0, shape);
    final x = arena<Pointer<Void>>(), y = arena<Pointer<Void>>()..value = nullptr;
    final tensor = _at<Pointer<Void> Function(Pointer<Void>, Pointer<Float>, Size, Pointer<Int64>, Size, Int32, Pointer<Pointer<Void>>)>(
      _api,
      49,
    ).asFunction<Pointer<Void> Function(Pointer<Void>, Pointer<Float>, int, Pointer<Int64>, int, int, Pointer<Pointer<Void>>)>();
    _check(_api, tensor(_memory, numbers, input.length * 4, sizes, shape.length, 1, x));
    final free = _at<_Free>(_api, 96).asFunction<_FreeD>();
    try {
      final names = arena<Pointer<Utf8>>(2);
      names[0] = 'x'.toNativeUtf8(allocator: arena);
      names[1] = 'y'.toNativeUtf8(allocator: arena);
      final run =
          _at<
                Pointer<Void> Function(
                  Pointer<Void>,
                  Pointer<Void>,
                  Pointer<Pointer<Utf8>>,
                  Pointer<Pointer<Void>>,
                  Size,
                  Pointer<Pointer<Utf8>>,
                  Size,
                  Pointer<Pointer<Void>>,
                )
              >(_api, 9)
              .asFunction<
                Pointer<Void> Function(
                  Pointer<Void>,
                  Pointer<Void>,
                  Pointer<Pointer<Utf8>>,
                  Pointer<Pointer<Void>>,
                  int,
                  Pointer<Pointer<Utf8>>,
                  int,
                  Pointer<Pointer<Void>>,
                )
              >();
      _check(_api, run(_session, nullptr, names, x, 1, names + 1, 1, y));
      final data = arena<Pointer<Void>>();
      _check(_api, _at<_Out>(_api, 51).asFunction<_Out>()(y.value, data));
      return Float32List.fromList(data.value.cast<Float>().asTypedList(length));
    } finally {
      free(x.value);
      if (y.value != nullptr) free(y.value);
    }
  });

  void close() {
    for (final (place, what) in [(94, _memory), (95, _session), (92, _environment)]) {
      _at<_Free>(_api, place).asFunction<_FreeD>()(what);
    }
  }
}

Pointer<NativeFunction<F>> _at<F extends Function>(Pointer<Pointer<Void>> api, int place) => api[place].cast();

/// Turns off the events for Windows. This is one switch for the whole process. It needs nothing that was made before, so it is used
/// first of all, and again before every look, because Windows can turn the events on at any time.
void _quiet(Pointer<Pointer<Void>> api) => _check(api, _at<_Call1>(api, 6).asFunction<_Call1D>()(nullptr));

void _check(Pointer<Pointer<Void>> api, Pointer<Void> status) {
  if (status == nullptr) return;
  final words = _at<Pointer<Uint8> Function(Pointer<Void>)>(api, 2).asFunction<Pointer<Uint8> Function(Pointer<Void>)>()(status);
  var length = 0;
  while (words[length] != 0) {
    length++;
  }
  final text = utf8.decode(words.asTypedList(length), allowMalformed: true);
  _at<_Free>(api, 93).asFunction<_FreeD>()(status);
  throw StateError(text);
}

import 'dart:async';

import 'package:flutter/services.dart';

import 'speech.dart';

/// Speech that Android itself turns into text on the device. The app never asks a recogniser that may use a server.
class DeviceSpeech implements SpeechDevice {
  const DeviceSpeech._({required this.available});
  static const _asks = MethodChannel('dear_day/speech'), _hears = EventChannel('dear_day/speech/heard');

  @override
  final bool available;

  static Future<bool> _ask(String what) async {
    try {
      return await _asks.invokeMethod<bool>(what) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<DeviceSpeech> start() async => DeviceSpeech._(available: await _ask('available'));

  @override
  Stream<Heard> listen() {
    StreamSubscription<Object?>? device;
    late final StreamController<Heard> ear;
    // Not an async* function: that would stop the microphone only when the next sound arrives.
    Future<void> stop() async {
      final on = device;
      device = null;
      await on?.cancel();
    }

    void hear(Heard heard) {
      if (ear.isClosed) return;
      ear.add(heard);
      if (heard is! Trouble && !(heard is Words && heard.done)) return;
      ear.close();
      stop();
    }

    ear = StreamController(
      onListen: () => device = _hears.receiveBroadcastStream().listen((what) {
        if (_read(what) case final heard?) hear(heard);
      }, onError: (_) => hear(const Trouble(SpeechTrouble.other))),
      onCancel: stop,
    );
    return ear.stream;
  }

  static Heard? _read(Object? what) => switch (what) {
    {'words': final String words} => Words(words, done: what['done'] == true),
    {'level': final num level} => Loudness(level.toDouble().clamp(0, 1)),
    {'trouble': final String why} => Trouble(SpeechTrouble.values.asNameMap()[why] ?? SpeechTrouble.other),
    _ => null,
  };

  @override
  Future<bool> fetchPackage() => _ask('fetch');
}

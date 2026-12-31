import 'package:dear_day/core/speech.dart';
import 'package:dear_day/core/speech_device.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final android = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const asks = MethodChannel('dear_day/speech'), hears = EventChannel('dear_day/speech/heard');

  void answer(Object? Function(String method) reply) => android.setMockMethodCallHandler(asks, (call) async => reply(call.method));
  tearDown(() {
    android.setMockMethodCallHandler(asks, null);
    android.setMockStreamHandler(hears, null);
  });

  String told(Heard h) => switch (h) {
    Words(:final text, :final done) => '$text${done ? '.' : ''}',
    Loudness(:final level) => level.toStringAsFixed(2),
    Trouble(:final why) => why.name,
  };

  test('asks once whether the device understands speech by itself', () async {
    answer((m) => m == 'available');
    expect((await DeviceSpeech.start()).available, isTrue);
    answer((m) => false);
    expect((await DeviceSpeech.start()).available, isFalse);
  });
  test('a device that cannot be asked has no speech', () async {
    expect((await DeviceSpeech.start()).available, isFalse);
    answer((m) => throw PlatformException(code: 'broken'));
    expect((await DeviceSpeech.start()).available, isFalse);
  });

  test('words, loudness and trouble arrive in order, and nothing after the last words', () async {
    answer((m) => true);
    android.setMockStreamHandler(
      hears,
      MockStreamHandler.inline(
        onListen: (_, events) {
          for (final e in [
            {'level': .5},
            {'level': 3.0},
            {'words': 'two'},
            {'something': 'new'},
            {'words': 'two hundred', 'done': true},
            {'words': 'late'},
          ]) {
            events.success(e);
          }
        },
      ),
    );
    final heard = await (await DeviceSpeech.start()).listen().map(told).toList();
    expect(heard, ['0.50', '1.00', 'two', 'two hundred.']);
  });

  test('every trouble of the device has a name, and an unknown one is "other"', () async {
    answer((m) => true);
    for (final (sent, name) in [
      ('nothingHeard', 'nothingHeard'),
      ('notAllowed', 'notAllowed'),
      ('noPackage', 'noPackage'),
      ('other', 'other'),
      ('who knows', 'other'),
    ]) {
      android.setMockStreamHandler(hears, MockStreamHandler.inline(onListen: (_, events) => events.success({'trouble': sent})));
      expect(await (await DeviceSpeech.start()).listen().map(told).toList(), [name]);
    }
    android.setMockStreamHandler(hears, MockStreamHandler.inline(onListen: (_, events) => events.error(code: 'broken')));
    expect(await (await DeviceSpeech.start()).listen().map(told).toList(), ['other']);
  });

  test('no longer listening tells the device to stop', () async {
    answer((m) => true);
    var stopped = 0;
    android.setMockStreamHandler(hears, MockStreamHandler.inline(onListen: (_, events) {}, onCancel: (_) => stopped++));
    final ear = (await DeviceSpeech.start()).listen().listen((_) {});
    await pumpEventQueue();
    await ear.cancel();
    expect(stopped, 1);
  });

  test('getting the package is false when the device refuses', () async {
    answer((m) => true);
    final device = await DeviceSpeech.start();
    expect(await device.fetchPackage(), isTrue);
    answer((m) => throw PlatformException(code: 'no'));
    expect(await device.fetchPackage(), isFalse);
  });
}

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dear_day/app/app.dart';
import 'package:dear_day/app/demo.dart';
import 'package:dear_day/app/emoji.dart' show emojiIndex;
import 'package:dear_day/app/platform.dart';
import 'package:dear_day/app/state.dart';
import 'package:dear_day/core/backup_rules.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/core/reminders.dart';
import 'package:dear_day/core/speech.dart';
import 'package:dear_day/food/eyes.dart';
import 'package:dear_day/food/pictures.dart';
import 'package:dear_day/food/rules/dishes.dart';
import 'package:dear_day/food/rules/picture.dart';
import 'package:dear_day/food/sample_pictures.dart';
import 'package:dear_day/food/state.dart' show BuiltIn, builtInProvider, openBuiltIn;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The windows are tested as Windows, where Flutter makes controls smaller by itself unless it is told not to.
TargetPlatformVariant platformOf(String size) =>
    TargetPlatformVariant.only(windows.containsKey(size) ? TargetPlatform.windows : TargetPlatform.android);

const phone = Size(390, 844),
    smallPhone = Size(360, 640),
    tablet = Size(1180, 820),
    uprightTablet = Size(820, 1180),
    // A 7 to 5 screen of 2800 by 1980 pixels, at two display sizes.
    squareTablet = Size(
      1400,
      990,
    ),
    squareTabletZoomed = Size(1120, 792),
    desktop = Size(1440, 900);
const windows = {'desktop': desktop, 'small window': Size(900, 600)};

/// Tuesday 29 December 2026, the day in the approved samples.
DateTime tuesday(int hour, int minute) => DateTime(2026, 12, 29, hour, minute);

/// Remembers what it was asked to do instead of showing anything.
class FakeReminders implements ReminderDevice {
  List<Reminder> waiting = [];
  bool allow = true;
  int asked = 0;
  @override
  bool get available => true;
  @override
  Future<bool> allowed() async => allow;
  @override
  Future<bool> ask() async {
    asked++;
    return allow;
  }

  @override
  Future<void> sync(List<Reminder> wanted) async => waiting = wanted;
}

/// Hears what the test says.
class FakeSpeech implements SpeechDevice {
  @override
  bool available = false;
  bool fetched = false;
  StreamController<Heard>? _open;

  /// Whether the microphone is on.
  bool get listening => _open != null;
  void hear(Heard what) => _open!.add(what);

  @override
  Stream<Heard> listen() => (_open = StreamController<Heard>(onCancel: () => _open = null)).stream;
  @override
  Future<bool> fetchPackage() async => fetched = true;
}

/// A camera that sees what the test holds in front of it.
class FakePictures implements Pictures {
  @override
  bool camera = true;
  CameraTrouble? trouble;
  Uint8List? chosen, file;

  /// The camera that is on.
  FakeCamera? live;
  int opened = 0, asked = 0;

  @override
  Future<LiveCamera> open() async {
    asked++;
    if (trouble case final t?) throw t;
    opened++;
    return live = FakeCamera(this);
  }

  @override
  Future<Uint8List?> choose() async => chosen;
  @override
  Future<Uint8List?> chooseFile() async => file;
}

class FakeCamera implements LiveCamera {
  FakeCamera(this._from);
  final FakePictures _from;
  final _codes = StreamController<String>();
  void holdCode(String code) => _codes.add(code);

  @override
  Widget get view => const AspectRatio(
    aspectRatio: 4 / 3,
    child: ColoredBox(color: Color(0xFF336699)),
  );
  @override
  Stream<String> get codes => _codes.stream;
  @override
  Future<Uint8List> shoot() => paintBreakfast();
  @override
  Future<void> close() async => _from.live = null;
}

/// Gives the answers of the painted breakfast and counts.
class FakeEyes implements Eyes {
  final boxes = <Box>[];
  bool rested = true, broken = false;
  @override
  bool get open => !rested;
  @override
  Future<List<Dish>> look(Pixels picture, {Box box = Box.whole}) async {
    if (broken) throw StateError('no model');
    rested = false;
    boxes.add(box);
    return const SampleEyes().look(picture, box: box);
  }

  @override
  Future<void> rest() async => rested = true;
}

/// Reading all foods takes a moment, so every test of a file uses the same ones.
BuiltIn? _builtIn;

class App {
  App(this.tester, this.db, this.reminders, this.speech);
  final WidgetTester tester;
  final AppDatabase db;
  final FakeReminders reminders;
  final FakeSpeech speech;
  final pictures = FakePictures();
  final eyes = FakeEyes();
  late DateTime now;

  ProviderContainer get container => ProviderScope.containerOf(tester.element(find.byType(DearDayApp)));

  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> tap(Object what) async {
    final f = switch (what) {
      final Finder f => f,
      final String key => await _there(find.byKey(ValueKey(key)), find.byKey(ValueKey(key), skipOffstage: false)),
      _ => find.byWidget(what as Widget),
    };
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settle();
  }

  /// Lets happen what really takes time, such as work in the background.
  Future<void> wait([int milliseconds = 300]) async {
    for (var i = 0; i < milliseconds; i += 30) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 30));
    }
    await settle();
  }

  /// Picks an emoji in the open list. Its file is only read outside the test's own time.
  Future<void> pickEmoji(String emoji, String search) async {
    await tester.runAsync(() => container.read(emojiIndex.future));
    await settle();
    await tester.enterText(find.byType(TextField).last, search);
    await settle();
    await tap(find.text(emoji).last);
  }

  Future<void> tapText(String text) => tap(find.text(text).last);

  /// Scrolls a long page to what is far below on it, as its owner would.
  Future<Finder> _there(Finder shown, Finder anywhere) async {
    if (shown.evaluate().isEmpty && anywhere.evaluate().isNotEmpty) {
      await tester.ensureVisible(anywhere);
      await settle();
    }
    return shown;
  }

  Future<void> type(String key, String text) async {
    await tester.enterText(await _there(find.byKey(ValueKey(key)), find.byKey(ValueKey(key), skipOffstage: false)), text);
    await settle();
  }
}

bool _fontsLoaded = false;

/// The app's real fonts, so sizes and pictures match the device.
Future<void> loadFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  Future<ByteData> read(String path) async => ByteData.sublistView(await File(path).readAsBytes());
  await (FontLoader('Anek')..addFont(read('assets/fonts/AnekLatin.ttf'))).load();
  final icons = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(icons).existsSync()) await (FontLoader('MaterialIcons')..addFont(read(icons))).load();
  const emoji = '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf';
  if (File(emoji).existsSync()) await (FontLoader('Emoji')..addFont(read(emoji))).load();
}

/// Starts the app at a made-up time and size, filled with samples unless [samples] is false.
Future<App> startApp(
  WidgetTester tester, {
  Size size = phone,
  DateTime? now,
  double textScale = 1,
  bool samples = true,
  bool speech = false,
  double pixelRatio = 1,
  Backups? backups,
  EdgeInsets padding = const EdgeInsets.only(top: 24),
  Future<void> Function(AppDatabase db)? prepare,
}) async {
  await tester.runAsync(loadFonts);
  final view = tester.view;
  view.devicePixelRatio = pixelRatio;
  // How far a finger or pen may wobble before Android takes it for scrolling. Without this the tests allow more than twice as much.
  view.gestureSettings = ui.GestureSettings(physicalTouchSlop: 8 * pixelRatio);
  view.physicalSize = size * pixelRatio;
  view.padding = FakeViewPadding(top: padding.top * pixelRatio, bottom: padding.bottom * pixelRatio);
  view.viewPadding = view.padding;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  // A device that cannot read handwriting, unless the test says otherwise.
  final android = tester.binding.defaultBinaryMessenger;
  if (android.checkMockMessageHandler(SystemChannels.scribe.name, null)) {
    android.setMockMethodCallHandler(SystemChannels.scribe, (_) async => false);
    addTearDown(() => android.setMockMethodCallHandler(SystemChannels.scribe, null));
  }

  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(NativeDatabase.memory());
  final app = App(tester, db, FakeReminders(), FakeSpeech()..available = speech)..now = now ?? tuesday(8, 10);
  await tester.runAsync(() async {
    if (samples) await fillWithSamples(db, app.now);
    await prepare?.call(db);
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        platformProvider.overrideWithValue(
          AppPlatform(db: db, backups: backups, reminders: app.reminders, speech: app.speech, pictures: app.pictures, eyes: app.eyes),
        ),
        builtInProvider.overrideWith((ref) async {
          Uint8List file(String name) => File('assets/food/$name.gz').readAsBytesSync();
          return _builtIn ??= openBuiltIn((file('foods'), file('products')));
        }),
        nowSource.overrideWithValue(() => app.now),
      ],
      child: const DearDayApp(),
    ),
  );
  await app.settle();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
  return app;
}

Future<void> savePicture(WidgetTester tester, String path) => tester.runAsync(() async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final view = tester.view;
  final image = await layer.toImage(Offset.zero & view.physicalSize, pixelRatio: 1);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(data!.buffer.asUint8List());
});

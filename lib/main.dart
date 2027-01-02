import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/demo.dart';
import 'app/pen.dart';
import 'app/platform.dart';
import 'app/state.dart';
import 'core/settings.dart';

/// Set only when the preview is built. The installed app always starts empty.
const demo = bool.fromEnvironment('DEMO');

Future<void> main() async {
  PenBinding();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Anek Latin'], await rootBundle.loadString('assets/licences/AnekLatin-OFL.txt'));
    yield LicenseEntryWithLineBreaks(['emojibase'], await rootBundle.loadString('assets/licences/emojibase-MIT.txt'));
    yield LicenseEntryWithLineBreaks(['Built-in foods'], await rootBundle.loadString('assets/licences/foods.txt'));
    yield LicenseEntryWithLineBreaks(['Photo model'], await rootBundle.loadString('assets/licences/photo-model.txt'));
    yield LicenseEntryWithLineBreaks(['ONNX Runtime'], await rootBundle.loadString('assets/licences/onnxruntime.txt'));
  });
  await _keepPhonesUpright();
  final AppPlatform platform;
  try {
    platform = await openPlatform();
    if (demo) await fillWithSamples(platform.db, DateTime.now());
    final settings = SettingsStore(platform.db);
    if (!(await settings.read()).containsKey(SettingsStore.firstOpened)) {
      await settings.write({SettingsStore.firstOpened: DateTime.now().toIso8601String()});
    }
  } catch (e) {
    runApp(_CannotOpen('$e'));
    return;
  }
  runApp(ProviderScope(overrides: [platformProvider.overrideWithValue(platform)], child: const DearDayApp()));
}

/// Phones stay upright. Tablets turn both ways.
Future<void> _keepPhonesUpright() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  final display = PlatformDispatcher.instance.displays.first;
  if (display.size.shortestSide / display.devicePixelRatio < 600) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
}

/// Shown instead of an empty app, so nobody thinks their entries are gone.
class _CannotOpen extends StatelessWidget {
  const _CannotOpen(this.why);
  final String why;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SelectableText(
            'Dear Day could not open its data. Nothing was deleted.\n\n'
            'Close the app and open it again. If this keeps happening, do not uninstall it, because that would delete your entries.\n\n$why',
          ),
        ),
      ),
    ),
  );
}

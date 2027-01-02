import 'package:drift/wasm.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:sqlite3/wasm.dart';

import '../core/db/database.dart';
import 'platform.dart';

/// The browser preview keeps everything in memory and forgets it when closed.
/// `tool/build_preview.sh` adds the two files that are fetched here.
Future<AppPlatform> openPlatform() async {
  setUrlStrategy(null); // the preview page's address belongs to its host
  final emoji = FontLoader('Emoji')..addFont(rootBundle.load('preview/emoji.ttf'));
  await emoji.load();
  final sqlite = await WasmSqlite3.loadFromUrl(Uri.parse('assets/preview/sqlite3.wasm'));
  sqlite.registerVirtualFileSystem(InMemoryFileSystem(), makeDefault: true);
  return AppPlatform(db: AppDatabase(WasmDatabase.inMemory(sqlite)));
}

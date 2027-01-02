import 'dart:io';

import 'package:dear_day/app/settings_page.dart';
import 'package:flutter_test/flutter_test.dart';

/// The number in Settings, in the finished files and in the notes of a release must be the same. The workflow compares it with the tag.
void main() {
  final version = RegExp(r'^version: (\d+\.\d+\.\d+)\+(\d+)$', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())!;

  test('Settings shows the version of the finished files', () => expect(appVersion, version[1]));

  test('this version has its notes', () {
    final notes = File('docs/releases/${version[1]}.md');
    expect(notes.existsSync(), isTrue);
    expect(notes.readAsStringSync(), contains('Dear Day ${version[1]}'));
  });
}

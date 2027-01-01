import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

String _column(int i) => i < 26 ? String.fromCharCode(65 + i) : '${_column(i ~/ 26 - 1)}${_column(i % 26)}';
String _safe(String t) => t.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

/// A workbook laid out like the Indian recipe file, with made-up food. The real one never comes into the repository.
Uint8List recipeSheet(List<Map<String, Object?>> rows, {bool inline = false}) {
  final heads = {for (final r in rows) ...r.keys}.toList(), texts = <String>[];
  String cell(int column, int row, Object? value) {
    final at = '${_column(column)}$row';
    if (value == null) return '';
    if (value is num) return '<c r="$at"><v>$value</v></c>';
    if (inline) return '<c r="$at" t="inlineStr"><is><t>${_safe('$value')}</t></is></c>';
    if (!texts.contains('$value')) texts.add('$value');
    return '<c r="$at" s="1" t="s"><v>${texts.indexOf('$value')}</v></c>';
  }

  final sheet = [
    for (final (i, row) in [if (heads.isNotEmpty) Map.fromIterables(heads, heads), ...rows].indexed)
      '<row r="${i + 1}" spans="1:${heads.length}">${[for (final (c, h) in heads.indexed) cell(c, i + 1, row[h])].join()}</row>',
  ].join();
  const top = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\r\n',
      space = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
  final files = {
    'xl/worksheets/sheet1.xml': '$top<worksheet xmlns="$space"><sheetData>$sheet</sheetData></worksheet>',
    if (!inline)
      'xl/sharedStrings.xml':
          '$top<sst xmlns="$space">${[for (final t in texts) '<si><t xml:space="preserve">${_safe(t)}</t></si>'].join()}</sst>',
  };
  final book = Archive();
  files.forEach((name, text) => book.addFile(ArchiveFile.bytes(name, utf8.encode(text))));
  return ZipEncoder().encodeBytes(book);
}

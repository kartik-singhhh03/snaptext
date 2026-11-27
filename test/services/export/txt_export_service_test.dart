import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:snaptext/services/export/export_models.dart';
import 'package:snaptext/services/export/txt_export_service.dart';

void main() {
  late Directory tempDir;
  late TxtExportService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('snaptext_txt_');
    service = TxtExportService(temporaryDirectory: () => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('English export preserves newlines', () async {
    final content = ExportContent(
      title: 'English Doc',
      bodyText: 'Line one\nLine two\n',
    );
    final file = await service.exportToFile(content);
    final text = await File(file.path).readAsString(encoding: utf8);
    expect(text, contains('English Doc'));
    expect(text, contains('Line one\nLine two'));
  });

  test('Hindi Unicode export', () async {
    const hindi = 'नमस्ते भारत।\nमेरा नाम राहुल है।';
    final content = ExportContent(title: 'हिंदी', bodyText: hindi);
    final file = await service.exportToFile(content);
    final text = await File(file.path).readAsString(encoding: utf8);
    expect(text, contains('नमस्ते भारत।'));
    expect(text, contains('मेरा नाम राहुल है।'));
    expect(text.contains('?'), isFalse);
  });

  test('mixed language and multipage ordering when body empty', () async {
    final content = const ExportContent(
      title: 'Mixed',
      bodyText: '',
      pageTexts: ['Hello', 'नमस्ते', 'Page three'],
    );
    final built = service.buildText(content);
    expect(built.indexOf('Hello'), lessThan(built.indexOf('नमस्ते')));
    expect(built.indexOf('नमस्ते'), lessThan(built.indexOf('Page three')));
    expect(built, contains('--- Page 2 ---'));
  });

  test('empty document writes placeholder', () {
    final text = service.buildText(
      const ExportContent(title: 'Empty', bodyText: ''),
    );
    expect(text, contains('(No text)'));
  });

  test('unsaved body wins over page texts', () {
    final text = service.buildText(
      const ExportContent(
        title: 'T',
        bodyText: 'Edited unsaved body',
        pageTexts: ['Old page OCR'],
      ),
    );
    expect(text, contains('Edited unsaved body'));
    expect(text.contains('Old page OCR'), isFalse);
  });

  test('duplicate filenames get suffix', () async {
    final first = await service.exportToFile(
      const ExportContent(title: 'Same', bodyText: 'a'),
    );
    final second = await service.exportToFile(
      const ExportContent(title: 'Same', bodyText: 'b'),
    );
    expect(p.basename(first.path), 'Same.txt');
    expect(p.basename(second.path), 'Same_2.txt');
  });
}

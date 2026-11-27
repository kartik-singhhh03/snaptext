import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:snaptext/services/export/export_models.dart';
import 'package:snaptext/services/export/pdf_export_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late PdfExportService service;
  late String projectRoot;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('snaptext_pdf_');
    projectRoot = Directory.current.path;

    Future<ByteData> loadAsset(String asset) async {
      final file = File(p.join(projectRoot, asset));
      final bytes = await file.readAsBytes();
      return ByteData.view(Uint8List.fromList(bytes).buffer);
    }

    service = PdfExportService(
      temporaryDirectory: () => tempDir,
      loadAsset: loadAsset,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('creates a valid PDF with title and English text', () async {
    final file = await service.exportToFile(
      const ExportContent(
        title: 'Invoice',
        bodyText: 'Hello SnapText PDF export.\nSecond line.',
      ),
    );
    expect(file.format, ExportFormat.textPdf);
    final bytes = await File(file.path).readAsBytes();
    expect(bytes.length, greaterThan(100));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    final asString = String.fromCharCodes(bytes);
    expect(
      asString.contains('Invoice') || asString.contains('SnapText'),
      isTrue,
    );
  });

  test('long document paginates without throwing', () async {
    final longBody = List.generate(
      80,
      (i) => 'Paragraph $i — ${'word ' * 20}',
    ).join('\n\n');
    final bytes = await service.buildPdfBytes(
      ExportContent(title: 'Long Doc', bodyText: longBody),
    );
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(1000));
  });

  test('Hindi content embeds without throwing', () async {
    const hindi = '''
नमस्ते भारत।
मेरा नाम राहुल है।
यह एक हिंदी OCR और PDF परीक्षण है।
कृपया परीक्षा केंद्र पर समय से पहुँचें।
क्षत्रिय, प्रज्ञा, हिन्दी, विद्यालय, दृष्टि।
श्रद्धा, संयुक्ताक्षर और त्रुटियाँ।
''';
    final bytes = await service.buildPdfBytes(
      const ExportContent(title: 'हिंदी दस्तावेज़', bodyText: hindi),
    );
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(500));
    expect(PdfExportService.containsDevanagari(hindi), isTrue);
  });

  test('mixed language and multipage source ordering', () async {
    final bytes = await service.buildPdfBytes(
      const ExportContent(
        title: 'Mixed',
        bodyText: '',
        pageTexts: ['English page', 'हिंदी पृष्ठ', 'Third'],
      ),
    );
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('empty document still yields PDF', () async {
    final bytes = await service.buildPdfBytes(
      const ExportContent(title: 'Empty', bodyText: ''),
    );
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('blank title falls back to generated title', () async {
    final content = ExportContent(
      title: 'Untitled document',
      bodyText: 'Body',
      createdAt: DateTime.utc(2026, 3, 15, 10),
    );
    expect(content.resolvedTitle, 'SnapText scan 2026-03-15');
    final file = await service.exportToFile(content);
    expect(p.basename(file.path), contains('SnapText_scan_2026-03-15'));
  });

  test('special characters in title are sanitized in filename', () async {
    final file = await service.exportToFile(
      const ExportContent(
        title: 'Report: Q1/2026?*',
        bodyText: 'Safe',
      ),
    );
    expect(p.basename(file.path), isNot(contains(':')));
    expect(p.basename(file.path), isNot(contains('/')));
    expect(p.basename(file.path), isNot(contains('?')));
  });

  test('font loading failure surfaces ExportException', () async {
    final broken = PdfExportService(
      temporaryDirectory: () => tempDir,
      loadAsset: (_) async => throw Exception('missing font'),
    );
    expect(
      () => broken.buildPdfBytes(
        const ExportContent(title: 'X', bodyText: 'Y'),
      ),
      throwsA(isA<ExportException>()),
    );
  });
}
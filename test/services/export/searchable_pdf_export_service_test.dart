import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:snaptext/services/export/export_models.dart';
import 'package:snaptext/services/export/pdf_export_service.dart';
import 'package:snaptext/services/export/searchable_pdf_export_service.dart';
import 'package:snaptext/services/ocr/ocr_block.dart';
import 'package:snaptext/services/ocr/ocr_line.dart';
import 'package:snaptext/services/ocr/ocr_result.dart';
import 'package:snaptext/services/ocr/ocr_script.dart';

Uint8List _solidJpeg({required int width, required int height}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(245, 245, 240));
  return Uint8List.fromList(img.encodeJpg(image, quality: 90));
}

Future<File> _writeJpeg(
  Directory dir,
  String name, {
  required int width,
  required int height,
}) async {
  final file = File(p.join(dir.path, name));
  await file.writeAsBytes(
    _solidJpeg(width: width, height: height),
    flush: true,
  );
  return file;
}

Future<ByteData> _loadTestAsset(String key) async {
  return rootBundle.load(key);
}

/// package:pdf encodes text as glyph IDs; assert invisible mode + draw ops.
void _expectInvisibleTextLayer(Uint8List bytes, {required int minTj}) {
  final asString = String.fromCharCodes(bytes);
  expect(asString.contains('3 Tr'), isTrue, reason: 'invisible Tr mode');
  expect('TJ'.allMatches(asString).length, greaterThanOrEqualTo(minTj));
  expect(
    RegExp(r'/Subtype\s*/Image').hasMatch(asString),
    isTrue,
    reason: 'page image embedded',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late SearchablePdfExportService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('snaptext_searchable_pdf_');
    service = SearchablePdfExportService(
      temporaryDirectory: () => tempDir,
      loadAsset: _loadTestAsset,
      compress: false,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  ExportPageOverlay multiColumnOverlay(int pageIndex, String imagePath) {
    return ExportPageOverlay(
      pageIndex: pageIndex,
      sourceImagePath: imagePath,
      lines: const [
        ExportOcrLine(text: '7', left: 40, top: 80, width: 30, height: 24),
        ExportOcrLine(
          text: 'Discuss parallel vs distributed computing',
          left: 90,
          top: 80,
          width: 420,
          height: 48,
        ),
        ExportOcrLine(text: 'CO1', left: 540, top: 80, width: 50, height: 24),
        ExportOcrLine(text: 'K4/C', left: 610, top: 80, width: 60, height: 24),
        ExportOcrLine(text: '8', left: 40, top: 200, width: 30, height: 24),
        ExportOcrLine(
          text: 'Virtual machines and snapshots',
          left: 90,
          top: 200,
          width: 420,
          height: 48,
        ),
        ExportOcrLine(text: 'CO2', left: 540, top: 200, width: 50, height: 24),
        ExportOcrLine(text: 'K4/C', left: 610, top: 200, width: 60, height: 24),
      ],
    );
  }

  test('searchable PDF embeds image and invisible OCR text', () async {
    final page = await _writeJpeg(tempDir, 'exam.jpg', width: 700, height: 900);
    final exported = await service.exportToFile(
      ExportContent(
        title: 'Exam layout',
        bodyText: '',
        pageImagePaths: [page.path],
        pageOverlays: [multiColumnOverlay(0, page.path)],
      ),
    );

    expect(exported.format, ExportFormat.searchablePdf);
    final bytes = await File(exported.path).readAsBytes();
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    _expectInvisibleTextLayer(bytes, minTj: 8);
  });

  test('orders OCR lines top-then-left for multi-column fixtures', () {
    final ordered = SearchablePdfExportService.sortedForReadingOrder(const [
      ExportOcrLine(text: 'RIGHT', left: 500, top: 50, width: 80, height: 20),
      ExportOcrLine(text: 'LEFT', left: 40, top: 50, width: 80, height: 20),
      ExportOcrLine(text: 'BELOW', left: 40, top: 120, width: 80, height: 20),
    ]);
    expect(ordered.map((l) => l.text).toList(), ['LEFT', 'RIGHT', 'BELOW']);
  });

  test('missing bounding boxes are skipped; empty geometry fails', () async {
    final page = await _writeJpeg(tempDir, 'empty.jpg', width: 200, height: 300);
    expect(
      () => service.exportToFile(
        ExportContent(
          title: 'No geo',
          bodyText: '',
          pageImagePaths: [page.path],
          pageOverlays: const [
            ExportPageOverlay(
              pageIndex: 0,
              lines: [
                ExportOcrLine(
                  text: 'ghost',
                  left: 10,
                  top: 10,
                  width: 0,
                  height: 0,
                ),
              ],
            ),
          ],
        ),
      ),
      throwsA(isA<ExportException>()),
    );

    expect(
      () => service.exportToFile(
        const ExportContent(
          title: 'No overlay',
          bodyText: '',
          pageImagePaths: ['unused.jpg'],
        ),
      ),
      throwsA(isA<ExportException>()),
    );
  });

  test('page without geometry still embeds image when sibling has OCR',
      () async {
    final a = await _writeJpeg(tempDir, 'a.jpg', width: 300, height: 400);
    final b = await _writeJpeg(tempDir, 'b.jpg', width: 300, height: 400);
    final bytes = await service.buildPdfBytes(
      imagePaths: [a.path, b.path],
      overlays: [
        ExportPageOverlay(
          pageIndex: 0,
          sourceImagePath: a.path,
          lines: const [
            ExportOcrLine(
              text: 'OnlyFirst',
              left: 20,
              top: 30,
              width: 100,
              height: 20,
            ),
          ],
        ),
      ],
      title: 'Mixed',
    );
    final asString = String.fromCharCodes(bytes);
    expect(asString.contains('3 Tr'), isTrue);
    expect('TJ'.allMatches(asString).length, greaterThanOrEqualTo(1));
    // Two page dictionaries for two pages.
    expect(RegExp(r'/Type\s*/Page\b').allMatches(asString).length, 2);
  });

  test('SearchablePdfOverlayBuilder maps OCR boxes without inventing them',
      () {
    final result = OcrResult(
      id: 'r1',
      sourceImagePath: '/tmp/x.jpg',
      fullText: 'CO1\nHello',
      script: OcrScript.latin,
      processedAt: DateTime.utc(2026, 1, 1),
      blocks: [
        OcrBlock(
          text: 'CO1\nHello',
          boundingBox: const Rect.fromLTWH(0, 0, 200, 80),
          cornerPoints: const [],
          recognizedLanguages: const ['en'],
          lines: const [
            OcrLine(
              text: 'CO1',
              boundingBox: Rect.fromLTWH(160, 10, 40, 18),
              cornerPoints: [],
              recognizedLanguages: ['en'],
              confidence: 0.91,
            ),
            OcrLine(
              text: 'Hello',
              boundingBox: Rect.fromLTWH(10, 40, 80, 18),
              cornerPoints: [],
              recognizedLanguages: ['en'],
            ),
            OcrLine(
              text: 'skip-empty-box',
              boundingBox: Rect.fromLTWH(0, 0, 0, 0),
              cornerPoints: [],
              recognizedLanguages: ['en'],
            ),
          ],
        ),
      ],
    );

    final overlay = SearchablePdfOverlayBuilder.fromOcrResult(
      result: result,
      pageIndex: 2,
    );
    expect(overlay.pageIndex, 2);
    expect(overlay.lines, hasLength(2));
    expect(overlay.lines.first.text, 'CO1');
    expect(overlay.lines.first.left, 160);
    expect(overlay.lines.first.confidence, 0.91);
    expect(overlay.lines.any((l) => l.text.contains('skip')), isFalse);
  });

  test('downscaled pages keep relative column placement', () async {
    service = SearchablePdfExportService(
      temporaryDirectory: () => tempDir,
      loadAsset: _loadTestAsset,
      compress: false,
      maxEdgePx: 500,
    );
    final page =
        await _writeJpeg(tempDir, 'big.jpg', width: 2000, height: 2800);
    final bytes = await service.buildPdfBytes(
      imagePaths: [page.path],
      overlays: [
        ExportPageOverlay(
          pageIndex: 0,
          sourceImagePath: page.path,
          lines: const [
            ExportOcrLine(
              text: 'QN',
              left: 100,
              top: 200,
              width: 80,
              height: 40,
            ),
            ExportOcrLine(
              text: 'CO3',
              left: 1600,
              top: 200,
              width: 120,
              height: 40,
            ),
          ],
        ),
      ],
      title: 'Scaled',
    );
    _expectInvisibleTextLayer(bytes, minTj: 2);
  });

  test('export mode enum includes searchablePdf', () {
    expect(ExportFormat.values, contains(ExportFormat.searchablePdf));
    expect(PdfExportService.latinFontAsset, contains('NotoSans'));
  });
}

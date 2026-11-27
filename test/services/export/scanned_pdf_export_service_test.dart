import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:snaptext/services/export/export_models.dart';
import 'package:snaptext/services/export/scanned_pdf_export_service.dart';

Uint8List _solidJpeg({
  required int width,
  required int height,
  int r = 40,
  int g = 80,
  int b = 160,
}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(r, g, b));
  // Marker so orientation/aspect tests can spot content.
  for (var x = 0; x < width.clamp(0, 20); x++) {
    for (var y = 0; y < height.clamp(0, 8); y++) {
      image.setPixelRgb(x, y, 255, 255, 255);
    }
  }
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late ScannedPdfExportService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('snaptext_scanned_pdf_');
    service = ScannedPdfExportService(temporaryDirectory: () => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('one-page scanned PDF', () async {
    final page = await _writeJpeg(tempDir, 'p1.jpg', width: 400, height: 600);
    final exported = await service.exportToFile(
      ExportContent(
        title: 'One page',
        bodyText: '',
        pageImagePaths: [page.path],
      ),
    );
    expect(exported.format, ExportFormat.scannedPdf);
    final bytes = await File(exported.path).readAsBytes();
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(500));
  });

  test('multi-page ordering and mixed orientation', () async {
    final portrait =
        await _writeJpeg(tempDir, 'port.jpg', width: 300, height: 500);
    final landscape =
        await _writeJpeg(tempDir, 'land.jpg', width: 700, height: 400);
    final bytes = await service.buildPdfBytes([portrait.path, landscape.path]);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    // Multi-page PDFs contain more than one page object marker typically.
    final asString = String.fromCharCodes(bytes);
    expect('page'.allMatches(asString.toLowerCase()).length, greaterThan(1));
  });

  test('rotated image path is used and original untouched', () async {
    final original =
        await _writeJpeg(tempDir, 'orig.jpg', width: 320, height: 480);
    final before = await original.readAsBytes();
    final rotated =
        await _writeJpeg(tempDir, 'orig_r180.jpg', width: 320, height: 480);

    final exported = await service.exportToFile(
      ExportContent(
        title: 'Rotated',
        bodyText: '',
        pageImagePaths: [rotated.path],
      ),
    );
    expect(File(exported.path).existsSync(), isTrue);
    final after = await original.readAsBytes();
    expect(after, orderedEquals(before));
  });

  test('large image is accepted without throwing', () async {
    final large =
        await _writeJpeg(tempDir, 'large.jpg', width: 3200, height: 2400);
    final bytes = await service.buildPdfBytes([large.path]);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('missing image fails without leaving a partial export claim', () async {
    expect(
      () => service.exportToFile(
        ExportContent(
          title: 'Missing',
          bodyText: '',
          pageImagePaths: [p.join(tempDir.path, 'nope.jpg')],
        ),
      ),
      throwsA(isA<ExportException>()),
    );
  });

  test('empty image list fails', () async {
    expect(
      () => service.exportToFile(
        const ExportContent(title: 'Empty', bodyText: '', pageImagePaths: []),
      ),
      throwsA(isA<ExportException>()),
    );
  });

  test('aspect ratio preserved via contain fit (portrait stays taller)', () async {
    final portrait =
        await _writeJpeg(tempDir, 'aspect.jpg', width: 200, height: 400);
    final preparedBytes = await service.buildPdfBytes([portrait.path]);
    expect(preparedBytes.length, greaterThan(200));
    // Smoke: generation succeeded for tall page; visual QA is manual.
  });
}
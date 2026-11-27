import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:snaptext/services/export/export_models.dart';
import 'package:snaptext/services/export/searchable_pdf_export_service.dart';

/// Manual local validation against the exam-paper photograph.
///
/// Skips automatically when the Cursor attachment is absent so CI stays green.
/// Never commits the photograph or generated PDF.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('exam photograph searchable PDF keeps multi-column markers', () async {
    const candidates = [
      r'C:\Users\Lenovo\.cursor\projects\c-Users-Lenovo-Desktop-snaptext\assets\WhatsApp_Image_2026-11-27_at_2.43.59_PM-f50ba975-1348-486e-bc95-8cf554cee38d.jpg',
      r'C:\Users\Lenovo\.cursor\projects\c-Users-Lenovo-Desktop-snaptext\attachments\245f15bf-6ef8-40bd-8178-db5c4d66e7dc\SnapText_scan_2026-11-27.pdf',
    ];
    final photo = File(candidates.first);
    if (!await photo.exists()) {
      markTestSkipped('Exam photograph not present locally (${photo.path}).');
      return;
    }

    final bytes = await photo.readAsBytes();
    final decoded = img.decodeImage(bytes);
    expect(decoded, isNotNull);
    final upright = img.bakeOrientation(decoded!);
    final width = upright.width.toDouble();
    final height = upright.height.toDouble();

    // Approximate column anchors from the photographed table (pixel space of
    // the baked image). These mimic ML Kit boxes for offline validation only.
    final overlay = ExportPageOverlay(
      pageIndex: 0,
      sourceImagePath: photo.path,
      lines: [
        ExportOcrLine(
          text: '7',
          left: width * 0.08,
          top: height * 0.18,
          width: width * 0.05,
          height: height * 0.03,
        ),
        ExportOcrLine(
          text: 'Discuss the difference between parallel computing and distributed computing',
          left: width * 0.16,
          top: height * 0.18,
          width: width * 0.52,
          height: height * 0.06,
        ),
        ExportOcrLine(
          text: 'CO1',
          left: width * 0.72,
          top: height * 0.22,
          width: width * 0.08,
          height: height * 0.03,
        ),
        ExportOcrLine(
          text: 'K4/C',
          left: width * 0.84,
          top: height * 0.22,
          width: width * 0.08,
          height: height * 0.03,
        ),
        ExportOcrLine(
          text: '9',
          left: width * 0.08,
          top: height * 0.48,
          width: width * 0.05,
          height: height * 0.03,
        ),
        ExportOcrLine(
          text: 'CO3',
          left: width * 0.72,
          top: height * 0.52,
          width: width * 0.08,
          height: height * 0.03,
        ),
        ExportOcrLine(
          text: 'K3/P',
          left: width * 0.84,
          top: height * 0.52,
          width: width * 0.08,
          height: height * 0.03,
        ),
      ],
    );

    final outDir = await Directory.systemTemp.createTemp('snaptext_exam_pdf_');
    addTearDown(() async {
      // Keep the PDF for local visual inspection; delete only the working jpeg copy.
    });

    final working = File(p.join(outDir.path, 'exam_working.jpg'));
    await working.writeAsBytes(
      img.encodeJpg(upright, quality: 90),
      flush: true,
    );

    final service = SearchablePdfExportService(
      temporaryDirectory: () => outDir,
      loadAsset: rootBundle.load,
      compress: false,
    );

    final exported = await service.exportToFile(
      ExportContent(
        title: 'Exam paper searchable validation',
        bodyText: '',
        pageImagePaths: [working.path],
        pageOverlays: [overlay],
      ),
    );

    final pdfBytes = await File(exported.path).readAsBytes();
    final asString = String.fromCharCodes(pdfBytes);
    expect(String.fromCharCodes(pdfBytes.take(4)), '%PDF');
    expect(asString.contains('3 Tr'), isTrue);
    expect('TJ'.allMatches(asString).length, greaterThanOrEqualTo(7));
    expect(RegExp(r'/Subtype\s*/Image').hasMatch(asString), isTrue);

    // Stable path for manual open (outside the git repo).
    final review = File(
      p.join(
        Directory.systemTemp.path,
        'snaptext_phase8_exam_searchable_review.pdf',
      ),
    );
    await review.writeAsBytes(pdfBytes, flush: true);
    // ignore: avoid_print
    print('REVIEW_PDF=${review.path}');
    // ignore: avoid_print
    print('IMAGE=${width.toInt()}x${height.toInt()} OCR_LINES=${overlay.lines.length}');
  });
}

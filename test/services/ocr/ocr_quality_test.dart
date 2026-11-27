import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/ocr/ocr_block.dart';
import 'package:snaptext/services/ocr/ocr_line.dart';
import 'package:snaptext/services/ocr/ocr_result.dart';
import 'package:snaptext/services/ocr/ocr_script.dart';
import 'package:snaptext/services/ocr/quality/ocr_quality.dart';

OcrLine _line(String text, {double? confidence}) => OcrLine(
      text: text,
      boundingBox: const Rect.fromLTWH(0, 0, 40, 12),
      cornerPoints: const [],
      recognizedLanguages: const [],
      confidence: confidence,
    );

void main() {
  test('null confidence becomes review recommended', () {
    expect(
      OcrQualityAssessor.forLine(_line('Hello')),
      OcrQualityLabel.reviewRecommended,
    );
  });

  test('high confidence looks clear', () {
    expect(
      OcrQualityAssessor.forLine(_line('Hello', confidence: 0.9)),
      OcrQualityLabel.looksClear,
    );
  });

  test('page summary mentions review count', () {
    final result = OcrResult(
      id: '1',
      sourceImagePath: '/tmp/a.jpg',
      fullText: 'A\nB',
      script: OcrScript.latin,
      processedAt: DateTime(2026),
      blocks: [
        OcrBlock(
          text: 'A\nB',
          boundingBox: const Rect.fromLTWH(0, 0, 40, 30),
          cornerPoints: const [],
          recognizedLanguages: const [],
          lines: [
            _line('A', confidence: 0.2),
            _line('B', confidence: 0.9),
          ],
        ),
      ],
    );
    final q = OcrQualityAssessor.assessResult(result);
    expect(OcrQualityAssessor.pageSummary(q), contains('1 line'));
  });
}

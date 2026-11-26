import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/ocr/ocr_block.dart';
import 'package:snaptext/services/ocr/ocr_line.dart';
import 'package:snaptext/services/ocr/ocr_result.dart';
import 'package:snaptext/services/ocr/ocr_script.dart';

void main() {
  test('OcrResult preserves Unicode fullText and empty detection', () {
    const hindi = 'नमस्ते दुनिया';
    final result = OcrResult(
      id: '1',
      sourceImagePath: '/tmp/a.jpg',
      fullText: hindi,
      script: OcrScript.devanagari,
      processedAt: DateTime.utc(2026, 1, 1),
      blocks: const [],
    );

    expect(result.fullText, hindi);
    expect(result.isEmpty, isFalse);
    expect(result.copyWith(fullText: '').isEmpty, isTrue);
  });

  test('OcrBlock and OcrLine map geometry without fabricating confidence', () {
    const line = OcrLine(
      text: 'Hello',
      boundingBox: Rect.fromLTWH(1, 2, 30, 10),
      cornerPoints: [],
      recognizedLanguages: ['en'],
    );
    const block = OcrBlock(
      text: 'Hello',
      boundingBox: Rect.fromLTWH(1, 2, 30, 10),
      cornerPoints: [],
      recognizedLanguages: ['en'],
      lines: [line],
    );

    expect(line.confidence, isNull);
    expect(line.angle, isNull);
    expect(block.lines.single.text, 'Hello');
    expect(block.boundingBox.left, 1);
  });

  test('empty OCR result is detected', () {
    final result = OcrResult(
      id: 'empty',
      sourceImagePath: '/tmp/b.jpg',
      fullText: '   \n',
      script: OcrScript.latin,
      processedAt: DateTime.now(),
      blocks: const [],
    );
    expect(result.isEmpty, isTrue);
  });
}

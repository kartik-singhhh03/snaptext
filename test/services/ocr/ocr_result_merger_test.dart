import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/ocr/ocr_block.dart';
import 'package:snaptext/services/ocr/ocr_line.dart';
import 'package:snaptext/services/ocr/ocr_result.dart';
import 'package:snaptext/services/ocr/ocr_result_merger.dart';
import 'package:snaptext/services/ocr/ocr_script.dart';

OcrResult result({
  required OcrScript script,
  required List<OcrLine> lines,
}) {
  return OcrResult(
    id: script.name,
    sourceImagePath: '/tmp/x.jpg',
    fullText: lines.map((l) => l.text).join('\n'),
    script: script,
    processedAt: DateTime.utc(2026, 1, 1),
    blocks: [
      OcrBlock(
        text: lines.map((l) => l.text).join('\n'),
        boundingBox: const Rect.fromLTWH(0, 0, 300, 200),
        cornerPoints: const [],
        recognizedLanguages: const [],
        lines: lines,
      ),
    ],
  );
}

OcrLine line(String text, double left, double top) {
  return OcrLine(
    text: text,
    boundingBox: Rect.fromLTWH(left, top, 100, 18),
    cornerPoints: const [],
    recognizedLanguages: const [],
  );
}

void main() {
  test('suppresses overlapping duplicate English lines', () {
    final latin = result(
      script: OcrScript.latin,
      lines: [line('Reporting time at exam centre', 10, 10)],
    );
    final deva = result(
      script: OcrScript.devanagari,
      lines: [line('Reporting time at exam centre', 12, 11)],
    );
    final merged = OcrResultMerger.merge(
      latin: latin,
      devanagari: deva,
      sourceImagePath: '/tmp/x.jpg',
    );
    expect(merged.script, OcrScript.auto);
    expect(
      'Reporting time at exam centre'
          .allMatches(merged.fullText)
          .length,
      1,
    );
  });

  test('keeps Hindi from Devanagari recognizer and English from Latin', () {
    final latin = result(
      script: OcrScript.latin,
      lines: [
        line('Important Note', 10, 10),
        line('?????? broken', 10, 40),
      ],
    );
    final deva = result(
      script: OcrScript.devanagari,
      lines: [
        line('Important Note', 10, 10),
        line('यह एक हिंदी वाक्य है।', 10, 40),
      ],
    );
    final merged = OcrResultMerger.merge(
      latin: latin,
      devanagari: deva,
      sourceImagePath: '/tmp/x.jpg',
    );
    expect(merged.fullText, contains('Important Note'));
    expect(merged.fullText, contains('यह एक हिंदी वाक्य है।'));
    expect(merged.fullText.contains('??????'), isFalse);
  });

  test('preserves reading order after merge', () {
    final latin = result(
      script: OcrScript.latin,
      lines: [
        line('Line B', 10, 50),
        line('Line A', 10, 10),
      ],
    );
    final deva = result(script: OcrScript.devanagari, lines: const []);
    final merged = OcrResultMerger.merge(
      latin: latin,
      devanagari: deva,
      sourceImagePath: '/tmp/x.jpg',
    );
    expect(
      merged.fullText.indexOf('Line A'),
      lessThan(merged.fullText.indexOf('Line B')),
    );
  });
}
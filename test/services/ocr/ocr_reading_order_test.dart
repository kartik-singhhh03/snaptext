import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/ocr/ocr_block.dart';
import 'package:snaptext/services/ocr/ocr_line.dart';
import 'package:snaptext/services/ocr/ocr_reading_order.dart';

OcrLine line(String text, double left, double top, {double w = 80, double h = 16}) {
  return OcrLine(
    text: text,
    boundingBox: Rect.fromLTWH(left, top, w, h),
    cornerPoints: const [],
    recognizedLanguages: const [],
  );
}

void main() {
  test('sorts lines top-to-bottom then left-to-right', () {
    final blocks = [
      OcrBlock(
        text: 'mixed',
        boundingBox: const Rect.fromLTWH(0, 0, 200, 120),
        cornerPoints: const [],
        recognizedLanguages: const [],
        lines: [
          line('9: bottom-ish', 10, 90),
          line('1: top', 10, 10),
          line('2: next', 10, 30),
        ],
      ),
    ];
    final text = OcrReadingOrder.fromBlocks(blocks);
    expect(text.indexOf('1: top'), lessThan(text.indexOf('2: next')));
    expect(text.indexOf('2: next'), lessThan(text.indexOf('9: bottom-ish')));
  });

  test('keeps same-row left-to-right order', () {
    final text = OcrReadingOrder.fromLines([
      line('right', 120, 10),
      line('left', 10, 12),
    ]);
    expect(text, 'left right');
  });

  test('empty blocks yield empty string', () {
    expect(OcrReadingOrder.fromBlocks(const []), '');
  });
}
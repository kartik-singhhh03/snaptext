import 'dart:math';
import 'dart:ui';

import 'ocr_line.dart';

/// A block of related text lines from recognition.
class OcrBlock {
  const OcrBlock({
    required this.text,
    required this.boundingBox,
    required this.cornerPoints,
    required this.recognizedLanguages,
    required this.lines,
  });

  final String text;
  final Rect boundingBox;
  final List<Point<int>> cornerPoints;
  final List<String> recognizedLanguages;
  final List<OcrLine> lines;
}

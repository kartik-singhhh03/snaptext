import 'dart:math';
import 'dart:ui';

/// One recognized line of text.
class OcrLine {
  const OcrLine({
    required this.text,
    required this.boundingBox,
    required this.cornerPoints,
    required this.recognizedLanguages,
    this.confidence,
    this.angle,
  });

  final String text;
  final Rect boundingBox;
  final List<Point<int>> cornerPoints;
  final List<String> recognizedLanguages;

  /// Android-only when provided by ML Kit; never fabricated.
  final double? confidence;

  /// Android-only when provided by ML Kit; never fabricated.
  final double? angle;
}

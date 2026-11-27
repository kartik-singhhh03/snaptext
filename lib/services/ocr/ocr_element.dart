import 'dart:math';
import 'dart:ui';

/// Word/element-level recognition unit when the engine provides it.
///
/// ML Kit exposes [TextElement] on Android with optional confidence.
/// Confidence is never fabricated — null means unavailable.
class OcrElement {
  const OcrElement({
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
  final double? confidence;
  final double? angle;
}

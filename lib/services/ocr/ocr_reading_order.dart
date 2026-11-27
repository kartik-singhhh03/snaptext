import 'dart:math';
import 'dart:ui';

import 'ocr_block.dart';
import 'ocr_line.dart';

/// Builds readable document text from OCR geometry.
///
/// Strategy (conservative):
/// 1. Prefer line-level boxes when present.
/// 2. Cluster lines into rows by vertical proximity.
/// 3. Sort rows top-to-bottom; sort lines in a row left-to-right.
/// 4. Join in-row lines with spaces; join rows with newlines.
///
/// This avoids trusting ML Kit's assembled [RecognizedText.text], which can
/// return blocks in an unusable order for some layouts.
abstract final class OcrReadingOrder {
  /// Rebuild text from mapped blocks/lines.
  static String fromBlocks(List<OcrBlock> blocks) {
    if (blocks.isEmpty) return '';

    final lines = <OcrLine>[];
    for (final block in blocks) {
      if (block.lines.isNotEmpty) {
        lines.addAll(block.lines.where((l) => l.text.trim().isNotEmpty));
      } else if (block.text.trim().isNotEmpty) {
        lines.add(
          OcrLine(
            text: block.text,
            boundingBox: block.boundingBox,
            cornerPoints: block.cornerPoints,
            recognizedLanguages: block.recognizedLanguages,
          ),
        );
      }
    }

    if (lines.isEmpty) return '';
    return fromLines(lines);
  }

  static String fromLines(List<OcrLine> lines) {
    if (lines.isEmpty) return '';
    if (lines.length == 1) return lines.first.text.trimRight();

    final heights = lines
        .map((l) => max(1.0, l.boundingBox.height))
        .toList(growable: false);
    heights.sort();
    final medianHeight = heights[heights.length ~/ 2];
    final rowThreshold = max(8.0, medianHeight * 0.6);

    final ordered = List<OcrLine>.from(lines)
      ..sort((a, b) {
        final dy = a.boundingBox.top.compareTo(b.boundingBox.top);
        if (dy != 0) return dy;
        return a.boundingBox.left.compareTo(b.boundingBox.left);
      });

    final rows = <List<OcrLine>>[];
    for (final line in ordered) {
      if (rows.isEmpty) {
        rows.add([line]);
        continue;
      }
      final current = rows.last;
      final rowCenter = _rowCenterY(current);
      final lineCenter = line.boundingBox.center.dy;
      if ((lineCenter - rowCenter).abs() <= rowThreshold) {
        current.add(line);
      } else {
        rows.add([line]);
      }
    }

    final buffer = StringBuffer();
    for (var r = 0; r < rows.length; r++) {
      final row = rows[r]
        ..sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));
      final rowText = row.map((l) => l.text.trim()).where((t) => t.isNotEmpty).join(' ');
      if (rowText.isEmpty) continue;
      if (buffer.isNotEmpty) buffer.writeln();
      buffer.write(rowText);
    }
    return buffer.toString();
  }

  static double _rowCenterY(List<OcrLine> row) {
    var sum = 0.0;
    for (final line in row) {
      sum += line.boundingBox.center.dy;
    }
    return sum / row.length;
  }

  /// Intersection-over-union for two axis-aligned boxes.
  static double iou(Rect a, Rect b) {
    final overlap = a.intersect(b);
    if (overlap.isEmpty) return 0;
    final inter = overlap.width * overlap.height;
    final union = a.width * a.height + b.width * b.height - inter;
    if (union <= 0) return 0;
    return inter / union;
  }
}
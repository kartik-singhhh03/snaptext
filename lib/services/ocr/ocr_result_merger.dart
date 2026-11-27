import 'dart:math' as math;
import 'dart:ui';

import 'ocr_block.dart';
import 'ocr_line.dart';
import 'ocr_reading_order.dart';
import 'ocr_result.dart';
import 'ocr_script.dart';

/// Merges Latin + Devanagari OCR outputs without naive concatenation.
///
/// Overlapping lines with similar text are de-duplicated. Script-specific
/// content is preferred when one recognizer is clearly better for that line.
abstract final class OcrResultMerger {
  static OcrResult merge({
    required OcrResult latin,
    required OcrResult devanagari,
    required String sourceImagePath,
    DateTime? processedAt,
  }) {
    final candidates = <_Candidate>[
      for (final line in _allLines(latin))
        _Candidate(line: line, source: OcrScript.latin),
      for (final line in _allLines(devanagari))
        _Candidate(line: line, source: OcrScript.devanagari),
    ];

    final kept = <_Candidate>[];
    for (final candidate in candidates) {
      final text = candidate.line.text.trim();
      if (text.isEmpty) continue;

      var duplicateIndex = -1;
      for (var i = 0; i < kept.length; i++) {
        if (_isDuplicate(kept[i], candidate)) {
          duplicateIndex = i;
          break;
        }
      }

      if (duplicateIndex < 0) {
        kept.add(candidate);
        continue;
      }

      final existing = kept[duplicateIndex];
      if (_prefer(candidate, existing)) {
        kept[duplicateIndex] = candidate;
      }
    }

    final lines = kept.map((c) => c.line).toList(growable: false);
    final fullText = OcrReadingOrder.fromLines(lines);
    final block = OcrBlock(
      text: fullText,
      boundingBox: _unionBoxes(lines),
      cornerPoints: const [],
      recognizedLanguages: const ['mixed'],
      lines: lines,
    );

    return OcrResult(
      id: 'ocr_mixed_${DateTime.now().microsecondsSinceEpoch}',
      sourceImagePath: sourceImagePath,
      fullText: fullText,
      script: OcrScript.auto,
      processedAt: processedAt ?? DateTime.now(),
      blocks: [block],
    );
  }

  static List<OcrLine> _allLines(OcrResult result) {
    final lines = <OcrLine>[];
    for (final block in result.blocks) {
      if (block.lines.isNotEmpty) {
        lines.addAll(block.lines);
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
    // Fall back: synthesize one line from fullText when geometry is empty.
    if (lines.isEmpty && result.fullText.trim().isNotEmpty) {
      lines.add(
        OcrLine(
          text: result.fullText,
          boundingBox: const Rect.fromLTWH(0, 0, 1000, 40),
          cornerPoints: const [],
          recognizedLanguages: const [],
        ),
      );
    }
    return lines;
  }

  static bool _isDuplicate(_Candidate a, _Candidate b) {
    final iou = OcrReadingOrder.iou(a.line.boundingBox, b.line.boundingBox);
    if (iou >= 0.35) return true;

    final ta = a.line.text.trim().toLowerCase();
    final tb = b.line.text.trim().toLowerCase();
    if (ta.isEmpty || tb.isEmpty) return false;
    if (ta == tb) return true;
    if (ta.contains(tb) || tb.contains(ta)) {
      // Same vertical band → treat as duplicate caption/line.
      final dy = (a.line.boundingBox.center.dy - b.line.boundingBox.center.dy)
          .abs();
      final h = math.max(a.line.boundingBox.height, b.line.boundingBox.height);
      return dy <= h * 0.75;
    }
    return false;
  }

  static bool _prefer(_Candidate next, _Candidate current) {
    final nextScore = _score(next);
    final currentScore = _score(current);
    if (nextScore != currentScore) return nextScore > currentScore;
    return next.line.text.trim().length > current.line.text.trim().length;
  }

  static int _score(_Candidate c) {
    final text = c.line.text;
    final hasDeva = text.runes.any((r) => r >= 0x0900 && r <= 0x097F);
    final hasLatin = text.runes.any(
      (r) => (r >= 0x41 && r <= 0x5A) || (r >= 0x61 && r <= 0x7A),
    );
    var score = text.trim().length;
    if (c.source == OcrScript.devanagari && hasDeva) score += 40;
    if (c.source == OcrScript.latin && hasLatin && !hasDeva) score += 40;
    if (c.source == OcrScript.latin && hasDeva) score -= 20;
    if (c.source == OcrScript.devanagari && hasLatin && !hasDeva) score -= 10;
    final conf = c.line.confidence;
    if (conf != null) score += (conf * 20).round();
    return score;
  }

  static Rect _unionBoxes(List<OcrLine> lines) {
    if (lines.isEmpty) return Rect.zero;
    var rect = lines.first.boundingBox;
    for (var i = 1; i < lines.length; i++) {
      rect = rect.expandToInclude(lines[i].boundingBox);
    }
    return rect;
  }
}

class _Candidate {
  const _Candidate({required this.line, required this.source});
  final OcrLine line;
  final OcrScript source;
}

double max(double a, double b) => a > b ? a : b;
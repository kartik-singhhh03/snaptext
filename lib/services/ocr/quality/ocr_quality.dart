import '../ocr_line.dart';
import '../ocr_result.dart';

/// Honest, non-percentage recognition quality labels.
enum OcrQualityLabel {
  /// Model confidence is present and above the review threshold.
  looksClear,

  /// Confidence is missing, low, or consistency checks failed.
  reviewRecommended,

  /// No usable recognition for this unit.
  recognitionUnavailable,
}

/// Thresholds calibrated against evaluation — not marketed as accuracy %.
abstract final class OcrQualityThresholds {
  /// Android ML Kit line confidence below this → review recommended.
  static const double reviewBelow = 0.55;

  /// Minimum fraction of lines with confidence before page is "mostly clear".
  static const double pageConfidentFraction = 0.6;
}

class OcrLineQuality {
  const OcrLineQuality({
    required this.lineIndex,
    required this.line,
    required this.label,
    this.reason,
  });

  final int lineIndex;
  final OcrLine line;
  final OcrQualityLabel label;
  final String? reason;
}

abstract final class OcrQualityAssessor {
  static OcrQualityLabel forLine(OcrLine line) {
    final text = line.text.trim();
    if (text.isEmpty) return OcrQualityLabel.recognitionUnavailable;

    final conf = line.confidence;
    if (conf == null) {
      // No fabricated score — ask for review when geometry exists but score does not.
      return OcrQualityLabel.reviewRecommended;
    }
    if (conf < OcrQualityThresholds.reviewBelow) {
      return OcrQualityLabel.reviewRecommended;
    }

    // Element-level dips (when available).
    for (final el in line.elements) {
      final ec = el.confidence;
      if (ec != null && ec < OcrQualityThresholds.reviewBelow) {
        return OcrQualityLabel.reviewRecommended;
      }
    }
    return OcrQualityLabel.looksClear;
  }

  static List<OcrLineQuality> assessResult(OcrResult result) {
    final lines = <OcrLineQuality>[];
    var index = 0;
    for (final block in result.blocks) {
      for (final line in block.lines) {
        final label = forLine(line);
        lines.add(
          OcrLineQuality(
            lineIndex: index,
            line: line,
            label: label,
            reason: switch (label) {
              OcrQualityLabel.looksClear => null,
              OcrQualityLabel.reviewRecommended => line.confidence == null
                  ? 'Confidence unavailable for this line'
                  : 'Low recognition confidence',
              OcrQualityLabel.recognitionUnavailable => 'Empty recognition',
            },
          ),
        );
        index++;
      }
    }
    return lines;
  }

  static String pageSummary(List<OcrLineQuality> lines) {
    if (lines.isEmpty) return 'Recognition unavailable';
    final review = lines
        .where((l) => l.label == OcrQualityLabel.reviewRecommended)
        .length;
    final clear = lines.where((l) => l.label == OcrQualityLabel.looksClear).length;
    if (review == 0 && clear == lines.length) {
      return 'Looks clear — still verify important fields';
    }
    if (review > 0) {
      return '$review line${review == 1 ? '' : 's'} recommended for review';
    }
    return 'Review recommended';
  }
}

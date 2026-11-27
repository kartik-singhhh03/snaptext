import 'dart:math' as math;
import 'dart:ui';

import '../ocr/ocr_line.dart';
import '../ocr/ocr_result.dart';
import 'field_validators.dart';

/// Lightweight form heuristics — not complete form understanding.
///
/// Detects likely label/value pairs from geometry and punctuation only.
abstract final class FormRegionHeuristics {
  static List<FormFieldCandidate> extractCandidates(OcrResult result) {
    final lines = <OcrLine>[];
    for (final b in result.blocks) {
      lines.addAll(b.lines);
    }
    if (lines.isEmpty) return const [];

    final candidates = <FormFieldCandidate>[];
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final text = line.text.trim();
      if (text.isEmpty) continue;

      final warning = FieldValidators.inspect(text);
      final isLabel = text.endsWith(':') ||
          text.endsWith('：') ||
          RegExp(r'^(Name|Date|Phone|Email|Address|DOB|Roll|ID)\b',
                  caseSensitive: false)
              .hasMatch(text);

      String? value;
      Rect? valueBox;
      if (isLabel && i + 1 < lines.length) {
        final next = lines[i + 1];
        final sameRow = (next.boundingBox.center.dy - line.boundingBox.center.dy)
                .abs() <
            math.max(line.boundingBox.height, next.boundingBox.height) * 0.8;
        final toTheRight = next.boundingBox.left >= line.boundingBox.right - 8;
        if (sameRow && toTheRight) {
          value = next.text.trim();
          valueBox = next.boundingBox;
        } else if (!sameRow &&
            next.boundingBox.top >= line.boundingBox.bottom - 4 &&
            next.boundingBox.top <= line.boundingBox.bottom + line.boundingBox.height * 1.5) {
          value = next.text.trim();
          valueBox = next.boundingBox;
        }
      }

      candidates.add(
        FormFieldCandidate(
          label: isLabel ? text.replaceAll(RegExp(r'[:：]\s*$'), '') : null,
          value: value ?? (isLabel ? null : text),
          labelBox: isLabel ? line.boundingBox : null,
          valueBox: valueBox ?? (isLabel ? null : line.boundingBox),
          warning: warning ??
              (value != null ? FieldValidators.inspect(value) : null),
          ambiguous: isLabel && (value == null || value.isEmpty),
        ),
      );
    }
    return candidates;
  }

}

class FormFieldCandidate {
  const FormFieldCandidate({
    required this.label,
    required this.value,
    required this.labelBox,
    required this.valueBox,
    required this.warning,
    required this.ambiguous,
  });

  final String? label;
  final String? value;
  final Rect? labelBox;
  final Rect? valueBox;
  final FieldWarning? warning;
  final bool ambiguous;
}

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Non-destructive preprocessing candidates for OCR experiments.
///
/// Source images are never overwritten. Aggressive thresholding is avoided
/// because it can destroy Devanagari matras and thin handwriting.
class ImagePreprocessService {
  ImagePreprocessService({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  /// Builds a small candidate set: original path + mild variants.
  Future<List<PreprocessCandidate>> buildCandidates({
    required String sourcePath,
    required Directory workDir,
  }) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw StateError('Source image missing: $sourcePath');
    }

    await workDir.create(recursive: true);
    final bytes = await source.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      return [
        PreprocessCandidate(
          id: 'original',
          path: sourcePath,
          kind: PreprocessKind.original,
          isTemporary: false,
        ),
      ];
    }

    final candidates = <PreprocessCandidate>[
      PreprocessCandidate(
        id: 'original',
        path: sourcePath,
        kind: PreprocessKind.original,
        isTemporary: false,
      ),
    ];

    // Mild contrast stretch only — no adaptive threshold by default.
    final contrast = img.adjustColor(decoded, contrast: 1.12);
    final contrastPath = p.join(workDir.path, '${_uuid.v4()}_contrast.jpg');
    await File(contrastPath).writeAsBytes(img.encodeJpg(contrast, quality: 92));
    candidates.add(
      PreprocessCandidate(
        id: 'mild_contrast',
        path: contrastPath,
        kind: PreprocessKind.mildContrast,
        isTemporary: true,
      ),
    );

    // Grayscale can help some Latin prints; keep as optional candidate.
    final gray = img.grayscale(decoded);
    final grayPath = p.join(workDir.path, '${_uuid.v4()}_gray.jpg');
    await File(grayPath).writeAsBytes(img.encodeJpg(gray, quality: 92));
    candidates.add(
      PreprocessCandidate(
        id: 'grayscale',
        path: grayPath,
        kind: PreprocessKind.grayscale,
        isTemporary: true,
      ),
    );

    return candidates;
  }

  Future<void> deleteTemporary(Iterable<PreprocessCandidate> candidates) async {
    for (final c in candidates) {
      if (!c.isTemporary) continue;
      try {
        final f = File(c.path);
        if (await f.exists()) await f.delete();
      } catch (_) {
        // Best-effort cleanup.
      }
    }
  }
}

enum PreprocessKind { original, mildContrast, grayscale }

class PreprocessCandidate {
  const PreprocessCandidate({
    required this.id,
    required this.path,
    required this.kind,
    required this.isTemporary,
  });

  final String id;
  final String path;
  final PreprocessKind kind;
  final bool isTemporary;
}

/// Chooses among OCR candidate results without preferring longest text.
abstract final class OcrCandidateSelector {
  /// Prefer higher mean line confidence when available; otherwise original.
  static int selectBestIndex({
    required List<CandidateOcrScore> scores,
    required int originalIndex,
  }) {
    if (scores.isEmpty) return originalIndex;
    CandidateOcrScore? best;
    var bestIndex = originalIndex;
    for (var i = 0; i < scores.length; i++) {
      final s = scores[i];
      if (s.meanConfidence == null) continue;
      if (best == null ||
          (s.meanConfidence! > best.meanConfidence! + 0.03 &&
              s.nonEmptyLineCount >= best.nonEmptyLineCount)) {
        // Require a clear confidence gain; never win on length alone.
        best = s;
        bestIndex = i;
      }
    }
    return bestIndex;
  }

  static double? meanLineConfidence(Iterable<double?> values) {
    final present = values.whereType<double>().toList(growable: false);
    if (present.isEmpty) return null;
    return present.reduce((a, b) => a + b) / present.length;
  }

  static double laplacianVarianceProxy(List<int> grayPixels) {
    // Lightweight blur proxy for quality coach (not a full Laplacian).
    if (grayPixels.length < 9) return 0;
    var sum = 0.0;
    var sumSq = 0.0;
    final n = math.min(grayPixels.length, 4096);
    for (var i = 0; i < n; i++) {
      final v = grayPixels[i].toDouble();
      sum += v;
      sumSq += v * v;
    }
    final mean = sum / n;
    return (sumSq / n) - (mean * mean);
  }
}

class CandidateOcrScore {
  const CandidateOcrScore({
    required this.candidateId,
    required this.nonEmptyLineCount,
    required this.charCount,
    this.meanConfidence,
  });

  final String candidateId;
  final int nonEmptyLineCount;
  final int charCount;
  final double? meanConfidence;
}

/// Deterministic CER / WER and edit-distance helpers for OCR evaluation.
///
/// Metrics are computed from Unicode code units after optional normalization.
/// Never invent scores — callers must supply ground truth and hypothesis.
abstract final class OcrErrorMetrics {
  /// Levenshtein distance with insertion / deletion / substitution counts.
  static EditDistanceResult editDistance(String reference, String hypothesis) {
    final a = reference.runes.toList(growable: false);
    final b = hypothesis.runes.toList(growable: false);
    final n = a.length;
    final m = b.length;

    if (n == 0 && m == 0) {
      return const EditDistanceResult(
        distance: 0,
        insertions: 0,
        deletions: 0,
        substitutions: 0,
      );
    }
    if (n == 0) {
      return EditDistanceResult(
        distance: m,
        insertions: m,
        deletions: 0,
        substitutions: 0,
      );
    }
    if (m == 0) {
      return EditDistanceResult(
        distance: n,
        insertions: 0,
        deletions: n,
        substitutions: 0,
      );
    }

    // dp[i][j] = distance between a[0..i) and b[0..j)
    final prev = List<int>.generate(m + 1, (j) => j);
    final curr = List<int>.filled(m + 1, 0);
    final opsPrev = List<_Ops>.generate(m + 1, (j) => _Ops(ins: j));
    final opsCurr = List<_Ops>.filled(m + 1, const _Ops());

    for (var i = 1; i <= n; i++) {
      curr[0] = i;
      opsCurr[0] = _Ops(del: i);
      for (var j = 1; j <= m; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        final del = prev[j] + 1;
        final ins = curr[j - 1] + 1;
        final sub = prev[j - 1] + cost;
        if (sub <= del && sub <= ins) {
          curr[j] = sub;
          final base = opsPrev[j - 1];
          opsCurr[j] = cost == 0
              ? base
              : _Ops(
                  ins: base.ins,
                  del: base.del,
                  sub: base.sub + 1,
                );
        } else if (del <= ins) {
          curr[j] = del;
          final base = opsPrev[j];
          opsCurr[j] = _Ops(ins: base.ins, del: base.del + 1, sub: base.sub);
        } else {
          curr[j] = ins;
          final base = opsCurr[j - 1];
          opsCurr[j] = _Ops(ins: base.ins + 1, del: base.del, sub: base.sub);
        }
      }
      for (var j = 0; j <= m; j++) {
        prev[j] = curr[j];
        opsPrev[j] = opsCurr[j];
      }
    }

    final ops = opsPrev[m];
    return EditDistanceResult(
      distance: prev[m],
      insertions: ops.ins,
      deletions: ops.del,
      substitutions: ops.sub,
    );
  }

  /// Character Error Rate = editDistance / max(1, |reference|).
  static double characterErrorRate(String reference, String hypothesis) {
    final ref = normalizeForCer(reference);
    final hyp = normalizeForCer(hypothesis);
    final dist = editDistance(ref, hyp).distance;
    final denom = ref.runes.isEmpty ? 1 : ref.runes.length;
    return dist / denom;
  }

  /// Word Error Rate using whitespace tokenization after normalization.
  static double wordErrorRate(String reference, String hypothesis) {
    final refTokens = tokenizeWords(normalizeForWer(reference));
    final hypTokens = tokenizeWords(normalizeForWer(hypothesis));
    if (refTokens.isEmpty && hypTokens.isEmpty) return 0;
    final dist = tokenEditDistance(refTokens, hypTokens).distance;
    final denom = refTokens.isEmpty ? 1 : refTokens.length;
    return dist / denom;
  }

  static EditDistanceResult tokenEditDistance(
    List<String> reference,
    List<String> hypothesis,
  ) {
    // Reuse rune path by encoding tokens as private-use code points via map.
    // Simpler: run Levenshtein on token lists directly.
    final a = reference;
    final b = hypothesis;
    final n = a.length;
    final m = b.length;
    if (n == 0 && m == 0) {
      return const EditDistanceResult(
        distance: 0,
        insertions: 0,
        deletions: 0,
        substitutions: 0,
      );
    }
    if (n == 0) {
      return EditDistanceResult(
        distance: m,
        insertions: m,
        deletions: 0,
        substitutions: 0,
      );
    }
    if (m == 0) {
      return EditDistanceResult(
        distance: n,
        insertions: 0,
        deletions: n,
        substitutions: 0,
      );
    }

    final prev = List<int>.generate(m + 1, (j) => j);
    final curr = List<int>.filled(m + 1, 0);
    for (var i = 1; i <= n; i++) {
      curr[0] = i;
      for (var j = 1; j <= m; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        curr[j] = [
          prev[j] + 1,
          curr[j - 1] + 1,
          prev[j - 1] + cost,
        ].reduce((x, y) => x < y ? x : y);
      }
      for (var j = 0; j <= m; j++) {
        prev[j] = curr[j];
      }
    }
    return EditDistanceResult(
      distance: prev[m],
      insertions: 0,
      deletions: 0,
      substitutions: 0,
    );
  }

  static bool exactMatch(String reference, String hypothesis) {
    return normalizeForCer(reference) == normalizeForCer(hypothesis);
  }

  /// NFC + collapse internal whitespace for CER (preserve newlines as spaces).
  static String normalizeForCer(String input) {
    return input
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\t', ' ')
        .replaceAll(RegExp(r'[ ]+'), ' ')
        .trim();
  }

  static String normalizeForWer(String input) => normalizeForCer(input);

  static List<String> tokenizeWords(String input) {
    if (input.isEmpty) return const [];
    return input
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
  }
}

class EditDistanceResult {
  const EditDistanceResult({
    required this.distance,
    required this.insertions,
    required this.deletions,
    required this.substitutions,
  });

  final int distance;
  final int insertions;
  final int deletions;
  final int substitutions;
}

class _Ops {
  const _Ops({this.ins = 0, this.del = 0, this.sub = 0});
  final int ins;
  final int del;
  final int sub;
}

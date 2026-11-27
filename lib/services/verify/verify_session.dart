import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ocr/ocr_line.dart';
import '../ocr/ocr_result.dart';
import '../ocr/ocr_service_provider.dart';
import '../ocr/quality/ocr_quality.dart';

/// Session-local SnapText Verify state (no schema migration).
class VerifySessionState {
  const VerifySessionState({
    this.pageIndex = 0,
    this.selectedLineIndex,
    this.reviewedLineKeys = const {},
    this.lineEdits = const {},
  });

  final int pageIndex;
  final int? selectedLineIndex;

  /// Keys: `${resultId}:$lineIndex`
  final Set<String> reviewedLineKeys;

  /// Per-line corrections keyed like reviewed keys. Original OCR remains in result.
  final Map<String, String> lineEdits;

  VerifySessionState copyWith({
    int? pageIndex,
    int? selectedLineIndex,
    bool clearSelection = false,
    Set<String>? reviewedLineKeys,
    Map<String, String>? lineEdits,
  }) {
    return VerifySessionState(
      pageIndex: pageIndex ?? this.pageIndex,
      selectedLineIndex:
          clearSelection ? null : (selectedLineIndex ?? this.selectedLineIndex),
      reviewedLineKeys: reviewedLineKeys ?? this.reviewedLineKeys,
      lineEdits: lineEdits ?? this.lineEdits,
    );
  }
}

final verifySessionProvider =
    NotifierProvider<VerifySessionController, VerifySessionState>(
  VerifySessionController.new,
);

class VerifySessionController extends Notifier<VerifySessionState> {
  @override
  VerifySessionState build() => const VerifySessionState();

  List<OcrResult> get _results => ref.read(ocrSessionProvider).results;

  void setPage(int index) {
    if (index < 0 || index >= _results.length) return;
    state = state.copyWith(pageIndex: index, clearSelection: true);
  }

  void selectLine(int lineIndex) {
    state = state.copyWith(selectedLineIndex: lineIndex);
  }

  String _key(OcrResult result, int lineIndex) => '${result.id}:$lineIndex';

  void markLineReviewed(OcrResult result, int lineIndex) {
    final next = {...state.reviewedLineKeys, _key(result, lineIndex)};
    state = state.copyWith(reviewedLineKeys: next);
  }

  void editLine(OcrResult result, int lineIndex, String text) {
    final next = Map<String, String>.from(state.lineEdits);
    next[_key(result, lineIndex)] = text;
    state = state.copyWith(lineEdits: next);
  }

  String displayLineText(OcrResult result, int lineIndex, OcrLine line) {
    return state.lineEdits[_key(result, lineIndex)] ?? line.text;
  }

  bool isReviewed(OcrResult result, int lineIndex) =>
      state.reviewedLineKeys.contains(_key(result, lineIndex));

  List<OcrLineQuality> qualitiesFor(OcrResult result) =>
      OcrQualityAssessor.assessResult(result);

  int? nextUncertainLine(OcrResult result) {
    final qualities = qualitiesFor(result);
    final start = (state.selectedLineIndex ?? -1) + 1;
    for (var i = start; i < qualities.length; i++) {
      if (qualities[i].label == OcrQualityLabel.reviewRecommended &&
          !isReviewed(result, i)) {
        return i;
      }
    }
    for (var i = 0; i < start && i < qualities.length; i++) {
      if (qualities[i].label == OcrQualityLabel.reviewRecommended &&
          !isReviewed(result, i)) {
        return i;
      }
    }
    return null;
  }

  /// Flatten line edits into full page text while preserving original OCR in [OcrResult].
  String composePageText(OcrResult result) {
    final buffer = StringBuffer();
    var index = 0;
    for (final block in result.blocks) {
      for (final line in block.lines) {
        if (buffer.isNotEmpty) buffer.writeln();
        buffer.write(displayLineText(result, index, line));
        index++;
      }
    }
    if (buffer.isEmpty) return result.fullText;
    return buffer.toString();
  }

  /// Apply composed page text into OCR session edits (user correction path).
  void applyCorrectionsToOcrSession() {
    final ocr = ref.read(ocrSessionProvider.notifier);
    final results = _results;
    if (results.isEmpty) return;
    final page = results[state.pageIndex.clamp(0, results.length - 1)];
    ocr.selectResult(state.pageIndex);
    ocr.updateDisplayedText(composePageText(page));
  }

  void reset() => state = const VerifySessionState();
}

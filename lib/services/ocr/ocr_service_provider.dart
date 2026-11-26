import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../image/image_selection_provider.dart';
import '../image/selected_image.dart';
import 'mlkit_ocr_service.dart';
import 'ocr_exception.dart';
import 'ocr_result.dart';
import 'ocr_script.dart';
import 'ocr_service.dart';

/// Injection point — override with [FakeOcrService] in tests.
final ocrServiceProvider = Provider<OcrService>((ref) {
  final service = MlKitOcrService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

/// Scripts reported by the active [OcrService] (platform-aware / testable).
final supportedOcrScriptsProvider = FutureProvider<List<OcrScript>>((ref) {
  return ref.watch(ocrServiceProvider).supportedScripts();
});

enum OcrStatus {
  idle,
  processing,
  success,
  noTextFound,
  partialSuccess,
  cancelled,
  error,
}

/// Immutable OCR session state for preview → editor.
class OcrSessionState {
  const OcrSessionState({
    this.status = OcrStatus.idle,
    this.script = OcrScript.latin,
    this.results = const [],
    this.failedPaths = const [],
    this.activeResultIndex = 0,
    this.viewAggregated = false,
    this.currentIndex = 0,
    this.totalCount = 0,
    this.completedCount = 0,
    this.errorMessage,
    this.editedTexts = const {},
    this.aggregatedEdit,
  });

  final OcrStatus status;
  final OcrScript script;
  final List<OcrResult> results;
  final List<String> failedPaths;
  final int activeResultIndex;
  final bool viewAggregated;
  final int currentIndex;
  final int totalCount;
  final int completedCount;
  final String? errorMessage;

  /// Per-result user edits keyed by [OcrResult.id].
  final Map<String, String> editedTexts;

  /// User edit for the aggregated view; null means derive from individuals.
  final String? aggregatedEdit;

  bool get isProcessing => status == OcrStatus.processing;

  bool get hasResults => results.isNotEmpty;

  OcrResult? get activeResult {
    if (results.isEmpty) return null;
    final index = activeResultIndex.clamp(0, results.length - 1);
    return results[index];
  }

  String textFor(OcrResult result) => editedTexts[result.id] ?? result.fullText;

  String get aggregatedText {
    if (aggregatedEdit != null) return aggregatedEdit!;
    if (results.isEmpty) return '';
    final buffer = StringBuffer();
    for (var i = 0; i < results.length; i++) {
      final result = results[i];
      if (i > 0) buffer.writeln('\n--- Image ${i + 1} ---\n');
      buffer.write(textFor(result));
    }
    return buffer.toString();
  }

  String get displayText {
    if (viewAggregated) return aggregatedText;
    final active = activeResult;
    if (active == null) return '';
    return textFor(active);
  }

  OcrSessionState copyWith({
    OcrStatus? status,
    OcrScript? script,
    List<OcrResult>? results,
    List<String>? failedPaths,
    int? activeResultIndex,
    bool? viewAggregated,
    int? currentIndex,
    int? totalCount,
    int? completedCount,
    String? errorMessage,
    bool clearError = false,
    Map<String, String>? editedTexts,
    String? aggregatedEdit,
    bool clearAggregatedEdit = false,
  }) {
    return OcrSessionState(
      status: status ?? this.status,
      script: script ?? this.script,
      results: results ?? this.results,
      failedPaths: failedPaths ?? this.failedPaths,
      activeResultIndex: activeResultIndex ?? this.activeResultIndex,
      viewAggregated: viewAggregated ?? this.viewAggregated,
      currentIndex: currentIndex ?? this.currentIndex,
      totalCount: totalCount ?? this.totalCount,
      completedCount: completedCount ?? this.completedCount,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      editedTexts: editedTexts ?? this.editedTexts,
      aggregatedEdit: clearAggregatedEdit
          ? null
          : (aggregatedEdit ?? this.aggregatedEdit),
    );
  }
}

final ocrSessionProvider =
    NotifierProvider<OcrSessionController, OcrSessionState>(
      OcrSessionController.new,
    );

class OcrSessionController extends Notifier<OcrSessionState> {
  int _runId = 0;
  bool _cancelRequested = false;

  @override
  OcrSessionState build() => const OcrSessionState();

  OcrService get _ocr => ref.read(ocrServiceProvider);

  void setScript(OcrScript script) {
    if (state.isProcessing) return;
    state = state.copyWith(script: script, clearError: true);
  }

  void selectResult(int index) {
    if (index < 0 || index >= state.results.length) return;
    state = state.copyWith(activeResultIndex: index, viewAggregated: false);
  }

  void setViewAggregated(bool value) {
    state = state.copyWith(viewAggregated: value);
  }

  void updateDisplayedText(String text) {
    if (state.viewAggregated) {
      state = state.copyWith(aggregatedEdit: text);
      return;
    }
    final active = state.activeResult;
    if (active == null) return;
    final next = Map<String, String>.from(state.editedTexts);
    next[active.id] = text;
    state = state.copyWith(editedTexts: next, clearAggregatedEdit: true);
  }

  void clearDisplayedText() {
    updateDisplayedText('');
  }

  void reset() {
    _cancelRequested = true;
    _runId++;
    state = OcrSessionState(script: state.script);
  }

  void cancel() {
    if (!state.isProcessing) return;
    _cancelRequested = true;
  }

  /// Sequential batch OCR over [images] (or current selection) with one script.
  Future<void> extractText({List<SelectedImage>? images}) async {
    if (state.isProcessing) return;

    final selection = images ?? ref.read(imageSelectionProvider).images;
    if (selection.isEmpty) {
      state = state.copyWith(
        status: OcrStatus.error,
        errorMessage: 'No images selected for text extraction.',
      );
      return;
    }

    final script = state.script;
    final runId = ++_runId;
    _cancelRequested = false;

    // Mark processing synchronously so duplicate taps cannot start a second run
    // before the first await.
    state = state.copyWith(
      status: OcrStatus.processing,
      results: const [],
      failedPaths: const [],
      activeResultIndex: 0,
      viewAggregated: false,
      currentIndex: 0,
      totalCount: selection.length,
      completedCount: 0,
      clearError: true,
      editedTexts: const {},
      clearAggregatedEdit: true,
    );

    final supported = await _ocr.supportedScripts();
    if (runId != _runId) return;
    if (!supported.contains(script)) {
      state = state.copyWith(
        status: OcrStatus.error,
        errorMessage: OcrUnsupportedScriptException(script.label).message,
      );
      return;
    }

    final collected = <OcrResult>[];
    final failures = <String>[];

    for (var i = 0; i < selection.length; i++) {
      if (runId != _runId || _cancelRequested) {
        if (runId == _runId) {
          state = state.copyWith(
            status: collected.isEmpty
                ? OcrStatus.cancelled
                : OcrStatus.partialSuccess,
            results: List.unmodifiable(collected),
            failedPaths: List.unmodifiable(failures),
            completedCount: collected.length,
            currentIndex: i,
            errorMessage: collected.isEmpty
                ? 'Text recognition was cancelled.'
                : null,
            clearError: collected.isNotEmpty,
          );
        }
        return;
      }

      state = state.copyWith(currentIndex: i + 1);

      final image = selection[i];
      try {
        final result = await _ocr.recognize(
          imagePath: image.filePath,
          script: script,
        );
        if (runId != _runId) return;
        if (!result.isEmpty) {
          collected.add(result);
        } else {
          // Empty recognition still preserved so batch order is visible.
          collected.add(result);
        }
      } on OcrException catch (error) {
        if (runId != _runId) return;
        failures.add(image.filePath);
        state = state.copyWith(errorMessage: error.message);
      } catch (error) {
        if (runId != _runId) return;
        failures.add(image.filePath);
        state = state.copyWith(
          errorMessage: OcrProcessingException(error.toString()).message,
        );
      }

      if (runId != _runId) return;
      state = state.copyWith(
        results: List.unmodifiable(collected),
        failedPaths: List.unmodifiable(failures),
        completedCount: collected.length + failures.length,
      );
    }

    if (runId != _runId) return;

    final nonEmpty = collected.where((r) => !r.isEmpty).toList();
    final OcrStatus nextStatus;
    String? message;

    if (_cancelRequested) {
      nextStatus = collected.isEmpty
          ? OcrStatus.cancelled
          : OcrStatus.partialSuccess;
      message = collected.isEmpty ? 'Text recognition was cancelled.' : null;
    } else if (collected.isEmpty && failures.isNotEmpty) {
      nextStatus = OcrStatus.error;
      message = state.errorMessage ?? 'Text recognition failed for all images.';
    } else if (failures.isNotEmpty) {
      nextStatus = OcrStatus.partialSuccess;
      message =
          'Recognized ${nonEmpty.length} of ${selection.length} images. '
          '${failures.length} failed.';
    } else if (nonEmpty.isEmpty) {
      nextStatus = OcrStatus.noTextFound;
      message = 'No text was found in the selected image(s).';
    } else {
      nextStatus = OcrStatus.success;
      message = null;
    }

    state = state.copyWith(
      status: nextStatus,
      results: List.unmodifiable(collected),
      failedPaths: List.unmodifiable(failures),
      completedCount: collected.length + failures.length,
      currentIndex: selection.length,
      activeResultIndex: 0,
      viewAggregated: collected.length > 1,
      errorMessage: message,
      clearError: message == null,
    );
  }
}

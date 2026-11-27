import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'ocr_block.dart';
import 'ocr_exception.dart';
import 'ocr_line.dart';
import 'ocr_result.dart';
import 'ocr_script.dart';
import 'ocr_service.dart';

/// Deterministic OCR double for unit and widget tests.
class FakeOcrService implements OcrService {
  FakeOcrService({
    this.supported = const [
      OcrScript.auto,
      OcrScript.latin,
      OcrScript.devanagari,
    ],
    this.responses = const {},
    this.delay = Duration.zero,
    this.throwOnPath,
    this.emptyPaths = const {},
    this.gate,
    this.verifyFiles = true,
  });

  final List<OcrScript> supported;
  final Map<String, String> responses;
  final Duration delay;
  final Object? Function(String path, OcrScript script)? throwOnPath;
  final Set<String> emptyPaths;

  /// When false, skips dart:io existence checks (needed under widget fake-async).
  final bool verifyFiles;

  int recognizeCallCount = 0;
  bool disposed = false;
  final List<(String path, OcrScript script)> calls = [];

  /// When set, [recognize] waits until the completer completes (for cancel tests).
  Completer<void>? gate;

  @override
  Future<List<OcrScript>> supportedScripts() async =>
      List.unmodifiable(supported);

  @override
  Future<OcrResult> recognize({
    required String imagePath,
    required OcrScript script,
  }) async {
    recognizeCallCount++;
    calls.add((imagePath, script));

    if (!supported.contains(script)) {
      throw OcrUnsupportedScriptException(script.label);
    }

    if (verifyFiles) {
      final file = File(imagePath);
      if (!await file.exists()) {
        throw OcrMissingFileException(imagePath);
      }
    }

    final thrown = throwOnPath?.call(imagePath, script);
    if (thrown != null) {
      if (thrown is Exception) throw thrown;
      throw OcrProcessingException(thrown.toString());
    }

    if (gate != null) {
      await gate!.future;
    }
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    if (emptyPaths.contains(imagePath)) {
      return OcrResult(
        id: 'fake_empty_$recognizeCallCount',
        sourceImagePath: imagePath,
        fullText: '',
        script: script,
        processedAt: DateTime.now(),
        blocks: const [],
      );
    }

    final text = responses[imagePath] ?? 'Fake OCR text for $imagePath';
    return OcrResult(
      id: 'fake_$recognizeCallCount',
      sourceImagePath: imagePath,
      fullText: text,
      script: script,
      processedAt: DateTime.now(),
      blocks: [
        OcrBlock(
          text: text,
          boundingBox: const Rect.fromLTWH(0, 0, 100, 20),
          cornerPoints: const [],
          recognizedLanguages: const [],
          lines: [
            OcrLine(
              text: text,
              boundingBox: const Rect.fromLTWH(0, 0, 100, 20),
              cornerPoints: const [],
              recognizedLanguages: const [],
            ),
          ],
        ),
      ],
    );
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

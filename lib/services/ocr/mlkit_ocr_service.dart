import 'dart:async';
import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'ocr_block.dart';
import 'ocr_element.dart';
import 'ocr_exception.dart';
import 'ocr_line.dart';
import 'ocr_reading_order.dart';
import 'ocr_result.dart';
import 'ocr_result_merger.dart';
import 'ocr_script.dart';
import 'ocr_service.dart';

/// On-device ML Kit text recognition. No network, no uploads.
class MlKitOcrService implements OcrService {
  TextRecognizer? _activeRecognizer;
  OcrScript? _activeScript;
  Future<void> _tail = Future<void>.value();

  @override
  Future<List<OcrScript>> supportedScripts() async {
    return OcrScript.supportedOnCurrentPlatform();
  }

  @override
  Future<OcrResult> recognize({
    required String imagePath,
    required OcrScript script,
  }) {
    final previous = _tail;
    final gate = Completer<void>();
    _tail = gate.future;

    return previous
        .then((_) => _recognizeEntry(imagePath, script))
        .whenComplete(() {
          if (!gate.isCompleted) gate.complete();
        });
  }

  Future<OcrResult> _recognizeEntry(String imagePath, OcrScript script) async {
    if (!script.isSupportedOnCurrentPlatform) {
      throw OcrUnsupportedScriptException(script.label);
    }

    if (script == OcrScript.auto) {
      if (Platform.isIOS) {
        final latinOnly = await _recognizeLocked(imagePath, OcrScript.latin);
        return OcrResult(
          id: latinOnly.id,
          sourceImagePath: latinOnly.sourceImagePath,
          fullText: latinOnly.fullText,
          script: OcrScript.auto,
          processedAt: latinOnly.processedAt,
          blocks: latinOnly.blocks,
        );
      }

      final latin = await _recognizeLocked(imagePath, OcrScript.latin);
      final devanagari =
          await _recognizeLocked(imagePath, OcrScript.devanagari);
      return OcrResultMerger.merge(
        latin: latin,
        devanagari: devanagari,
        sourceImagePath: imagePath,
      );
    }

    return _recognizeLocked(imagePath, script);
  }

  Future<OcrResult> _recognizeLocked(String imagePath, OcrScript script) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw OcrMissingFileException(imagePath);
    }

    final length = await file.length();
    if (length == 0) {
      throw OcrInvalidImageException(imagePath);
    }

    final recognizer = await _recognizerFor(script);
    final inputImage = InputImage.fromFilePath(imagePath);

    late final RecognizedText recognized;
    try {
      recognized = await recognizer.processImage(inputImage);
    } catch (error) {
      throw OcrProcessingException(error.toString());
    }

    final blocks = recognized.blocks.map(_mapBlock).toList(growable: false);
    final fullText = OcrReadingOrder.fromBlocks(blocks);

    return OcrResult(
      id: 'ocr_${DateTime.now().microsecondsSinceEpoch}',
      sourceImagePath: imagePath,
      fullText: fullText,
      script: script,
      processedAt: DateTime.now(),
      blocks: blocks,
    );
  }

  @override
  Future<void> dispose() {
    final previous = _tail;
    final gate = Completer<void>();
    _tail = gate.future;
    return previous.then((_) => _closeActiveRecognizer()).whenComplete(() {
      if (!gate.isCompleted) gate.complete();
    });
  }

  Future<TextRecognizer> _recognizerFor(OcrScript script) async {
    if (_activeRecognizer != null && _activeScript == script) {
      return _activeRecognizer!;
    }
    await _closeActiveRecognizer();
    final recognizer = TextRecognizer(script: script.mlKitScript);
    _activeRecognizer = recognizer;
    _activeScript = script;
    return recognizer;
  }

  Future<void> _closeActiveRecognizer() async {
    final current = _activeRecognizer;
    _activeRecognizer = null;
    _activeScript = null;
    if (current != null) {
      await current.close();
    }
  }

  OcrBlock _mapBlock(TextBlock block) {
    return OcrBlock(
      text: block.text,
      boundingBox: block.boundingBox,
      cornerPoints: List.unmodifiable(block.cornerPoints),
      recognizedLanguages: List.unmodifiable(block.recognizedLanguages),
      lines: block.lines.map(_mapLine).toList(growable: false),
    );
  }

  OcrLine _mapLine(TextLine line) {
    return OcrLine(
      text: line.text,
      boundingBox: line.boundingBox,
      cornerPoints: List.unmodifiable(line.cornerPoints),
      recognizedLanguages: List.unmodifiable(line.recognizedLanguages),
      confidence: line.confidence,
      angle: line.angle,
      elements: line.elements.map(_mapElement).toList(growable: false),
    );
  }

  OcrElement _mapElement(TextElement element) {
    return OcrElement(
      text: element.text,
      boundingBox: element.boundingBox,
      cornerPoints: List.unmodifiable(element.cornerPoints),
      recognizedLanguages: List.unmodifiable(element.recognizedLanguages),
      confidence: element.confidence,
      angle: element.angle,
    );
  }
}
import 'ocr_block.dart';
import 'ocr_script.dart';

/// Immutable OCR output for one image.
class OcrResult {
  const OcrResult({
    required this.id,
    required this.sourceImagePath,
    required this.fullText,
    required this.script,
    required this.processedAt,
    required this.blocks,
  });

  final String id;
  final String sourceImagePath;
  final String fullText;
  final OcrScript script;
  final DateTime processedAt;
  final List<OcrBlock> blocks;

  bool get isEmpty => fullText.trim().isEmpty;

  OcrResult copyWith({String? fullText}) {
    return OcrResult(
      id: id,
      sourceImagePath: sourceImagePath,
      fullText: fullText ?? this.fullText,
      script: script,
      processedAt: processedAt,
      blocks: blocks,
    );
  }
}

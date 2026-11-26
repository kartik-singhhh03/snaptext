import 'ocr_result.dart';
import 'ocr_script.dart';

/// UI-independent OCR contract. Native adapters stay behind this interface.
abstract interface class OcrService {
  Future<List<OcrScript>> supportedScripts();

  Future<OcrResult> recognize({
    required String imagePath,
    required OcrScript script,
  });

  Future<void> dispose();
}

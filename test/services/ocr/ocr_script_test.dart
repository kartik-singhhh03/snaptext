import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:snaptext/services/ocr/ocr_script.dart';

void main() {
  test('Latin maps to TextRecognitionScript.latin', () {
    expect(OcrScript.latin.mlKitScript, TextRecognitionScript.latin);
  });

  test(
    'Devanagari maps to package spelling TextRecognitionScript.devanagiri',
    () {
      expect(
        OcrScript.devanagari.mlKitScript,
        TextRecognitionScript.devanagiri,
      );
    },
  );

  test('script labels are human-readable', () {
    expect(OcrScript.latin.label, 'Latin');
    expect(OcrScript.devanagari.label, 'Devanagari');
  });
}

import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Domain recognition scripts supported by SnapText.
///
/// A script is not one language — Latin covers English, French, Spanish, etc.
enum OcrScript {
  latin(
    label: 'Latin',
    description: 'English, French, Spanish, German, and other Latin scripts',
  ),

  /// Domain spelling uses correct English; maps to package `devanagiri`.
  devanagari(
    label: 'Devanagari',
    description: 'Hindi and other Devanagari-script text',
  );

  // Future: chinese, japanese, korean — add without restructuring.

  const OcrScript({required this.label, required this.description});

  final String label;
  final String description;

  /// Package enum mapping. Uses the unusual plugin spelling `devanagiri`.
  TextRecognitionScript get mlKitScript {
    switch (this) {
      case OcrScript.latin:
        return TextRecognitionScript.latin;
      case OcrScript.devanagari:
        return TextRecognitionScript.devanagiri;
    }
  }

  bool get isSupportedOnCurrentPlatform {
    if (Platform.isAndroid) return true;
    if (Platform.isIOS) return this == OcrScript.latin;
    // Desktop/web: not supported by ML Kit mobile APIs.
    return false;
  }

  static List<OcrScript> supportedOnCurrentPlatform() {
    return OcrScript.values
        .where((script) => script.isSupportedOnCurrentPlatform)
        .toList(growable: false);
  }
}

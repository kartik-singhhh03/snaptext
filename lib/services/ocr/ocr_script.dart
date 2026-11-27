import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Domain recognition scripts / modes supported by SnapText.
///
/// A script is not one language — Latin covers English, French, Spanish, etc.
/// [auto] runs Latin + Devanagari on Android and merges by geometry.
enum OcrScript {
  auto(
    label: 'Auto',
    description:
        'Mixed English + Hindi on Android (runs both recognizers and merges)',
  ),

  latin(
    label: 'Latin',
    description: 'English, French, Spanish, German, and other Latin scripts',
  ),

  /// Domain spelling uses correct English; maps to package `devanagiri`.
  devanagari(
    label: 'Devanagari',
    description: 'Hindi and other Devanagari-script text',
  );

  const OcrScript({required this.label, required this.description});

  final String label;
  final String description;

  bool get isAuto => this == OcrScript.auto;

  /// Package enum mapping. Uses the unusual plugin spelling `devanagiri`.
  /// Not valid for [auto] — callers must branch before invoking ML Kit.
  TextRecognitionScript get mlKitScript {
    switch (this) {
      case OcrScript.auto:
        throw StateError('Auto mode does not map to a single ML Kit script.');
      case OcrScript.latin:
        return TextRecognitionScript.latin;
      case OcrScript.devanagari:
        return TextRecognitionScript.devanagiri;
    }
  }

  bool get isSupportedOnCurrentPlatform {
    if (Platform.isAndroid) return true;
    if (Platform.isIOS) {
      // iOS plugin supports Latin only; Auto degrades to Latin-only.
      return this == OcrScript.latin || this == OcrScript.auto;
    }
    return false;
  }

  static List<OcrScript> supportedOnCurrentPlatform() {
    return OcrScript.values
        .where((script) => script.isSupportedOnCurrentPlatform)
        .toList(growable: false);
  }
}
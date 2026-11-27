import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';

/// Thin wrapper around ML Kit Document Scanner (Android / Play services).
class DocumentScannerBridge {
  const DocumentScannerBridge();

  bool get isAvailable => !kIsWeb && Platform.isAndroid;

  /// Returns JPEG page paths, null if cancelled, throws if unavailable.
  Future<List<String>?> scanJpegPages({int pageLimit = 10}) async {
    if (!isAvailable) {
      throw const DocumentScannerUnavailableException(
        'Document Scanner is Android-only and requires Google Play services.',
      );
    }

    DocumentScanner? scanner;
    try {
      scanner = DocumentScanner(
        options: DocumentScannerOptions(
          documentFormats: {DocumentFormat.jpeg},
          mode: ScannerMode.filter,
          pageLimit: pageLimit.clamp(1, 50),
          isGalleryImport: false,
        ),
      );
      final result = await scanner.scanDocument();
      final images = result.images;
      if (images == null || images.isEmpty) return null;
      return List<String>.from(images);
    } on PlatformException catch (e) {
      if (e.code == 'CANCELLED' ||
          (e.message?.toLowerCase().contains('cancel') ?? false)) {
        return null;
      }
      throw DocumentScannerUnavailableException(
        e.message ?? 'Document Scanner failed',
      );
    } finally {
      await scanner?.close();
    }
  }
}

class DocumentScannerUnavailableException implements Exception {
  const DocumentScannerUnavailableException(this.message);
  final String message;

  @override
  String toString() => message;
}

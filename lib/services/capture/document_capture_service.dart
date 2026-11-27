import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../image/image_selection_service.dart';
import 'document_scanner_bridge.dart';

/// Android ML Kit Document Scanner with graceful fallback to [ImageSelectionService].
///
/// Play services may download scanner models on first use. SnapText does not
/// upload documents. Gallery import and system-camera fallback always remain.
class DocumentCaptureService {
  DocumentCaptureService({
    ImageSelectionService? imageSelection,
    DocumentScannerBridge? scannerBridge,
  })  : _images = imageSelection ?? ImageSelectionService(),
        _scanner = scannerBridge ?? const DocumentScannerBridge();

  final ImageSelectionService _images;
  final DocumentScannerBridge _scanner;

  bool get isDocumentScannerSupported =>
      !kIsWeb && Platform.isAndroid && _scanner.isAvailable;

  String get firstUseNotice =>
      'Document scanning uses Google Play services. A one-time model download '
      'may be required. Pages stay on this device.';

  /// Prefer Document Scanner on Android; fall back to system camera on failure.
  Future<ImagePickResult> captureDocumentPages({int pageLimit = 10}) async {
    if (!isDocumentScannerSupported) {
      return _images.captureImageResult();
    }

    try {
      final paths = await _scanner.scanJpegPages(pageLimit: pageLimit);
      if (paths == null || paths.isEmpty) return const ImagePickCancelled();
      if (paths.length == 1) {
        return ImagePickSingle(XFile(paths.first));
      }
      return ImagePickMultiple(
        paths.map(XFile.new).toList(growable: false),
      );
    } on DocumentScannerUnavailableException {
      return _images.captureImageResult();
    } on PlatformException {
      return _images.captureImageResult();
    } catch (_) {
      return _images.captureImageResult();
    }
  }

  Future<ImagePickResult> importFromGallery() =>
      _images.pickMultipleImagesResult();

  Future<ImagePickResult> captureWithSystemCamera() =>
      _images.captureImageResult();
}

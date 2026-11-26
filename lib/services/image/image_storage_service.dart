import 'dart:io';
import 'dart:math';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Copies picker images into the app-private SnapText documents folder.
class ImageStorageService {
  ImageStorageService({this.documentsDirectory, Random? random})
    : _random = random ?? Random();

  /// When null, resolved lazily via path_provider.
  Directory? documentsDirectory;
  final Random _random;

  static const String relativeImagesDir = 'SnapText/selected_images';

  /// Exposed for unit tests covering unique filename generation.
  static String generateUniqueFileName({
    required String originalName,
    required int timestampMicros,
    required int randomSuffix,
  }) {
    final extension = p.extension(originalName).toLowerCase();
    final safeExt = extension.isEmpty ? '.jpg' : extension;
    return '${timestampMicros}_$randomSuffix$safeExt';
  }

  Future<Directory> _ensureImagesDirectory() async {
    final docs = documentsDirectory ?? await getApplicationDocumentsDirectory();
    documentsDirectory = docs;
    final dir = Directory(p.join(docs.path, relativeImagesDir));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Copies [file] into private storage. Returns the permanent absolute path.
  Future<String> saveImagePermanently(XFile file) async {
    final dir = await _ensureImagesDirectory();
    final uniqueName = generateUniqueFileName(
      originalName: file.name.isNotEmpty ? file.name : file.path,
      timestampMicros: DateTime.now().toUtc().microsecondsSinceEpoch,
      randomSuffix: _random.nextInt(1 << 32),
    );
    final destination = p.join(dir.path, uniqueName);

    try {
      await File(file.path).copy(destination);
    } on FileSystemException {
      // Fallback for content URIs / non-File backed XFiles.
      final bytes = await file.readAsBytes();
      await File(destination).writeAsBytes(bytes, flush: true);
    }

    return destination;
  }

  Future<void> deleteImage(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } on FileSystemException {
      // Ignore delete failures for missing/locked files.
    }
  }

  Future<void> deleteAllTemporarySelections() async {
    try {
      final dir = await _ensureImagesDirectory();
      if (!await dir.exists()) return;
      await for (final entity in dir.list()) {
        if (entity is File) {
          try {
            await entity.delete();
          } on FileSystemException {
            // Continue deleting remaining files.
          }
        }
      }
    } on FileSystemException {
      // Directory may be unavailable; ignore.
    }
  }

  Future<bool> fileExists(String path) async {
    try {
      return await File(path).exists();
    } on FileSystemException {
      return false;
    }
  }

  Future<int> fileSizeBytes(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return 0;
      return await file.length();
    } on FileSystemException {
      return 0;
    }
  }
}

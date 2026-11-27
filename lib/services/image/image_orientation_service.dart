import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

/// Deterministic 90° rotation helpers and file writers for OCR preview.
///
/// Original imports are never overwritten. Working copies are written beside
/// the original under the same directory.
class ImageOrientationService {
  const ImageOrientationService();

  /// Normalize quarter turns into `0..3`.
  static int normalizeQuarterTurns(int turns) {
    final mod = turns % 4;
    return mod < 0 ? mod + 4 : mod;
  }

  /// Clockwise degrees for [quarterTurns] (0, 90, 180, 270).
  static int degreesForQuarterTurns(int quarterTurns) =>
      normalizeQuarterTurns(quarterTurns) * 90;

  /// Apply EXIF bake + clockwise rotation in memory.
  ///
  /// Returns null when bytes cannot be decoded.
  img.Image? transformPixels(Uint8List bytes, {required int quarterTurns}) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    final upright = img.bakeOrientation(decoded);
    final turns = normalizeQuarterTurns(quarterTurns);
    if (turns == 0) return upright;
    return img.copyRotate(upright, angle: degreesForQuarterTurns(turns));
  }

  /// Writes a rotated working copy derived from [originalPath].
  ///
  /// Does not modify [originalPath]. Previous [existingWorkingPath] is deleted
  /// when it differs from the original.
  Future<File> writeRotatedWorkingCopy({
    required String originalPath,
    required int quarterTurns,
    String? existingWorkingPath,
    int jpegQuality = 92,
  }) async {
    final turns = normalizeQuarterTurns(quarterTurns);
    final original = File(originalPath);
    if (!await original.exists()) {
      throw FileSystemException('Original image missing', originalPath);
    }

    if (turns == 0) {
      if (existingWorkingPath != null &&
          existingWorkingPath != originalPath &&
          await File(existingWorkingPath).exists()) {
        try {
          await File(existingWorkingPath).delete();
        } catch (_) {}
      }
      return original;
    }

    final bytes = await original.readAsBytes();
    final transformed = transformPixels(bytes, quarterTurns: turns);
    if (transformed == null) {
      throw const FormatException('Could not decode image for rotation.');
    }

    final ext = p.extension(originalPath).toLowerCase();
    final usePng = ext == '.png';
    final outBytes = usePng
        ? Uint8List.fromList(img.encodePng(transformed))
        : Uint8List.fromList(img.encodeJpg(transformed, quality: jpegQuality));

    final dir = p.dirname(originalPath);
    final stem = p.basenameWithoutExtension(originalPath);
    final outExt = usePng ? '.png' : '.jpg';
    final outPath = p.join(dir, '${stem}_r${degreesForQuarterTurns(turns)}$outExt');
    final outFile = File(outPath);
    await outFile.writeAsBytes(outBytes, flush: true);

    if (existingWorkingPath != null &&
        existingWorkingPath != originalPath &&
        existingWorkingPath != outPath &&
        await File(existingWorkingPath).exists()) {
      try {
        await File(existingWorkingPath).delete();
      } catch (_) {}
    }

    return outFile;
  }
}
import 'package:path/path.dart' as p;

/// Sanitizes document titles into safe export filenames.
abstract final class ExportFilename {
  static const int maxBaseLength = 80;

  /// Returns a filesystem-safe base name without extension.
  static String sanitizeBase(String title) {
    var base = title.trim();
    if (base.isEmpty) base = 'SnapText_document';

    base = base
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^\.+'), '_')
        .replaceAll(RegExp(r'\.+$'), '');

    if (base.isEmpty || base == '_' || base == '.') {
      base = 'SnapText_document';
    }

    if (base.length > maxBaseLength) {
      base = base.substring(0, maxBaseLength);
    }
    return base;
  }

  /// Builds `base.ext`, appending `_2`, `_3`, … when [exists] is true for a path.
  static Future<String> uniquePath({
    required String directory,
    required String title,
    required String extension,
    required Future<bool> Function(String path) exists,
  }) async {
    final ext = extension.startsWith('.') ? extension : '.$extension';
    final base = sanitizeBase(title);
    var candidate = p.join(directory, '$base$ext');
    if (!await exists(candidate)) return candidate;

    var index = 2;
    while (true) {
      candidate = p.join(directory, '${base}_$index$ext');
      if (!await exists(candidate)) return candidate;
      index++;
      if (index > 9999) {
        throw StateError('Could not allocate a unique export filename.');
      }
    }
  }
}

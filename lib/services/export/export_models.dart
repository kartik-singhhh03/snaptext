/// Content snapshot used for export (may include unsaved editor text).
class ExportContent {
  const ExportContent({
    required this.title,
    required this.bodyText,
    this.pageTexts = const [],
    this.pageImagePaths = const [],
    this.createdAt,
  });

  final String title;

  /// Currently visible editor body — preferred over stale SQLite text.
  final String bodyText;

  /// Optional ordered page OCR/original texts for structured multi-page export.
  final List<String> pageTexts;

  /// Ordered page image paths for Scanned PDF (rotated working copies preferred).
  final List<String> pageImagePaths;

  /// Optional document timestamp for Text PDF metadata.
  final DateTime? createdAt;

  bool get isEmpty =>
      bodyText.trim().isEmpty && pageTexts.every((p) => p.trim().isEmpty);

  bool get hasPageImages =>
      pageImagePaths.any((path) => path.trim().isNotEmpty);

  String get resolvedTitle {
    final trimmed = title.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'untitled document') {
      final stamp = createdAt ?? DateTime.now();
      final y = stamp.year.toString().padLeft(4, '0');
      final m = stamp.month.toString().padLeft(2, '0');
      final d = stamp.day.toString().padLeft(2, '0');
      return 'SnapText scan $y-$m-$d';
    }
    return trimmed;
  }
}

enum ExportFormat {
  txt,
  textPdf,
  scannedPdf,
}

class ExportedFile {
  const ExportedFile({
    required this.path,
    required this.format,
    required this.bytesWritten,
  });

  final String path;
  final ExportFormat format;
  final int bytesWritten;
}

class ExportException implements Exception {
  const ExportException(this.message);
  final String message;

  @override
  String toString() => message;
}
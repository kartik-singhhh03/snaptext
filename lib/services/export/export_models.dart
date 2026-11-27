/// One OCR line with geometry for Searchable PDF overlay placement.
///
/// Coordinates are in the same upright image-pixel space as the page image
/// that will be embedded (after EXIF bake / working-copy rotation).
class ExportOcrLine {
  const ExportOcrLine({
    required this.text,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    this.confidence,
  });

  final String text;
  final double left;
  final double top;
  final double width;
  final double height;

  /// Optional ML Kit confidence; never fabricated.
  final double? confidence;

  bool get hasGeometry =>
      width > 0 &&
      height > 0 &&
      left.isFinite &&
      top.isFinite &&
      text.trim().isNotEmpty;
}

/// Per-page OCR overlay for Searchable PDF.
class ExportPageOverlay {
  const ExportPageOverlay({
    required this.pageIndex,
    required this.lines,
    this.sourceImagePath,
  });

  final int pageIndex;
  final String? sourceImagePath;
  final List<ExportOcrLine> lines;

  bool get hasUsableGeometry => lines.any((line) => line.hasGeometry);
}

/// Content snapshot used for export (may include unsaved editor text).
class ExportContent {
  const ExportContent({
    required this.title,
    required this.bodyText,
    this.pageTexts = const [],
    this.pageImagePaths = const [],
    this.pageOverlays = const [],
    this.createdAt,
  });

  final String title;

  /// Currently visible editor body — preferred over stale SQLite text.
  final String bodyText;

  /// Optional ordered page OCR/original texts for structured multi-page export.
  final List<String> pageTexts;

  /// Ordered page image paths for Scanned / Searchable PDF.
  final List<String> pageImagePaths;

  /// Live-session OCR geometry for Searchable PDF (not persisted in SQLite).
  final List<ExportPageOverlay> pageOverlays;

  /// Optional document timestamp for Text PDF metadata.
  final DateTime? createdAt;

  bool get isEmpty =>
      bodyText.trim().isEmpty && pageTexts.every((p) => p.trim().isEmpty);

  bool get hasPageImages =>
      pageImagePaths.any((path) => path.trim().isNotEmpty);

  bool get hasSearchableGeometry =>
      pageOverlays.any((overlay) => overlay.hasUsableGeometry);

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
  searchablePdf,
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

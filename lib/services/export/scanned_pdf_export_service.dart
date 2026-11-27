import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'export_filename.dart';
import 'export_models.dart';

/// Image-based Scanned PDF — one source page image per PDF page.
///
/// Uses the caller's page image paths as-is (rotated working copies from
/// Phase 5A). Does not overwrite originals. Not selectable OCR text.
class ScannedPdfExportService {
  ScannedPdfExportService({
    Directory? Function()? temporaryDirectory,
    this.jpegQuality = 88,
    this.maxEdgePx = 2400,
  }) : _temporaryDirectoryOverride = temporaryDirectory;

  final Directory? Function()? _temporaryDirectoryOverride;
  final int jpegQuality;
  final int maxEdgePx;

  Future<ExportedFile> exportToFile(ExportContent content) async {
    final paths = content.pageImagePaths
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toList(growable: false);

    if (paths.isEmpty) {
      throw const ExportException(
        'Scanned PDF needs page images. Capture or open a document with images first.',
      );
    }

    final bytes = await buildPdfBytes(paths);
    final dir = await _exportDirectory();
    final path = await ExportFilename.uniquePath(
      directory: dir.path,
      title: '${content.resolvedTitle}_scan',
      extension: '.pdf',
      exists: (candidate) async => File(candidate).exists(),
    );
    final file = File(path);
    await file.writeAsBytes(bytes, flush: true);
    return ExportedFile(
      path: file.path,
      format: ExportFormat.scannedPdf,
      bytesWritten: bytes.length,
    );
  }

  Future<Uint8List> buildPdfBytes(List<String> imagePaths) async {
    final document = pw.Document(
      title: 'SnapText scanned export',
      creator: 'SnapText',
    );

    var added = 0;
    for (final imagePath in imagePaths) {
      final file = File(imagePath);
      if (!await file.exists()) {
        throw const ExportException(
          'A page image is missing and cannot be included in the scanned PDF.',
        );
      }

      // Read + encode one page at a time to limit peak memory.
      final raw = await file.readAsBytes();
      final prepared = _preparePage(raw);
      final pageFormat = _pageFormatFor(prepared.width, prepared.height);
      final memoryImage = pw.MemoryImage(prepared.bytes);

      document.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: const pw.EdgeInsets.all(18),
          build: (context) {
            return pw.Center(
              child: pw.Image(memoryImage, fit: pw.BoxFit.contain),
            );
          },
        ),
      );
      added++;
    }

    if (added == 0) {
      throw const ExportException('No page images were available for export.');
    }

    return Uint8List.fromList(await document.save());
  }

  /// Downscale very large edges and re-encode as JPEG for stable PDF size.
  /// Leaves originals untouched; operates only on in-memory copies.
  _PreparedPage _preparePage(Uint8List raw) {
    final decoded = img.decodeImage(raw);
    if (decoded == null) {
      throw const ExportException(
        'Could not decode a page image for the scanned PDF.',
      );
    }

    img.Image working = img.bakeOrientation(decoded);
    final maxEdge =
        working.width > working.height ? working.width : working.height;
    if (maxEdge > maxEdgePx) {
      final scale = maxEdgePx / maxEdge;
      working = img.copyResize(
        working,
        width: (working.width * scale).round().clamp(1, maxEdgePx),
        height: (working.height * scale).round().clamp(1, maxEdgePx),
        interpolation: img.Interpolation.linear,
      );
    }

    return _PreparedPage(
      bytes: Uint8List.fromList(
        img.encodeJpg(working, quality: jpegQuality),
      ),
      width: working.width,
      height: working.height,
    );
  }

  PdfPageFormat _pageFormatFor(int width, int height) {
    const a4 = PdfPageFormat.a4;
    final landscape = width > height;
    return landscape ? a4.landscape : a4;
  }

  Future<Directory> _exportDirectory() async {
    final override = _temporaryDirectoryOverride?.call();
    if (override != null) {
      if (!await override.exists()) {
        await override.create(recursive: true);
      }
      return override;
    }
    final base = await getTemporaryDirectory();
    final dir = Directory(p.join(base.path, 'SnapText', 'exports'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}

class _PreparedPage {
  const _PreparedPage({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;
}
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../ocr/ocr_line.dart';
import '../ocr/ocr_result.dart';
import 'export_filename.dart';
import 'export_models.dart';
import 'pdf_coordinate_mapper.dart';
import 'pdf_export_service.dart';

/// Searchable PDF: original page image + invisible OCR text at real boxes.
///
/// Uses [PdfTextRenderingMode.invisible] so text remains extractable/searchable
/// without covering the page image. Falls back with a clear error when a page
/// has an image but no reliable OCR geometry.
class SearchablePdfExportService {
  SearchablePdfExportService({
    Directory? Function()? temporaryDirectory,
    Future<ByteData> Function(String asset)? loadAsset,
    this.jpegQuality = 88,
    this.maxEdgePx = 2400,
    this.pageMarginPt = 18,
    this.compress = true,
  })  : _temporaryDirectoryOverride = temporaryDirectory,
        _loadAsset = loadAsset ?? rootBundle.load;

  final Directory? Function()? _temporaryDirectoryOverride;
  final Future<ByteData> Function(String asset) _loadAsset;
  final int jpegQuality;
  final int maxEdgePx;
  final double pageMarginPt;

  /// When false, content streams stay plaintext (useful for unit tests).
  final bool compress;

  Future<ExportedFile> exportToFile(ExportContent content) async {
    final paths = content.pageImagePaths
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toList(growable: false);

    if (paths.isEmpty) {
      throw const ExportException(
        'Searchable PDF needs page images. Capture or open a document with images first.',
      );
    }

    final overlays = content.pageOverlays;
    if (!_hasAnyGeometry(overlays)) {
      throw const ExportException(
        'Searchable PDF needs OCR line positions from this scan session. '
        'Use Scanned PDF for appearance-only, or re-scan to capture layout.',
      );
    }

    final bytes = await buildPdfBytes(
      imagePaths: paths,
      overlays: overlays,
      title: content.resolvedTitle,
    );
    final dir = await _exportDirectory();
    final path = await ExportFilename.uniquePath(
      directory: dir.path,
      title: '${content.resolvedTitle}_searchable',
      extension: '.pdf',
      exists: (candidate) async => File(candidate).exists(),
    );
    final file = File(path);
    await file.writeAsBytes(bytes, flush: true);
    return ExportedFile(
      path: file.path,
      format: ExportFormat.searchablePdf,
      bytesWritten: bytes.length,
    );
  }

  Future<Uint8List> buildPdfBytes({
    required List<String> imagePaths,
    required List<ExportPageOverlay> overlays,
    required String title,
  }) async {
    final latinData = await _loadAsset(PdfExportService.latinFontAsset);
    final devaData = await _loadAsset(PdfExportService.devanagariFontAsset);
    final latin = pw.Font.ttf(latinData);
    final devanagari = pw.Font.ttf(devaData);

    final document = pw.Document(
      title: title,
      creator: 'SnapText',
      compress: compress,
      theme: pw.ThemeData.withFont(base: latin, fontFallback: [devanagari]),
    );

    var added = 0;
    for (var i = 0; i < imagePaths.length; i++) {
      final imagePath = imagePaths[i];
      final file = File(imagePath);
      if (!await file.exists()) {
        throw const ExportException(
          'A page image is missing and cannot be included in the searchable PDF.',
        );
      }

      final raw = await file.readAsBytes();
      final prepared = _preparePage(raw);
      final overlay = _overlayForPage(
        overlays: overlays,
        pageIndex: i,
        imagePath: imagePath,
      );
      final lines = _usableLines(overlay);

      final pageFormat = _pageFormatFor(prepared.width, prepared.height);
      final contentWidth = pageFormat.width - (pageMarginPt * 2);
      final contentHeight = pageFormat.height - (pageMarginPt * 2);
      final viewport = Rect.fromLTWH(0, 0, contentWidth, contentHeight);
      final imageSize = Size(
        prepared.width.toDouble(),
        prepared.height.toDouble(),
      );
      final placed = PdfCoordinateMapper.fittedImageRect(
        imageSize: imageSize,
        viewport: viewport,
      );
      final memoryImage = pw.MemoryImage(prepared.bytes);

      // Scale OCR boxes if the embedded image was downscaled after bake.
      final scaleSx = prepared.width / math.max(1, prepared.sourceWidth);
      final scaleSy = prepared.height / math.max(1, prepared.sourceHeight);

      document.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: pw.EdgeInsets.all(pageMarginPt),
          build: (context) {
            final children = <pw.Widget>[
              pw.Positioned(
                left: placed.left,
                top: placed.top,
                child: pw.SizedBox(
                  width: placed.width,
                  height: placed.height,
                  child: pw.Image(memoryImage, fit: pw.BoxFit.fill),
                ),
              ),
            ];

            for (final line in lines) {
              final sourceBox = Rect.fromLTWH(
                line.left * scaleSx,
                line.top * scaleSy,
                line.width * scaleSx,
                line.height * scaleSy,
              );
              final pdfBox = PdfCoordinateMapper.imageBoxToPdf(
                imageBox: sourceBox,
                imageSize: imageSize,
                placedImageRect: placed,
              );
              if (pdfBox.width <= 0 || pdfBox.height <= 0) continue;
              final fontSize = PdfCoordinateMapper.fontSizeForBox(pdfBox);
              final boxW = math.max(pdfBox.width, fontSize);
              final boxH = math.max(pdfBox.height, fontSize);
              children.add(
                pw.Positioned(
                  left: pdfBox.left,
                  top: pdfBox.top,
                  child: pw.SizedBox(
                    width: boxW,
                    height: boxH,
                    child: pw.Text(
                      line.text,
                      maxLines: 1,
                      softWrap: false,
                      overflow: pw.TextOverflow.visible,
                      style: pw.TextStyle(
                        fontSize: fontSize,
                        lineSpacing: 0,
                        renderingMode: PdfTextRenderingMode.invisible,
                      ),
                    ),
                  ),
                ),
              );
            }

            return pw.Stack(children: children);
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

  bool _hasAnyGeometry(List<ExportPageOverlay> overlays) {
    for (final overlay in overlays) {
      if (_usableLines(overlay).isNotEmpty) return true;
    }
    return false;
  }

  List<ExportOcrLine> _usableLines(ExportPageOverlay? overlay) {
    if (overlay == null) return const [];
    return sortedForReadingOrder(
      overlay.lines.where((line) => line.hasGeometry),
    );
  }

  /// Top-to-bottom, then left-to-right — multi-column friendly reading order.
  static List<ExportOcrLine> sortedForReadingOrder(
    Iterable<ExportOcrLine> lines,
  ) {
    final usable = lines.toList();
    usable.sort((a, b) {
      final dy = a.top.compareTo(b.top);
      if (dy != 0) return dy;
      return a.left.compareTo(b.left);
    });
    return usable;
  }

  ExportPageOverlay? _overlayForPage({
    required List<ExportPageOverlay> overlays,
    required int pageIndex,
    required String imagePath,
  }) {
    for (final overlay in overlays) {
      if (overlay.pageIndex == pageIndex) return overlay;
    }
    for (final overlay in overlays) {
      if (overlay.sourceImagePath == imagePath) return overlay;
    }
    if (pageIndex >= 0 && pageIndex < overlays.length) {
      return overlays[pageIndex];
    }
    return null;
  }

  _PreparedSearchablePage _preparePage(Uint8List raw) {
    final decoded = img.decodeImage(raw);
    if (decoded == null) {
      throw const ExportException(
        'Could not decode a page image for the searchable PDF.',
      );
    }

    img.Image working = img.bakeOrientation(decoded);
    final sourceWidth = working.width;
    final sourceHeight = working.height;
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

    return _PreparedSearchablePage(
      bytes: Uint8List.fromList(
        img.encodeJpg(working, quality: jpegQuality),
      ),
      width: working.width,
      height: working.height,
      sourceWidth: sourceWidth,
      sourceHeight: sourceHeight,
    );
  }

  PdfPageFormat _pageFormatFor(int width, int height) {
    const a4 = PdfPageFormat.a4;
    return width > height ? a4.landscape : a4;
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

class _PreparedSearchablePage {
  const _PreparedSearchablePage({
    required this.bytes,
    required this.width,
    required this.height,
    required this.sourceWidth,
    required this.sourceHeight,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final int sourceWidth;
  final int sourceHeight;
}

/// Helpers shared by export UI / tests.
abstract final class SearchablePdfOverlayBuilder {
  static ExportPageOverlay fromOcrResult({
    required OcrResult result,
    required int pageIndex,
  }) {
    final lines = <ExportOcrLine>[];
    for (final block in result.blocks) {
      for (final OcrLine line in block.lines) {
        final box = line.boundingBox;
        if (line.text.trim().isEmpty) continue;
        if (box.width <= 0 || box.height <= 0) continue;
        lines.add(
          ExportOcrLine(
            text: line.text,
            left: box.left,
            top: box.top,
            width: box.width,
            height: box.height,
            confidence: line.confidence,
          ),
        );
      }
    }
    return ExportPageOverlay(
      pageIndex: pageIndex,
      sourceImagePath: result.sourceImagePath,
      lines: lines,
    );
  }
}

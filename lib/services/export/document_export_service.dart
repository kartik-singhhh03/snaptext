import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'document_share_service.dart';
import 'export_models.dart';
import 'pdf_export_service.dart';
import 'scanned_pdf_export_service.dart';
import 'searchable_pdf_export_service.dart';
import 'txt_export_service.dart';

/// Facade for generating and sharing TXT / Text PDF / Scanned / Searchable PDF.
class DocumentExportService {
  DocumentExportService({
    required TxtExportService txtExportService,
    required PdfExportService pdfExportService,
    required ScannedPdfExportService scannedPdfExportService,
    required SearchablePdfExportService searchablePdfExportService,
    required DocumentShareService shareService,
  })  : _txt = txtExportService,
        _pdf = pdfExportService,
        _scanned = scannedPdfExportService,
        _searchable = searchablePdfExportService,
        _share = shareService;

  final TxtExportService _txt;
  final PdfExportService _pdf;
  final ScannedPdfExportService _scanned;
  final SearchablePdfExportService _searchable;
  final DocumentShareService _share;

  bool _busy = false;
  bool get isBusy => _busy;

  Future<ExportedFile> export({
    required ExportContent content,
    required ExportFormat format,
  }) async {
    if (_busy) {
      throw const ExportException('An export is already in progress.');
    }
    _busy = true;
    try {
      await _cleanupOldExports();
      switch (format) {
        case ExportFormat.txt:
          return await _txt.exportToFile(content);
        case ExportFormat.textPdf:
          return await _pdf.exportToFile(content);
        case ExportFormat.scannedPdf:
          return await _scanned.exportToFile(content);
        case ExportFormat.searchablePdf:
          return await _searchable.exportToFile(content);
      }
    } finally {
      _busy = false;
    }
  }

  Future<ExportedFile> exportAndShare({
    required ExportContent content,
    required ExportFormat format,
  }) async {
    final file = await export(content: content, format: format);
    await _share.shareExportedFile(
      file,
      subject: content.resolvedTitle,
    );
    return file;
  }

  Future<void> _cleanupOldExports() async {
    try {
      final base = await getTemporaryDirectory();
      final dir = Directory(p.join(base.path, 'SnapText', 'exports'));
      if (!await dir.exists()) return;
      final cutoff = DateTime.now().subtract(const Duration(days: 1));
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        final stat = await entity.stat();
        if (stat.modified.isBefore(cutoff)) {
          try {
            await entity.delete();
          } catch (_) {}
        }
      }
    } catch (_) {}
  }
}
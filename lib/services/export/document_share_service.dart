import 'dart:io';

import 'package:share_plus/share_plus.dart';

import 'export_models.dart';

/// Shares locally generated export files via the platform share sheet.
class DocumentShareService {
  DocumentShareService({this.shareFiles});

  final Future<ShareResult> Function({
    required List<XFile> files,
    String? subject,
  })? shareFiles;

  Future<void> shareExportedFile(ExportedFile file, {String? subject}) async {
    final path = file.path;
    if (!await File(path).exists()) {
      throw const ExportException(
        'The exported file is missing and cannot be shared.',
      );
    }

    final mime = file.format == ExportFormat.textPdf ||
            file.format == ExportFormat.scannedPdf ||
            file.format == ExportFormat.searchablePdf
        ? 'application/pdf'
        : 'text/plain';
    final xFile = XFile(path, mimeType: mime);

    final custom = shareFiles;
    if (custom != null) {
      await custom(files: [xFile], subject: subject);
      return;
    }

    await SharePlus.instance.share(
      ShareParams(files: [xFile], subject: subject),
    );
  }
}

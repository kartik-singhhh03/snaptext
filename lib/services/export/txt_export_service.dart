import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'export_filename.dart';
import 'export_models.dart';

/// Builds UTF-8 TXT files for SnapText documents.
class TxtExportService {
  TxtExportService({Directory? Function()? temporaryDirectory})
    : _temporaryDirectoryOverride = temporaryDirectory;

  final Directory? Function()? _temporaryDirectoryOverride;

  /// Assembles export text. Prefer [ExportContent.bodyText] (unsaved editor).
  String buildText(ExportContent content) {
    final buffer = StringBuffer();
    final title = content.title.trim().isEmpty
        ? 'Untitled document'
        : content.title.trim();
    buffer.writeln(title);
    buffer.writeln();

    final body = content.bodyText;
    if (body.trim().isNotEmpty) {
      buffer.write(body);
      if (!body.endsWith('\n')) buffer.writeln();
      return buffer.toString();
    }

    if (content.pageTexts.isNotEmpty) {
      for (var i = 0; i < content.pageTexts.length; i++) {
        if (i > 0) buffer.writeln();
        if (content.pageTexts.length > 1) {
          buffer.writeln('--- Page ${i + 1} ---');
        }
        buffer.writeln(content.pageTexts[i]);
      }
      return buffer.toString();
    }

    buffer.writeln('(No text)');
    return buffer.toString();
  }

  Future<ExportedFile> exportToFile(ExportContent content) async {
    final text = buildText(content);
    final bytes = utf8.encode(text);

    final dir = await _exportDirectory();
    final path = await ExportFilename.uniquePath(
      directory: dir.path,
      title: content.title,
      extension: '.txt',
      exists: (candidate) async => File(candidate).exists(),
    );

    final file = File(path);
    await file.writeAsBytes(bytes, flush: true);

    return ExportedFile(
      path: file.path,
      format: ExportFormat.txt,
      bytesWritten: bytes.length,
    );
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

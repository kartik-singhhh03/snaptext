import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'export_filename.dart';
import 'export_models.dart';

/// Professional Text PDF generation using bundled Noto fonts.
///
/// Devanagari note: package:pdf embeds Unicode TrueType glyphs but does not
/// apply OpenType GSUB/GPOS shaping. Prefer Scanned PDF or TXT for Hindi
/// visual/archival fidelity.
class PdfExportService {
  PdfExportService({
    Directory? Function()? temporaryDirectory,
    Future<ByteData> Function(String asset)? loadAsset,
  })  : _temporaryDirectoryOverride = temporaryDirectory,
        _loadAsset = loadAsset ?? rootBundle.load;

  final Directory? Function()? _temporaryDirectoryOverride;
  final Future<ByteData> Function(String asset) _loadAsset;

  static const latinFontAsset = 'assets/fonts/NotoSans-Regular.ttf';
  static const latinBoldFontAsset = 'assets/fonts/NotoSans-Regular.ttf';
  static const devanagariFontAsset =
      'assets/fonts/NotoSansDevanagari-Regular.ttf';

  static const _ink = PdfColor.fromInt(0xFF1F2933);
  static const _muted = PdfColor.fromInt(0xFF6B7280);
  static const _rule = PdfColor.fromInt(0xFFD1D5DB);

  static bool containsDevanagari(String text) {
    return text.runes.any((r) => r >= 0x0900 && r <= 0x097F);
  }

  Future<ExportedFile> exportToFile(ExportContent content) async {
    final bytes = await buildPdfBytes(content);
    final dir = await _exportDirectory();
    final path = await ExportFilename.uniquePath(
      directory: dir.path,
      title: content.resolvedTitle,
      extension: '.pdf',
      exists: (candidate) async => File(candidate).exists(),
    );
    final file = File(path);
    await file.writeAsBytes(bytes, flush: true);
    return ExportedFile(
      path: file.path,
      format: ExportFormat.textPdf,
      bytesWritten: bytes.length,
    );
  }

  Future<Uint8List> buildPdfBytes(ExportContent content) async {
    try {
      final latinData = await _loadAsset(latinFontAsset);
      final boldData = await _loadAsset(latinBoldFontAsset);
      final devaData = await _loadAsset(devanagariFontAsset);
      final latin = pw.Font.ttf(latinData);
      final bold = pw.Font.ttf(boldData);
      final devanagari = pw.Font.ttf(devaData);

      final title = content.resolvedTitle;
      final sections = _resolveSections(content);
      final sample = StringBuffer(title);
      for (final section in sections) {
        sample.write(section);
      }
      final needsDevanagari = containsDevanagari(sample.toString());
      final created = content.createdAt ?? DateTime.now();
      final dateLabel = DateFormat.yMMMMd().add_jm().format(created);

      final theme = pw.ThemeData.withFont(
        base: latin,
        bold: bold,
        fontFallback: [devanagari],
      );

      final document = pw.Document(
        title: title,
        creator: 'SnapText',
        theme: theme,
      );

      document.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(54, 54, 54, 60),
          footer: (context) => _buildFooter(
            context: context,
            needsDevanagari: needsDevanagari,
          ),
          build: (context) {
            final widgets = <pw.Widget>[
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: _ink,
                  lineSpacing: 2,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                dateLabel,
                style: const pw.TextStyle(fontSize: 9, color: _muted),
              ),
              pw.SizedBox(height: 10),
              pw.Divider(color: _rule, thickness: 0.8),
              pw.SizedBox(height: 14),
            ];

            if (sections.isEmpty) {
              widgets.add(
                pw.Text(
                  '(No text)',
                  style: const pw.TextStyle(fontSize: 11.5, color: _muted),
                ),
              );
            } else if (sections.length == 1) {
              widgets.addAll(_bodyParagraphs(sections.first));
            } else {
              for (var i = 0; i < sections.length; i++) {
                if (i > 0) {
                  widgets.add(pw.SizedBox(height: 16));
                  widgets.add(
                    pw.Text(
                      'Page ${i + 1}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: _muted,
                      ),
                    ),
                  );
                  widgets.add(pw.SizedBox(height: 8));
                }
                widgets.addAll(_bodyParagraphs(sections[i]));
              }
            }
            return widgets;
          },
        ),
      );

      return Uint8List.fromList(await document.save());
    } catch (error) {
      throw ExportException('Could not create the PDF. ${error.toString()}');
    }
  }

  List<pw.Widget> _bodyParagraphs(String text) {
    final trimmed = text.trimRight();
    if (trimmed.trim().isEmpty) {
      return [
        pw.Text(
          '(No text)',
          style: const pw.TextStyle(fontSize: 11.5, color: _muted),
        ),
      ];
    }

    final chunks = trimmed
        .split(RegExp(r'\n\s*\n'))
        .map((chunk) => chunk.trimRight())
        .where((chunk) => chunk.trim().isNotEmpty)
        .toList(growable: false);

    if (chunks.isEmpty) {
      return [
        pw.Paragraph(
          text: trimmed,
          style: const pw.TextStyle(
            fontSize: 11.5,
            color: _ink,
            lineSpacing: 3.5,
          ),
        ),
      ];
    }

    final widgets = <pw.Widget>[];
    for (var i = 0; i < chunks.length; i++) {
      if (i > 0) widgets.add(pw.SizedBox(height: 8));
      widgets.add(
        pw.Paragraph(
          text: chunks[i],
          style: const pw.TextStyle(
            fontSize: 11.5,
            color: _ink,
            lineSpacing: 3.5,
          ),
        ),
      );
    }
    return widgets;
  }

  pw.Widget _buildFooter({
    required pw.Context context,
    required bool needsDevanagari,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Divider(color: _rule, thickness: 0.6),
        pw.SizedBox(height: 6),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'SnapText',
              style: const pw.TextStyle(fontSize: 8, color: _muted),
            ),
            pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 8, color: _muted),
            ),
          ],
        ),
        if (needsDevanagari) ...[
          pw.SizedBox(height: 3),
          pw.Text(
            'Hindi shaping may be imperfect in Text PDF. Prefer Scanned PDF or TXT.',
            style: const pw.TextStyle(fontSize: 7.5, color: _muted),
          ),
        ],
      ],
    );
  }

  /// Prefer live editor body; otherwise ordered page texts.
  List<String> _resolveSections(ExportContent content) {
    if (content.bodyText.trim().isNotEmpty) {
      return [content.bodyText];
    }
    if (content.pageTexts.isNotEmpty) {
      return content.pageTexts
          .map((page) => page.trimRight())
          .where((page) => page.trim().isNotEmpty)
          .toList(growable: false);
    }
    return const [];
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
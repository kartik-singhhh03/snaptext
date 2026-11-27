import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:snaptext/services/export/document_export_service.dart';
import 'package:snaptext/services/export/document_share_service.dart';
import 'package:snaptext/services/export/export_models.dart';
import 'package:snaptext/services/export/pdf_export_service.dart';
import 'package:snaptext/services/export/scanned_pdf_export_service.dart';
import 'package:snaptext/services/export/searchable_pdf_export_service.dart';
import 'package:snaptext/services/export/txt_export_service.dart';

class _SlowTxt extends TxtExportService {
  _SlowTxt(Directory dir) : super(temporaryDirectory: () => dir);

  @override
  Future<ExportedFile> exportToFile(ExportContent content) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    return super.exportToFile(content);
  }
}

class _StubPdf extends PdfExportService {
  _StubPdf(this._dir) : super(temporaryDirectory: () => _dir);

  final Directory _dir;

  @override
  Future<ExportedFile> exportToFile(ExportContent content) async {
    final file = File('${_dir.path}/stub_text.pdf');
    await file.writeAsBytes(Uint8List.fromList([37, 80, 68, 70]), flush: true);
    return ExportedFile(
      path: file.path,
      format: ExportFormat.textPdf,
      bytesWritten: 4,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late List<String> sharedPaths;
  late DocumentExportService service;

  DocumentExportService buildService({TxtExportService? txt}) {
    return DocumentExportService(
      txtExportService: txt ?? TxtExportService(temporaryDirectory: () => tempDir),
      pdfExportService: _StubPdf(tempDir),
      scannedPdfExportService:
          ScannedPdfExportService(temporaryDirectory: () => tempDir),
      searchablePdfExportService:
          SearchablePdfExportService(temporaryDirectory: () => tempDir),
      shareService: DocumentShareService(
        shareFiles: ({required files, String? subject}) async {
          sharedPaths.addAll(files.map((f) => f.path));
          return ShareResult.unavailable;
        },
      ),
    );
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('snaptext_export_facade_');
    sharedPaths = [];
    service = buildService();
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('exportAndShare creates file then shares it', () async {
    final file = await service.exportAndShare(
      content: const ExportContent(title: 'ShareMe', bodyText: 'hello'),
      format: ExportFormat.txt,
    );
    expect(File(file.path).existsSync(), isTrue);
    expect(sharedPaths, contains(file.path));
  });

  test('blocks concurrent exports', () async {
    service = buildService(txt: _SlowTxt(tempDir));

    final first = service.export(
      content: const ExportContent(title: 'A', bodyText: '1'),
      format: ExportFormat.txt,
    );
    await Future<void>.delayed(Duration.zero);
    expect(
      () => service.export(
        content: const ExportContent(title: 'B', bodyText: '2'),
        format: ExportFormat.txt,
      ),
      throwsA(isA<ExportException>()),
    );
    await first;
  });

  test('routes textPdf, scannedPdf, and searchablePdf formats', () async {
    final textPdf = await service.export(
      content: const ExportContent(title: 'Text', bodyText: 'Hello'),
      format: ExportFormat.textPdf,
    );
    expect(textPdf.format, ExportFormat.textPdf);
    expect(File(textPdf.path).existsSync(), isTrue);

    expect(
      () => service.export(
        content: const ExportContent(title: 'NoImages', bodyText: 'x'),
        format: ExportFormat.scannedPdf,
      ),
      throwsA(isA<ExportException>()),
    );

    expect(
      () => service.export(
        content: const ExportContent(
          title: 'NoGeometry',
          bodyText: 'x',
          pageImagePaths: ['missing.jpg'],
        ),
        format: ExportFormat.searchablePdf,
      ),
      throwsA(isA<ExportException>()),
    );
  });

  test('missing file share fails', () async {
    final share = DocumentShareService();
    expect(
      () => share.shareExportedFile(
        const ExportedFile(
          path: r'D:\missing\nope.txt',
          format: ExportFormat.txt,
          bytesWritten: 0,
        ),
      ),
      throwsA(isA<ExportException>()),
    );
  });
}
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/app.dart';
import 'package:snaptext/core/routing/app_router.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/features/editor/presentation/editor_screen.dart';
import 'package:snaptext/services/documents/providers/document_providers.dart';
import 'package:snaptext/services/export/document_export_service.dart';
import 'package:snaptext/services/export/document_share_service.dart';
import 'package:snaptext/services/export/export_models.dart';
import 'package:snaptext/services/export/export_providers.dart';
import 'package:snaptext/services/export/pdf_export_service.dart';
import 'package:snaptext/services/export/scanned_pdf_export_service.dart';
import 'package:snaptext/services/export/searchable_pdf_export_service.dart';
import 'package:snaptext/services/export/txt_export_service.dart';
import 'package:snaptext/services/image/image_selection_provider.dart';
import 'package:snaptext/services/image/image_storage_service.dart';
import 'package:snaptext/services/ocr/ocr_block.dart';
import 'package:snaptext/services/ocr/ocr_line.dart';
import 'package:snaptext/services/ocr/ocr_result.dart';
import 'package:snaptext/services/ocr/ocr_script.dart';
import 'package:snaptext/services/ocr/ocr_service_provider.dart';

import '../helpers/fake_document_repository.dart';
import '../helpers/fake_image_selection_service.dart';
import '../helpers/ads_test_overrides.dart';

class _RecordingExportService extends DocumentExportService {
  _RecordingExportService({
    required super.txtExportService,
    required super.pdfExportService,
    required super.scannedPdfExportService,
    required super.searchablePdfExportService,
    required super.shareService,
  });

  final List<ExportFormat> formats = [];
  ExportContent? lastContent;

  @override
  Future<ExportedFile> exportAndShare({
    required ExportContent content,
    required ExportFormat format,
  }) async {
    formats.add(format);
    lastContent = content;
    return ExportedFile(
      path: 'memory://${format.name}',
      format: format,
      bytesWritten: content.bodyText.length,
    );
  }
}

Uint8List _tinyJpeg() {
  final image = img.Image(width: 8, height: 12);
  img.fill(image, color: img.ColorRgb8(10, 20, 30));
  return Uint8List.fromList(img.encodeJpg(image, quality: 80));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late SharedPreferences prefs;
  late _RecordingExportService exportService;
  late String pageImagePath;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    tempRoot = await Directory.systemTemp.createTemp('snaptext_export_ui_');
    pageImagePath = p.join(tempRoot.path, 'rotated_page.jpg');
    await File(pageImagePath).writeAsBytes(_tinyJpeg(), flush: true);
    exportService = _RecordingExportService(
      txtExportService: TxtExportService(temporaryDirectory: () => tempRoot),
      pdfExportService: PdfExportService(temporaryDirectory: () => tempRoot),
      scannedPdfExportService:
          ScannedPdfExportService(temporaryDirectory: () => tempRoot),
      searchablePdfExportService:
          SearchablePdfExportService(temporaryDirectory: () => tempRoot),
      shareService: DocumentShareService(),
    );
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<void> pumpEditor(WidgetTester tester) async {
    final view = tester.view;
    view.physicalSize = const Size(1400, 2800);
    view.devicePixelRatio = 1;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    final ocrSeed = OcrSessionState(
      status: OcrStatus.success,
      results: [
        OcrResult(
          id: 'r1',
          sourceImagePath: pageImagePath,
          fullText: 'Original OCR CO1',
          script: OcrScript.latin,
          processedAt: DateTime.utc(2026, 1, 1),
          blocks: const [
            OcrBlock(
              text: 'Original OCR CO1',
              boundingBox: Rect.fromLTWH(0, 0, 200, 40),
              cornerPoints: [],
              recognizedLanguages: ['en'],
              lines: [
                OcrLine(
                  text: 'Original OCR',
                  boundingBox: Rect.fromLTWH(10, 10, 120, 18),
                  cornerPoints: [],
                  recognizedLanguages: ['en'],
                ),
                OcrLine(
                  text: 'CO1',
                  boundingBox: Rect.fromLTWH(150, 10, 40, 18),
                  cornerPoints: [],
                  recognizedLanguages: ['en'],
                  confidence: 0.95,
                ),
              ],
            ),
          ],
        ),
      ],
    );

    final router = createAppRouter(initialLocation: AppRoutes.editor);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...disableAdsOverrides(),
          sharedPreferencesProvider.overrideWithValue(prefs),
          imageSelectionServiceProvider.overrideWithValue(
            FakeImageSelectionService(),
          ),
          imageStorageServiceProvider.overrideWithValue(
            ImageStorageService(documentsDirectory: tempRoot),
          ),
          documentRepositoryProvider.overrideWithValue(
            FakeDocumentRepository(),
          ),
          ocrSessionProvider.overrideWith(() => _SeededOcr(ocrSeed)),
          documentExportServiceProvider.overrideWithValue(exportService),
        ],
        child: SnapTextApp(router: router, skipLostDataRecovery: true, skipAdBootstrap: true, skipSubscriptionBootstrap: true),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('Export sheet lists TXT, Text, Scanned, and Searchable PDF', (
    tester,
  ) async {
    await pumpEditor(tester);
    expect(find.byType(EditorScreen), findsOneWidget);
    expect(find.byTooltip('Export'), findsOneWidget);
    expect(find.text('Export TXT'), findsOneWidget);
    expect(find.text('Text PDF'), findsOneWidget);
    expect(find.text('Scanned PDF'), findsOneWidget);
    expect(find.text('Searchable PDF'), findsOneWidget);

    await tester.tap(find.byTooltip('Export'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Export Document'), findsOneWidget);
    expect(find.text('Plain Text (.txt)'), findsOneWidget);
    expect(find.text('Text PDF'), findsWidgets);
    expect(find.text('Scanned PDF'), findsWidgets);
    expect(find.text('Searchable PDF'), findsWidgets);
    expect(
      find.text('Original appearance plus searchable OCR.'),
      findsOneWidget,
    );
  });

  testWidgets('TXT export uses unsaved editor text', (tester) async {
    await pumpEditor(tester);

    await tester.enterText(find.byType(TextField).at(1), 'Unsaved export body');
    await tester.pump();

    await tester.tap(find.text('Export TXT'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(exportService.formats, contains(ExportFormat.txt));
    expect(
      exportService.lastContent?.bodyText,
      contains('Unsaved export body'),
    );
  });

  testWidgets('Text PDF option invokes text PDF exporter', (tester) async {
    await pumpEditor(tester);
    await tester.tap(find.text('Text PDF'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(exportService.formats, contains(ExportFormat.textPdf));
  });

  testWidgets('Scanned PDF uses OCR session image paths', (tester) async {
    await pumpEditor(tester);
    await tester.ensureVisible(find.text('Scanned PDF').first);
    await tester.tap(find.text('Scanned PDF').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(exportService.formats, contains(ExportFormat.scannedPdf));
    expect(
      exportService.lastContent?.pageImagePaths,
      contains(pageImagePath),
    );
  });

  testWidgets('Searchable PDF includes session OCR overlays', (tester) async {
    await pumpEditor(tester);
    await tester.ensureVisible(find.text('Searchable PDF').first);
    await tester.tap(find.text('Searchable PDF').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(exportService.formats, contains(ExportFormat.searchablePdf));
    final overlays = exportService.lastContent?.pageOverlays ?? const [];
    expect(overlays, isNotEmpty);
    expect(overlays.first.hasUsableGeometry, isTrue);
    expect(
      overlays.first.lines.any((line) => line.text == 'CO1'),
      isTrue,
    );
  });

  testWidgets('cancellation leaves export idle', (tester) async {
    await pumpEditor(tester);
    await tester.tap(find.byTooltip('Export'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Export Document'), findsOneWidget);
    // Dismiss sheet without choosing a format (user cancel).
    Navigator.of(tester.element(find.text('Export Document'))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(exportService.formats, isEmpty);
    expect(find.text('Export Document'), findsNothing);
  });
}

class _SeededOcr extends OcrSessionController {
  _SeededOcr(this.seed);
  final OcrSessionState seed;

  @override
  OcrSessionState build() => seed;
}

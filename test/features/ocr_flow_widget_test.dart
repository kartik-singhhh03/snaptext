import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/app.dart';
import 'package:snaptext/core/routing/app_router.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/features/editor/presentation/editor_screen.dart';
import 'package:snaptext/features/preview/presentation/image_preview_screen.dart';
import 'package:snaptext/services/documents/providers/document_providers.dart';
import 'package:snaptext/services/image/image_selection_provider.dart';
import 'package:snaptext/services/image/image_storage_service.dart';
import 'package:snaptext/services/image/selected_image.dart';
import 'package:snaptext/services/ocr/fake_ocr_service.dart';
import 'package:snaptext/services/ocr/ocr_exception.dart';
import 'package:snaptext/services/ocr/ocr_result.dart';
import 'package:snaptext/services/ocr/ocr_script.dart';
import 'package:snaptext/services/ocr/ocr_service_provider.dart';

import '../helpers/fake_document_repository.dart';
import '../helpers/fake_image_selection_service.dart';
import '../helpers/ads_test_overrides.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late SharedPreferences prefs;
  late FakeImageSelectionService fakePicker;
  late FakeOcrService fakeOcr;
  late File imageFile;
  late File imageFileB;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    tempRoot = await Directory.systemTemp.createTemp('snaptext_ocr_ui_');
    fakePicker = FakeImageSelectionService();
    imageFile = File('${tempRoot.path}${Platform.pathSeparator}doc.jpg')
      ..writeAsBytesSync(List<int>.filled(64, 7));
    imageFileB = File('${tempRoot.path}${Platform.pathSeparator}doc2.jpg')
      ..writeAsBytesSync(List<int>.filled(64, 8));
    fakeOcr = FakeOcrService(
      verifyFiles: false,
      responses: {
        imageFile.path: 'Recognized Latin text',
        imageFileB.path: 'दूसरी छवि',
      },
    );
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  SelectedImage selected(File file, String id) {
    return SelectedImage(
      id: id,
      filePath: file.path,
      fileName: file.uri.pathSegments.last,
      fileSizeBytes: file.lengthSync(),
      createdAt: DateTime.utc(2026, 1, 1),
    );
  }

  Future<void> pumpFrames(
    WidgetTester tester, {
    int times = 8,
    Duration step = const Duration(milliseconds: 16),
  }) async {
    for (var i = 0; i < times; i++) {
      await tester.pump(step);
    }
  }

  Future<ProviderContainer> pumpPreview(
    WidgetTester tester, {
    required List<SelectedImage> images,
    FakeOcrService? ocr,
  }) async {
    if (ocr != null) fakeOcr = ocr;
    final view = tester.view;
    view.physicalSize = const Size(1200, 2400);
    view.devicePixelRatio = 1.0;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.preview);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...disableAdsOverrides(),
          sharedPreferencesProvider.overrideWithValue(prefs),
          imageSelectionServiceProvider.overrideWithValue(fakePicker),
          imageStorageServiceProvider.overrideWithValue(
            ImageStorageService(documentsDirectory: tempRoot),
          ),
          documentRepositoryProvider.overrideWithValue(
            FakeDocumentRepository(),
          ),
          ocrServiceProvider.overrideWithValue(fakeOcr),
          imageSelectionProvider.overrideWith(() => _SeededSelection(images)),
        ],
        child: SnapTextApp(router: router, skipLostDataRecovery: true, skipAdBootstrap: true, skipSubscriptionBootstrap: true),
      ),
    );
    await tester.pump();
    await pumpFrames(tester, times: 4);
    return ProviderScope.containerOf(
      tester.element(find.byType(ImagePreviewScreen)),
    );
  }

  Future<void> pumpEditor(
    WidgetTester tester, {
    required List<SelectedImage> images,
    required OcrSessionState ocrSeed,
  }) async {
    final view = tester.view;
    view.physicalSize = const Size(1200, 2400);
    view.devicePixelRatio = 1.0;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.editor);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...disableAdsOverrides(),
          sharedPreferencesProvider.overrideWithValue(prefs),
          imageSelectionServiceProvider.overrideWithValue(fakePicker),
          imageStorageServiceProvider.overrideWithValue(
            ImageStorageService(documentsDirectory: tempRoot),
          ),
          documentRepositoryProvider.overrideWithValue(
            FakeDocumentRepository(),
          ),
          ocrServiceProvider.overrideWithValue(fakeOcr),
          imageSelectionProvider.overrideWith(() => _SeededSelection(images)),
          ocrSessionProvider.overrideWith(() => _SeededOcrSession(ocrSeed)),
        ],
        child: SnapTextApp(router: router, skipLostDataRecovery: true, skipAdBootstrap: true, skipSubscriptionBootstrap: true),
      ),
    );
    await tester.pump();
    await pumpFrames(tester, times: 4);
  }

  testWidgets('Preview shows Extract Text and script selector', (tester) async {
    await pumpPreview(tester, images: [selected(imageFile, 'one')]);
    expect(find.byType(ImagePreviewScreen), findsOneWidget);
    expect(find.text('Extract Text'), findsOneWidget);
    expect(find.text('Auto'), findsOneWidget);
    expect(find.text('Latin'), findsWidgets);
    expect(find.text('Devanagari'), findsOneWidget);
    expect(find.text('Rotate left'), findsOneWidget);
    expect(find.text('Page 1'), findsWidgets);
  });

  testWidgets('Extract Text action runs OCR and reaches success', (
    tester,
  ) async {
    fakeOcr = FakeOcrService(
      verifyFiles: false,
      responses: {imageFile.path: 'Recognized Latin text'},
      delay: const Duration(milliseconds: 30),
    );
    final container = await pumpPreview(
      tester,
      images: [selected(imageFile, 'one')],
      ocr: fakeOcr,
    );

    final extractButton = find.widgetWithText(ElevatedButton, 'Extract Text');
    expect(extractButton, findsOneWidget);
    await tester.ensureVisible(extractButton);
    await tester.tap(extractButton);
    await tester.pump();
    expect(container.read(ocrSessionProvider).status, OcrStatus.processing);
    expect(find.textContaining('Extracting'), findsWidgets);

    await tester.pump(const Duration(milliseconds: 50));
    await pumpFrames(tester, times: 10);

    final session = container.read(ocrSessionProvider);
    expect(session.status, OcrStatus.success);
    expect(session.results.single.fullText, 'Recognized Latin text');
    expect(find.byType(EditorScreen), findsOneWidget);
  });

  testWidgets('Script selector updates session script', (tester) async {
    final container = await pumpPreview(
      tester,
      images: [selected(imageFile, 'one')],
    );
    final chip = find.widgetWithText(FilterChip, 'Devanagari');
    await tester.ensureVisible(chip);
    await tester.pump();
    await tester.tap(chip);
    await tester.pump();
    expect(container.read(ocrSessionProvider).script, OcrScript.devanagari);
  });

  testWidgets('OCR error state stays on preview with message', (tester) async {
    fakeOcr = FakeOcrService(
      verifyFiles: false,
      throwOnPath: (path, script) =>
          const OcrProcessingException('native failure'),
    );
    final container = await pumpPreview(
      tester,
      images: [selected(imageFile, 'one')],
      ocr: fakeOcr,
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Extract Text'));
    await pumpFrames(tester, times: 12);

    expect(find.byType(ImagePreviewScreen), findsOneWidget);
    expect(container.read(ocrSessionProvider).status, OcrStatus.error);
    expect(
      container.read(ocrSessionProvider).errorMessage,
      contains('Text recognition failed'),
    );
    expect(find.textContaining('Text recognition failed'), findsOneWidget);
  });

  testWidgets('Editor shows recognized text and supports clipboard copy', (
    tester,
  ) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          final args = call.arguments as Map<dynamic, dynamic>;
          copied.add(args['text'] as String);
        }
        return null;
      },
    );

    final result = OcrResult(
      id: 'r1',
      sourceImagePath: imageFile.path,
      fullText: 'Clipboard sample',
      script: OcrScript.latin,
      processedAt: DateTime.utc(2026, 1, 2, 10),
      blocks: const [],
    );

    await pumpEditor(
      tester,
      images: [selected(imageFile, 'one')],
      ocrSeed: OcrSessionState(status: OcrStatus.success, results: [result]),
    );

    expect(find.byType(EditorScreen), findsOneWidget);
    expect(find.text('Clipboard sample'), findsOneWidget);
    expect(find.textContaining('Script: Latin'), findsOneWidget);

    await tester.tap(find.text('Copy all'));
    await pumpFrames(tester, times: 5);

    expect(copied, contains('Clipboard sample'));
    expect(find.text('Copied to clipboard'), findsOneWidget);
    expect(find.textContaining('characters'), findsOneWidget);
    expect(find.textContaining('0 characters'), findsNothing);

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });

  testWidgets('Editor counter tracks visible text, clear, and typing', (
    tester,
  ) async {
    final result = OcrResult(
      id: 'r1',
      sourceImagePath: imageFile.path,
      fullText: 'One two three',
      script: OcrScript.latin,
      processedAt: DateTime.utc(2026, 1, 2, 10),
      blocks: const [],
    );

    await pumpEditor(
      tester,
      images: [selected(imageFile, 'one')],
      ocrSeed: OcrSessionState(status: OcrStatus.success, results: [result]),
    );

    expect(find.textContaining('characters'), findsOneWidget);
    expect(find.textContaining('0 characters · 0 words'), findsNothing);
    expect(find.text('One two three'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await pumpFrames(tester, times: 4);
    expect(find.textContaining('0 characters · 0 words'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'नमस्ते world');
    await pumpFrames(tester, times: 4);
    expect(find.textContaining('0 characters · 0 words'), findsNothing);
    expect(find.textContaining('characters'), findsOneWidget);
  });

  testWidgets('Editor switches multiple image results', (tester) async {
    final results = [
      OcrResult(
        id: 'r1',
        sourceImagePath: imageFile.path,
        fullText: 'First image text',
        script: OcrScript.latin,
        processedAt: DateTime.utc(2026, 1, 2, 10),
        blocks: const [],
      ),
      OcrResult(
        id: 'r2',
        sourceImagePath: imageFileB.path,
        fullText: 'Second image text',
        script: OcrScript.latin,
        processedAt: DateTime.utc(2026, 1, 2, 11),
        blocks: const [],
      ),
    ];

    await pumpEditor(
      tester,
      images: [selected(imageFile, 'one'), selected(imageFileB, 'two')],
      ocrSeed: OcrSessionState(
        status: OcrStatus.success,
        results: results,
        viewAggregated: true,
      ),
    );

    expect(find.text('All text'), findsOneWidget);
    await tester.tap(find.text('Per image'));
    await pumpFrames(tester, times: 4);

    await tester.tap(find.bySemanticsLabel('OCR result 2'));
    await pumpFrames(tester, times: 4);
    expect(find.text('Second image text'), findsOneWidget);
  });

  testWidgets('Editor empty / noTextFound state', (tester) async {
    final result = OcrResult(
      id: 'empty',
      sourceImagePath: imageFile.path,
      fullText: '',
      script: OcrScript.latin,
      processedAt: DateTime.utc(2026, 1, 2, 10),
      blocks: const [],
    );

    await pumpEditor(
      tester,
      images: [selected(imageFile, 'one')],
      ocrSeed: OcrSessionState(
        status: OcrStatus.noTextFound,
        results: [result],
        errorMessage: 'No text was found in the selected image(s).',
      ),
    );

    expect(find.byType(EditorScreen), findsOneWidget);
    expect(find.textContaining('No text was found'), findsOneWidget);
  });
}

class _SeededSelection extends ImageSelectionController {
  _SeededSelection(this.seed);
  final List<SelectedImage> seed;

  @override
  ImageSelectionState build() {
    return ImageSelectionState(
      status: seed.isEmpty
          ? ImageSelectionStatus.idle
          : ImageSelectionStatus.selected,
      images: seed,
      activeImageId: seed.isEmpty ? null : seed.first.id,
    );
  }
}

class _SeededOcrSession extends OcrSessionController {
  _SeededOcrSession(this.seed);
  final OcrSessionState seed;

  @override
  OcrSessionState build() => seed;
}

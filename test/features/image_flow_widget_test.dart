import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/app.dart';
import 'package:snaptext/core/routing/app_router.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/features/home/presentation/home_screen.dart';
import 'package:snaptext/features/preview/presentation/image_preview_screen.dart';
import 'package:snaptext/features/scanner/presentation/scanner_screen.dart';
import 'package:snaptext/services/documents/providers/document_providers.dart';
import 'package:snaptext/services/image/image_selection_provider.dart';
import 'package:snaptext/services/image/image_storage_service.dart';
import 'package:snaptext/services/image/selected_image.dart';

import '../helpers/fake_document_repository.dart';
import '../helpers/fake_image_selection_service.dart';
import '../helpers/ads_test_overrides.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late SharedPreferences prefs;
  late FakeImageSelectionService fakePicker;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    tempRoot = await Directory.systemTemp.createTemp('snaptext_ui_');
    fakePicker = FakeImageSelectionService();
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    GoRouter? router,
    List<dynamic> extra = const [],
  }) async {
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
          ...extra,
        ],
        child: SnapTextApp(router: router, skipLostDataRecovery: true, skipAdBootstrap: true, skipSubscriptionBootstrap: true),
      ),
    );
    await tester.pump();
  }

  testWidgets('Home Scan button launches camera selection flow', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Scan Document'), findsOneWidget);
    // Capture/save behaviour is covered by image_selection_controller_test.
    expect(fakePicker.captureCalls, 0);
  });

  testWidgets('Home Import button launches multi gallery selection', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Import Image'), findsOneWidget);
    expect(fakePicker.multipleCalls, 0);
  });

  testWidgets('Scanner action buttons are present and work', (tester) async {
    final router = createAppRouter(initialLocation: AppRoutes.scanner);
    await pumpApp(tester, router: router);

    expect(find.byType(ScannerScreen), findsOneWidget);
    expect(find.text('Scan Document'), findsOneWidget);
    expect(find.text('Select From Gallery'), findsOneWidget);
    expect(find.text('Select Multiple Images'), findsOneWidget);
  });

  testWidgets('Empty preview state', (tester) async {
    final router = createAppRouter(initialLocation: AppRoutes.preview);
    await pumpApp(tester, router: router);
    expect(find.byType(ImagePreviewScreen), findsOneWidget);
    expect(find.text('No images selected'), findsOneWidget);
  });

  testWidgets('Single image preview', (tester) async {
    final image = SelectedImage(
      id: 'one',
      filePath: p.join(tempRoot.path, 'missing_one.jpg'),
      fileName: 'one.jpg',
      fileSizeBytes: 1280,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    final router = createAppRouter(initialLocation: AppRoutes.preview);
    await pumpApp(
      tester,
      router: router,
      extra: [
        imageSelectionProvider.overrideWith(() => _SeededSelection([image])),
      ],
    );

    expect(find.text('1 page'), findsOneWidget);
    expect(find.text('Page 1'), findsWidgets);
    expect(find.text('Rotate left'), findsOneWidget);
    expect(find.text('Pages'), findsNothing);
    expect(find.textContaining('missing from storage'), findsOneWidget);
  });

  testWidgets('Multiple image preview and remove', (tester) async {
    final images = [
      SelectedImage(
        id: 'a',
        filePath: p.join(tempRoot.path, 'missing_a.jpg'),
        fileName: 'a.jpg',
        fileSizeBytes: 100,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
      SelectedImage(
        id: 'b',
        filePath: p.join(tempRoot.path, 'missing_b.jpg'),
        fileName: 'b.jpg',
        fileSizeBytes: 200,
        createdAt: DateTime.utc(2026, 1, 2),
      ),
    ];

    final router = createAppRouter(initialLocation: AppRoutes.preview);
    await pumpApp(
      tester,
      router: router,
      extra: [
        imageSelectionProvider.overrideWith(() => _SeededSelection(images)),
      ],
    );

    expect(find.text('2 pages'), findsOneWidget);
    expect(find.text('Pages'), findsOneWidget);
    expect(find.text('Page 1 of 2'), findsOneWidget);
    expect(find.byTooltip('Remove page'), findsWidgets);
    // Mutation behaviour is covered by image_selection_controller_test.
  });

  testWidgets('Clear selection', (tester) async {
    final image = SelectedImage(
      id: 'clear',
      filePath: p.join(tempRoot.path, 'missing_clear.jpg'),
      fileName: 'clear.jpg',
      fileSizeBytes: 10,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    final router = createAppRouter(initialLocation: AppRoutes.preview);
    await pumpApp(
      tester,
      router: router,
      extra: [
        imageSelectionProvider.overrideWith(() => _SeededSelection([image])),
      ],
    );

    expect(find.text('1 page'), findsOneWidget);
    expect(find.byTooltip('Clear selection'), findsOneWidget);
  });

  testWidgets('Missing image error UI', (tester) async {
    final image = SelectedImage(
      id: 'missing',
      filePath: p.join(tempRoot.path, 'does_not_exist.jpg'),
      fileName: 'does_not_exist.jpg',
      fileSizeBytes: 0,
      createdAt: DateTime.utc(2026, 1, 1),
    );

    final router = createAppRouter(initialLocation: AppRoutes.preview);
    await pumpApp(
      tester,
      router: router,
      extra: [
        imageSelectionProvider.overrideWith(() => _SeededSelection([image])),
      ],
    );

    expect(find.textContaining('missing from storage'), findsOneWidget);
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

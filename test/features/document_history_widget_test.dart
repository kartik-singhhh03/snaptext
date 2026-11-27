import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/app.dart';
import 'package:snaptext/core/routing/app_router.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/features/editor/presentation/editor_screen.dart';
import 'package:snaptext/features/history/presentation/history_screen.dart';
import 'package:snaptext/services/documents/providers/document_providers.dart';
import 'package:snaptext/services/documents/repositories/document_repository.dart';
import 'package:snaptext/services/image/image_selection_provider.dart';
import 'package:snaptext/services/image/image_storage_service.dart';

import '../helpers/fake_document_repository.dart';
import '../helpers/fake_image_selection_service.dart';
import '../helpers/ads_test_overrides.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late SharedPreferences prefs;
  late FakeDocumentRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    tempRoot = await Directory.systemTemp.createTemp('snaptext_hist_ui_');
    repo = FakeDocumentRepository();
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<void> pumpHistory(WidgetTester tester) async {
    final view = tester.view;
    view.physicalSize = const Size(1200, 2000);
    view.devicePixelRatio = 1;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.history);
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
          documentRepositoryProvider.overrideWithValue(repo),
        ],
        child: SnapTextApp(router: router, skipLostDataRecovery: true, skipAdBootstrap: true, skipSubscriptionBootstrap: true),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('History empty state', (tester) async {
    await pumpHistory(tester);
    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(find.text('No history yet'), findsOneWidget);
  });

  testWidgets('History lists, searches, and opens document', (tester) async {
    await repo.createDocument(
      title: 'History Doc',
      editedText: 'Searchable content here',
      script: 'latin',
      pages: [
        DocumentPageDraft(
          pageIndex: 0,
          sourceImagePath: null,
          recognizedText: 'OCR page',
          script: 'latin',
          processedAt: DateTime.now(),
        ),
      ],
    );

    await pumpHistory(tester);
    expect(find.text('History Doc'), findsOneWidget);
    expect(find.textContaining('Searchable content'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Searchable');
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('History Doc'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'zzz-none');
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('No matches'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('History Doc'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byType(EditorScreen), findsOneWidget);
  });
}

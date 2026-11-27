import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/app.dart';
import 'package:snaptext/core/constants/app_constants.dart';
import 'package:snaptext/core/routing/app_router.dart';
import 'package:snaptext/core/theme/app_colors.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/features/home/presentation/home_screen.dart';
import 'package:snaptext/services/documents/providers/document_providers.dart';
import 'package:snaptext/services/image/image_selection_provider.dart';
import 'package:snaptext/services/image/image_storage_service.dart';

import '../helpers/fake_document_repository.dart';
import '../helpers/fake_image_selection_service.dart';
import '../helpers/ads_test_overrides.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempRoot = await Directory.systemTemp.createTemp('snaptext_phase5c_');
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    FakeDocumentRepository? documents,
    ThemeMode? themeMode,
    Size size = const Size(1080, 2400),
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (themeMode != null) {
      await prefs.setString(
        AppConstants.themePreferenceKey,
        switch (themeMode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        },
      );
    }
    final view = tester.view;
    view.physicalSize = size;
    view.devicePixelRatio = 1;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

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
            documents ?? FakeDocumentRepository(),
          ),
        ],
        child: SnapTextApp(
          router: createAppRouter(),
          skipLostDataRecovery: true, skipAdBootstrap: true, skipSubscriptionBootstrap: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Home layout shows brand, scan, import, recent', (tester) async {
    await pumpApp(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.bySemanticsLabel(AppConstants.appName), findsWidgets);
    expect(find.text('Scan Document'), findsOneWidget);
    expect(find.text('Import Image'), findsOneWidget);
    expect(find.text('Recent documents'), findsOneWidget);
    expect(find.text('No scans yet'), findsOneWidget);
  });

  testWidgets('Bottom navigation reaches History and Settings', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('No history yet'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Recognition'), findsOneWidget);
    expect(find.text('Storage and privacy'), findsOneWidget);
  });

  testWidgets('Light theme uses paper background token', (tester) async {
    await pumpApp(tester, themeMode: ThemeMode.light);
    final ctx = tester.element(find.byType(HomeScreen));
    expect(Theme.of(ctx).scaffoldBackgroundColor, AppColors.lightBackground);
  });

  testWidgets('Dark theme uses studio dark background', (tester) async {
    await pumpApp(tester, themeMode: ThemeMode.dark);
    final ctx = tester.element(find.byType(HomeScreen));
    expect(Theme.of(ctx).scaffoldBackgroundColor, AppColors.darkBackground);
  });

  testWidgets('Fresh install defaults to light theme', (tester) async {
    await pumpApp(tester);
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);
  });

  testWidgets('Scanner actions remain available', (tester) async {
    final prefs = await SharedPreferences.getInstance();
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
        ],
        child: SnapTextApp(
          router: createAppRouter(initialLocation: AppRoutes.scanner),
          skipLostDataRecovery: true, skipAdBootstrap: true, skipSubscriptionBootstrap: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Scan Document'), findsOneWidget);
    expect(find.text('System Camera'), findsOneWidget);
    expect(find.text('Select From Gallery'), findsOneWidget);
    expect(find.text('Select Multiple Images'), findsOneWidget);
  });

  testWidgets('Narrow phone layout keeps scan action', (tester) async {
    await pumpApp(tester, size: const Size(360, 800));
    expect(find.text('Scan Document'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/app.dart';
import 'package:snaptext/core/constants/app_constants.dart';
import 'package:snaptext/core/routing/app_router.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/services/documents/providers/document_providers.dart';
import 'package:snaptext/services/image/image_selection_provider.dart';
import 'package:snaptext/services/image/image_storage_service.dart';

import 'helpers/fake_document_repository.dart';
import 'helpers/fake_image_selection_service.dart';
import 'helpers/ads_test_overrides.dart';

Future<SharedPreferences> _mockPrefs({
  Map<String, Object> values = const {},
}) async {
  SharedPreferences.setMockInitialValues(Map<String, Object>.from(values));
  return SharedPreferences.getInstance();
}

Widget _wrapApp({
  required SharedPreferences prefs,
  GoRouter? router,
  Directory? storageDir,
  FakeDocumentRepository? documents,
}) {
  final fakePicker = FakeImageSelectionService();
  final docs = documents ?? FakeDocumentRepository();
  return ProviderScope(
    overrides: [
      ...disableAdsOverrides(),
      sharedPreferencesProvider.overrideWithValue(prefs),
      imageSelectionServiceProvider.overrideWithValue(fakePicker),
      documentRepositoryProvider.overrideWithValue(docs),
      if (storageDir != null)
        imageStorageServiceProvider.overrideWithValue(
          ImageStorageService(documentsDirectory: storageDir),
        ),
    ],
    child: SnapTextApp(
      router: router,
      skipLostDataRecovery: true,
      skipAdBootstrap: true, skipSubscriptionBootstrap: true,
    ),
  );
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings').first);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempRoot;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('snaptext_phase1_');
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  testWidgets('1. Application launches', (tester) async {
    final prefs = await _mockPrefs();
    await tester.pumpWidget(_wrapApp(prefs: prefs, storageDir: tempRoot));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel(AppConstants.appName), findsWidgets);
  });

  testWidgets('2. Home screen renders', (tester) async {
    final prefs = await _mockPrefs();
    await tester.pumpWidget(_wrapApp(prefs: prefs, storageDir: tempRoot));
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.greeting), findsOneWidget);
    expect(find.text('Scan Document'), findsOneWidget);
    expect(find.text('Import Image'), findsOneWidget);
    expect(
      find.text('Saved documents from Scan or Import appear here.'),
      findsOneWidget,
    );
    expect(find.text('SnapText Pro'), findsOneWidget);
  });

  testWidgets('3. Scanner route opens', (tester) async {
    final prefs = await _mockPrefs();
    final router = createAppRouter(initialLocation: AppRoutes.scanner);
    await tester.pumpWidget(
      _wrapApp(prefs: prefs, router: router, storageDir: tempRoot),
    );
    await tester.pumpAndSettle();

    expect(find.text('Capture or import'), findsOneWidget);
    expect(find.text('Scan Document'), findsOneWidget);
    expect(find.text('System Camera'), findsOneWidget);
    expect(find.text('Select From Gallery'), findsOneWidget);
    expect(find.text('Select Multiple Images'), findsOneWidget);
  });

  testWidgets('4. History route opens', (tester) async {
    final prefs = await _mockPrefs();
    await tester.pumpWidget(_wrapApp(prefs: prefs, storageDir: tempRoot));
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('No history yet'), findsOneWidget);
    expect(find.text('Search title or content'), findsOneWidget);
  });

  testWidgets('5. Settings route opens', (tester) async {
    final prefs = await _mockPrefs();
    await tester.pumpWidget(_wrapApp(prefs: prefs, storageDir: tempRoot));
    await tester.pumpAndSettle();

    await _openSettings(tester);

    expect(find.text('Appearance'), findsOneWidget);
    expect(
      find.widgetWithText(RadioListTile<ThemeMode>, 'Light'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(RadioListTile<ThemeMode>, 'Dark'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Version ${AppConstants.version}'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Version ${AppConstants.version}'), findsOneWidget);
  });

  testWidgets('6. Premium route opens', (tester) async {
    final prefs = await _mockPrefs();
    final router = createAppRouter(initialLocation: AppRoutes.premium);
    await tester.pumpWidget(
      _wrapApp(prefs: prefs, router: router, storageDir: tempRoot),
    );
    await tester.pumpAndSettle();

    expect(find.text('SnapText Pro'), findsWidgets);
    expect(find.text('Restore purchases'), findsOneWidget);
    expect(find.text('Manage subscription'), findsOneWidget);
  });

  testWidgets('7. Theme preference can be changed', (tester) async {
    final prefs = await _mockPrefs();
    await tester.pumpWidget(_wrapApp(prefs: prefs, storageDir: tempRoot));
    await tester.pumpAndSettle();

    await _openSettings(tester);

    await tester.tap(find.widgetWithText(RadioListTile<ThemeMode>, 'Dark'));
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
  });

  testWidgets('8. Theme preference persists', (tester) async {
    final prefs = await _mockPrefs();
    final container = ProviderContainer(
      overrides: [
        ...disableAdsOverrides(),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(themeControllerProvider.notifier)
        .setThemeMode(ThemeMode.light);
    expect(prefs.getString(AppConstants.themePreferenceKey), 'light');

    final relaunch = ProviderContainer(
      overrides: [
        ...disableAdsOverrides(),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    addTearDown(relaunch.dispose);

    expect(relaunch.read(themeControllerProvider), ThemeMode.light);
  });
}

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/app.dart';
import 'package:snaptext/core/routing/app_router.dart';
import 'package:snaptext/core/theme/app_colors.dart';
import 'package:snaptext/core/theme/app_typography.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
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
    tempRoot = await Directory.systemTemp.createTemp('snaptext_phase5e_');
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    final view = tester.view;
    view.physicalSize = const Size(1080, 2400);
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
            FakeDocumentRepository(),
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

  test('editorial tokens match Phase 5E palette', () {
    expect(AppColors.lightBackground, const Color(0xFFF7F6F2));
    expect(AppColors.textPrimaryLight, const Color(0xFF17171B));
    expect(AppColors.accent, const Color(0xFF315FA8));
    expect(AppColors.coral, const Color(0xFFE98273));
    expect(AppColors.lavender, const Color(0xFFB7A8D9));
    expect(AppColors.darkBackground, const Color(0xFF111922));
    expect(AppColors.darkSurface, const Color(0xFF1B2734));
    expect(AppTypography.fontFamily, 'Manrope');
    expect(AppTypography.editorialFamily, 'InstrumentSerif');
  });

  testWidgets('home shows editorial accent and no duplicate empty Scan CTA',
      (tester) async {
    await pumpApp(tester);

    expect(find.textContaining('ready to edit'), findsOneWidget);
    expect(find.text('Scan Document'), findsOneWidget);
    expect(find.text('No scans yet'), findsOneWidget);
    expect(find.text('Scan a document'), findsNothing);
  });

  testWidgets('settings helper copy is fully present', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Auto uses mixed Latin and Devanagari'),
      findsOneWidget,
    );
    expect(
      find.textContaining('The interface stays in English for now'),
      findsOneWidget,
    );
    expect(find.textContaining('UI stays Engl'), findsNothing);
  });
}

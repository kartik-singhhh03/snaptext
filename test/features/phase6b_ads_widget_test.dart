import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/app.dart';
import 'package:snaptext/core/constants/app_constants.dart';
import 'package:snaptext/core/routing/app_router.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/features/home/presentation/home_screen.dart';
import 'package:snaptext/services/ads/ad_initialization_service.dart';
import 'package:snaptext/services/ads/ad_providers.dart';
import 'package:snaptext/services/ads/widgets/home_native_ad_widget.dart';
import 'package:snaptext/services/documents/providers/document_providers.dart';
import 'package:snaptext/services/image/image_selection_provider.dart';
import 'package:snaptext/services/image/image_storage_service.dart';

import 'package:snaptext/services/subscription/fake_subscription_service.dart';
import 'package:snaptext/services/subscription/subscription_models.dart';
import 'package:snaptext/services/subscription/subscription_providers.dart';

import '../helpers/fake_document_repository.dart';
import '../helpers/fake_image_selection_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempRoot = await Directory.systemTemp.createTemp('snaptext_phase6b_');
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<void> pumpAt(
    WidgetTester tester, {
    required String location,
    List<Override> extra = const [],
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.themePreferenceKey, themeMode.name);
    final view = tester.view;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 1;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          subscriptionServiceProvider.overrideWithValue(
            FakeSubscriptionService(
              initialStatus: ProEntitlementStatus.inactive,
            ),
          ),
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
          ...extra,
        ],
        child: SnapTextApp(
          router: createAppRouter(initialLocation: location),
          skipLostDataRecovery: true,
          skipAdBootstrap: true, skipSubscriptionBootstrap: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Home includes native ad placement widget after recent docs',
      (tester) async {
    await pumpAt(
      tester,
      location: AppRoutes.home,
      extra: [
        homeAdPlacementEnabledProvider.overrideWith((ref) => true),
        adBootstrapProvider.overrideWith(
          (ref) async => const AdBootstrapState(
            adsEnabled: true,
            canRequestAds: false,
            mobileAdsInitialized: false,
            reason: 'gated in test',
          ),
        ),
      ],
    );

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(HomeNativeAdWidget), findsOneWidget);
    // Consent gated → no Sponsored chrome / blank placeholder.
    expect(find.text('Sponsored'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Scanner has no native ad widget', (tester) async {
    await pumpAt(
      tester,
      location: AppRoutes.scanner,
      extra: [
        homeAdPlacementEnabledProvider.overrideWith((ref) => true),
      ],
    );
    expect(find.byType(HomeNativeAdWidget), findsNothing);
  });

  testWidgets('Settings privacy options hidden when not required',
      (tester) async {
    await pumpAt(
      tester,
      location: AppRoutes.settings,
      extra: [
        privacyOptionsRequiredProvider.overrideWith((ref) async => false),
      ],
    );
    expect(find.text('Advertising privacy options'), findsNothing);
    expect(find.text('Privacy summary'), findsOneWidget);
  });

  testWidgets('Settings privacy options visible when UMP requires it',
      (tester) async {
    await pumpAt(
      tester,
      location: AppRoutes.settings,
      extra: [
        privacyOptionsRequiredProvider.overrideWith((ref) async => true),
      ],
    );
    expect(find.text('Advertising privacy options'), findsOneWidget);
  });

  testWidgets('Home ad placement survives light and dark themes',
      (tester) async {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await pumpAt(
        tester,
        location: AppRoutes.home,
        themeMode: mode,
        extra: [
          homeAdPlacementEnabledProvider.overrideWith((ref) => true),
          adBootstrapProvider.overrideWith(
            (ref) async => const AdBootstrapState(
              adsEnabled: true,
              canRequestAds: false,
              mobileAdsInitialized: false,
            ),
          ),
        ],
      );
      expect(find.byType(HomeNativeAdWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Pro entitlement hook hides home ad placement', (tester) async {
    await pumpAt(
      tester,
      location: AppRoutes.home,
      extra: [
        proEntitlementProvider.overrideWith((ref) => true),
      ],
    );
    // Provider defaults would enable placement in debug; Pro forces off.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    expect(container.read(homeAdPlacementEnabledProvider), isFalse);
  });
}

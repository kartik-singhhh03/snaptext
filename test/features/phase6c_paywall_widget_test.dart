import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaptext/app.dart';
import 'package:snaptext/core/routing/app_router.dart';
import 'package:snaptext/core/utils/theme_controller.dart';
import 'package:snaptext/services/documents/providers/document_providers.dart';
import 'package:snaptext/services/image/image_selection_provider.dart';
import 'package:snaptext/services/image/image_storage_service.dart';
import 'package:snaptext/services/subscription/fake_subscription_service.dart';
import 'package:snaptext/services/subscription/subscription_models.dart';
import 'package:snaptext/services/subscription/subscription_providers.dart';

import '../helpers/ads_test_overrides.dart';
import '../helpers/fake_document_repository.dart';
import '../helpers/fake_image_selection_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempRoot;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempRoot = await Directory.systemTemp.createTemp('snaptext_phase6c_');
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<void> pumpPaywall(
    WidgetTester tester, {
    required FakeSubscriptionService fake,
    List<Override> extra = const [],
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final view = tester.view;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 1;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...disableAdsOverrides(subscription: fake),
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
          // Ensure offerings FutureProvider sees the fake immediately.
          subscriptionOfferingProvider.overrideWith(
            (ref) async => fake.offering,
          ),
          ...extra,
        ],
        child: SnapTextApp(
          router: createAppRouter(initialLocation: AppRoutes.premium),
          skipLostDataRecovery: true,
          skipAdBootstrap: true,
          skipSubscriptionBootstrap: true,
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets('paywall shows store price strings for monthly and annual',
      (tester) async {
    final fake = FakeSubscriptionService(
      initialStatus: ProEntitlementStatus.inactive,
      offering: sampleOffering(
        monthlyPrice: '₹99.00',
        annualPrice: '₹699.00',
      ),
    );
    await pumpPaywall(tester, fake: fake);

    expect(find.textContaining('focused SnapText'), findsOneWidget);
    expect(find.textContaining('₹99.00'), findsWidgets);
    expect(find.textContaining('₹699.00'), findsWidgets);
    expect(find.text('Subscribe · ₹699.00'), findsOneWidget);
    expect(find.textContaining('Save about'), findsOneWidget);
    expect(find.text('Restore purchases'), findsOneWidget);
    expect(find.text('Manage subscription'), findsOneWidget);
  });

  testWidgets('paywall close action returns without purchase', (tester) async {
    final fake = FakeSubscriptionService(
      initialStatus: ProEntitlementStatus.inactive,
      offering: sampleOffering(),
    );
    await pumpPaywall(tester, fake: fake);
    await tester.tap(find.byTooltip('Close').first);
    await tester.pumpAndSettle();
    expect(fake.purchaseCalls, 0);
  });

  testWidgets('unavailable products hide subscribe CTA', (tester) async {
    final fake = FakeSubscriptionService(
      initialStatus: ProEntitlementStatus.notConfigured,
      offering: null,
    );
    await pumpPaywall(tester, fake: fake);
    expect(find.textContaining('Subscribe ·'), findsNothing);
    expect(find.textContaining('not configured'), findsOneWidget);
  });

  testWidgets('purchase cancellation does not show failure snackbar',
      (tester) async {
    final fake = FakeSubscriptionService(
      initialStatus: ProEntitlementStatus.inactive,
      offering: sampleOffering(),
      purchaseResult: PurchaseOutcome.cancelled,
    );
    await pumpPaywall(tester, fake: fake);
    await tester.tap(find.textContaining('Subscribe ·'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not complete'), findsNothing);
    expect(fake.isProActive, isFalse);
  });

  testWidgets('successful purchase activates Pro messaging', (tester) async {
    final fake = FakeSubscriptionService(
      initialStatus: ProEntitlementStatus.inactive,
      offering: sampleOffering(),
      purchaseResult: PurchaseOutcome.success(proActive: true),
    );
    await pumpPaywall(tester, fake: fake);
    await tester.tap(find.textContaining('Subscribe ·'));
    await tester.pumpAndSettle();
    expect(fake.isProActive, isTrue);
  });

  testWidgets('active Pro shows manage state', (tester) async {
    final fake = FakeSubscriptionService(
      initialStatus: ProEntitlementStatus.active,
      offering: sampleOffering(),
    );
    await pumpPaywall(tester, fake: fake);
    expect(find.text('SnapText Pro is active'), findsOneWidget);
    expect(find.text('Manage subscription'), findsWidgets);
  });
}

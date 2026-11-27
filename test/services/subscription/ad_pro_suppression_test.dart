import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/ads/ad_providers.dart';
import 'package:snaptext/services/subscription/fake_subscription_service.dart';
import 'package:snaptext/services/subscription/subscription_models.dart';
import 'package:snaptext/services/subscription/subscription_providers.dart';

void main() {
  test('Pro active suppresses home ad placement', () {
    final container = ProviderContainer(
      overrides: [
        subscriptionServiceProvider.overrideWithValue(
          FakeSubscriptionService(initialStatus: ProEntitlementStatus.active),
        ),
      ],
    );
    addTearDown(container.dispose);
    // Kick controller build.
    container.read(subscriptionControllerProvider);
    expect(container.read(proEntitlementProvider), isTrue);
    expect(container.read(homeAdPlacementEnabledProvider), isFalse);
  });

  test('loading entitlement withholds ads', () {
    final container = ProviderContainer(
      overrides: [
        subscriptionServiceProvider.overrideWithValue(
          FakeSubscriptionService(
            initialStatus: ProEntitlementStatus.loading,
            initializeDelay: const Duration(days: 1),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(subscriptionControllerProvider);
    expect(container.read(homeAdPlacementEnabledProvider), isFalse);
  });

  test('unknown entitlement withholds ads', () {
    final container = ProviderContainer(
      overrides: [
        subscriptionServiceProvider.overrideWithValue(
          FakeSubscriptionService(initialStatus: ProEntitlementStatus.unknown),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(subscriptionControllerProvider);
    expect(container.read(homeAdPlacementEnabledProvider), isFalse);
  });

  test('inactive free user may show ads when AdConfig allows', () {
    final container = ProviderContainer(
      overrides: [
        subscriptionServiceProvider.overrideWithValue(
          FakeSubscriptionService(initialStatus: ProEntitlementStatus.inactive),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(subscriptionControllerProvider);
    // Debug AdConfig.adsEnabled is true → placement can enable.
    expect(container.read(homeAdPlacementEnabledProvider), isTrue);
  });

  test('upgrade disposes native ad service inventory', () async {
    final fake = FakeSubscriptionService(
      initialStatus: ProEntitlementStatus.inactive,
      purchaseResult: PurchaseOutcome.success(proActive: true),
      offering: sampleOffering(),
    );
    final container = ProviderContainer(
      overrides: [
        subscriptionServiceProvider.overrideWithValue(fake),
      ],
    );
    addTearDown(container.dispose);

    final native = container.read(nativeAdServiceProvider);
    expect(native.hasLoadedAd, isFalse);

    await container
        .read(subscriptionControllerProvider.notifier)
        .purchase(fake.offering!.annual!);
    expect(container.read(isProActiveProvider), isTrue);
    expect(container.read(homeAdPlacementEnabledProvider), isFalse);
  });
}

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:snaptext/services/ads/ad_initialization_service.dart';
import 'package:snaptext/services/ads/ad_providers.dart';
import 'package:snaptext/services/subscription/fake_subscription_service.dart';
import 'package:snaptext/services/subscription/subscription_models.dart';
import 'package:snaptext/services/subscription/subscription_providers.dart';
import 'package:snaptext/services/subscription/subscription_service.dart';

/// Keeps widget tests offline and free of Mobile Ads / UMP / store plugins.
List<Override> disableAdsOverrides({
  SubscriptionService? subscription,
}) {
  return [
    subscriptionServiceProvider.overrideWithValue(
      subscription ??
          FakeSubscriptionService(
            initialStatus: ProEntitlementStatus.inactive,
          ),
    ),
    homeAdPlacementEnabledProvider.overrideWith((ref) => false),
    adBootstrapProvider.overrideWith(
      (ref) async => const AdBootstrapState(
        adsEnabled: false,
        canRequestAds: false,
        mobileAdsInitialized: false,
        reason: 'disabled in tests',
      ),
    ),
    privacyOptionsRequiredProvider.overrideWith((ref) async => false),
  ];
}

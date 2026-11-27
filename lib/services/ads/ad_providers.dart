import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../subscription/subscription_models.dart';
import '../subscription/subscription_providers.dart';
import '../subscription/subscription_service.dart';
import 'ad_config.dart';
import 'ad_consent_service.dart';
import 'ad_initialization_service.dart';
import 'native_ad_service.dart';

/// Confirmed Pro from RevenueCat entitlement — single source for premium gates.
final proEntitlementProvider = Provider<bool>((ref) {
  return ref.watch(isProActiveProvider);
});

/// Whether ads may be requested for this user (entitlement-aware).
///
/// Conservative: withhold ads while entitlement is loading or unknown so Pro
/// users never see a brief ad flash before CustomerInfo resolves.
final homeAdPlacementEnabledProvider = Provider<bool>((ref) {
  if (!AdConfig.adsEnabled) return false;
  if (ref.watch(proEntitlementProvider)) return false;
  final status = ref.watch(subscriptionControllerProvider);
  switch (status) {
    case ProEntitlementStatus.active:
    case ProEntitlementStatus.loading:
    case ProEntitlementStatus.unknown:
      return false;
    case ProEntitlementStatus.inactive:
    case ProEntitlementStatus.notConfigured:
      return true;
  }
});

final adConsentServiceProvider = Provider<AdConsentService>((ref) {
  return AdConsentService();
});

final adInitializationServiceProvider =
    Provider<AdInitializationService>((ref) {
  return AdInitializationService(
    consentService: ref.watch(adConsentServiceProvider),
  );
});

final nativeAdServiceProvider = Provider<NativeAdService>((ref) {
  final service = NativeAdService();
  ref.onDispose(service.dispose);
  return service;
});

/// Bootstrap after subscription entitlement is sufficiently known.
final adBootstrapProvider = FutureProvider<AdBootstrapState>((ref) async {
  final SubscriptionService sub = ref.read(subscriptionServiceProvider);
  await sub.initialize();

  // Re-read after init; also react when controller updates.
  final status = ref.watch(subscriptionControllerProvider);

  if (status == ProEntitlementStatus.loading) {
    // Wait briefly for initialize to publish a non-loading status.
    try {
      await sub.statusChanges
          .firstWhere((s) => s != ProEntitlementStatus.loading)
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      /* timeout or closed — fall through */
    }
  }

  final resolved = sub.status;
  if (resolved == ProEntitlementStatus.active) {
    return const AdBootstrapState(
      adsEnabled: false,
      canRequestAds: false,
      mobileAdsInitialized: false,
      reason: 'SnapText Pro active — advertisements suppressed',
    );
  }

  if (resolved == ProEntitlementStatus.loading ||
      resolved == ProEntitlementStatus.unknown) {
    return const AdBootstrapState(
      adsEnabled: false,
      canRequestAds: false,
      mobileAdsInitialized: false,
      reason: 'Entitlement unresolved — advertisements withheld',
    );
  }

  if (!AdConfig.adsEnabled) {
    return const AdBootstrapState(
      adsEnabled: false,
      canRequestAds: false,
      mobileAdsInitialized: false,
      reason: 'Ads disabled — missing production AdMob IDs or config',
    );
  }

  final init = ref.watch(adInitializationServiceProvider);
  return init.bootstrap();
});

final privacyOptionsRequiredProvider = FutureProvider<bool>((ref) async {
  final bootstrap = await ref.watch(adBootstrapProvider.future);
  if (!bootstrap.adsEnabled) return false;
  if (ref.watch(proEntitlementProvider)) return false;
  return ref.read(adConsentServiceProvider).isPrivacyOptionsRequired;
});

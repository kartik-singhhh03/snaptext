import 'package:flutter/foundation.dart';

/// RevenueCat / Play product constants and public SDK key wiring.
///
/// Public Android SDK keys are client-distributable. Supply via:
/// `--dart-define=REVENUECAT_ANDROID_API_KEY=goog_...`
///
/// Never put RevenueCat secret API keys or Play service-account JSON in the app.
abstract final class SubscriptionConfig {
  /// Google Play subscription product ID.
  static const String playSubscriptionId = 'snaptext_pro';

  /// Google Play base plan IDs.
  static const String monthlyBasePlanId = 'monthly';
  static const String annualBasePlanId = 'annual';

  /// RevenueCat products for new Play base plans use `subscriptionId:basePlanId`.
  static const String monthlyStoreProductId =
      '$playSubscriptionId:$monthlyBasePlanId';
  static const String annualStoreProductId =
      '$playSubscriptionId:$annualBasePlanId';

  /// Shared entitlement identifier in RevenueCat.
  static const String proEntitlementId = 'pro';

  /// Current offering identifier in RevenueCat.
  static const String defaultOfferingId = 'default';

  /// RevenueCat package identifiers on the default offering.
  static const String monthlyPackageId = r'$rc_monthly';
  static const String annualPackageId = r'$rc_annual';

  static const String _androidApiKey =
      String.fromEnvironment('REVENUECAT_ANDROID_API_KEY');

  /// Public Android SDK API key (empty when not configured).
  static String get androidPublicSdkKey => _androidApiKey.trim();

  static bool get hasAndroidPublicSdkKey => androidPublicSdkKey.isNotEmpty;

  /// Whether subscription purchases may be attempted on this build.
  static bool get purchasesConfigured {
    if (defaultTargetPlatform != TargetPlatform.android) {
      // Phase 6C targets Google Play Billing on Android.
      return false;
    }
    return hasAndroidPublicSdkKey;
  }

  /// Developer reference prices (docs / Play Console only — never show in UI).
  /// International: USD 1.99 / month, USD 14.99 / year.
  /// India override: INR 99 / month, INR 699 / year.
  /// See docs/INTERNATIONAL_PRICING_MATRIX.md.
}

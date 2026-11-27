import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'ad_consent_service.dart';

/// Non-blocking ads bootstrap: consent → Mobile Ads init when allowed.
class AdInitializationService {
  AdInitializationService({
    AdConsentService? consentService,
    Future<InitializationStatus> Function()? initializeMobileAds,
    Future<void> Function(RequestConfiguration)? updateRequestConfiguration,
  })  : _consent = consentService ?? AdConsentService(),
        _initializeMobileAds =
            initializeMobileAds ?? MobileAds.instance.initialize,
        _updateRequestConfiguration = updateRequestConfiguration ??
            MobileAds.instance.updateRequestConfiguration;

  final AdConsentService _consent;
  final Future<InitializationStatus> Function() _initializeMobileAds;
  final Future<void> Function(RequestConfiguration) _updateRequestConfiguration;

  bool _started = false;
  bool _mobileAdsReady = false;
  ConsentGatherResult? lastConsentResult;

  bool get isMobileAdsReady => _mobileAdsReady;

  AdConsentService get consentService => _consent;

  /// Fire-and-forget safe entry used from app startup.
  Future<AdBootstrapState> bootstrap({bool debugGeographyEea = false}) async {
    if (!AdConfig.adsEnabled) {
      return const AdBootstrapState(
        adsEnabled: false,
        canRequestAds: false,
        mobileAdsInitialized: false,
        reason: 'Ads disabled — missing production AdMob IDs or config',
      );
    }

    if (_started && _mobileAdsReady) {
      final allowed = await _consent.canRequestAds;
      return AdBootstrapState(
        adsEnabled: true,
        canRequestAds: allowed,
        mobileAdsInitialized: true,
      );
    }
    _started = true;

    final consent = await _consent.gatherConsent(
      debugGeographyEea: debugGeographyEea,
    );
    lastConsentResult = consent;

    if (!consent.canRequestAds) {
      return AdBootstrapState(
        adsEnabled: true,
        canRequestAds: false,
        mobileAdsInitialized: false,
        reason: consent.errorMessage ?? 'Ad requests not permitted',
      );
    }

    try {
      await _initializeMobileAds();
      await _updateRequestConfiguration(
        RequestConfiguration(
          maxAdContentRating: AdConfig.maxAdContentRating,
        ),
      );
      _mobileAdsReady = true;
      return const AdBootstrapState(
        adsEnabled: true,
        canRequestAds: true,
        mobileAdsInitialized: true,
      );
    } catch (e) {
      debugPrint('Mobile Ads init failed: $e');
      return AdBootstrapState(
        adsEnabled: true,
        canRequestAds: true,
        mobileAdsInitialized: false,
        reason: e.toString(),
      );
    }
  }
}

class AdBootstrapState {
  const AdBootstrapState({
    required this.adsEnabled,
    required this.canRequestAds,
    required this.mobileAdsInitialized,
    this.reason,
  });

  final bool adsEnabled;
  final bool canRequestAds;
  final bool mobileAdsInitialized;
  final String? reason;

  bool get mayLoadAds =>
      adsEnabled && canRequestAds && mobileAdsInitialized;
}

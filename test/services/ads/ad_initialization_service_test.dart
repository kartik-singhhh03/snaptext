import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:snaptext/services/ads/ad_consent_service.dart';
import 'package:snaptext/services/ads/ad_initialization_service.dart';

class _FakeConsent extends AdConsentService {
  _FakeConsent({
    required this.gatherResult,
    this.privacyRequired = false,
  });

  final ConsentGatherResult gatherResult;
  final bool privacyRequired;
  int gatherCalls = 0;

  @override
  Future<ConsentGatherResult> gatherConsent({
    bool debugGeographyEea = false,
  }) async {
    gatherCalls++;
    return gatherResult;
  }

  @override
  Future<bool> get canRequestAds async => gatherResult.canRequestAds;

  @override
  Future<bool> get isPrivacyOptionsRequired async => privacyRequired;
}

void main() {
  test('bootstrap skips Mobile Ads when consent declines', () async {
    var initCalls = 0;
    final service = AdInitializationService(
      consentService: _FakeConsent(
        gatherResult: const ConsentGatherResult(
          completed: true,
          canRequestAds: false,
          errorMessage: 'declined',
        ),
      ),
      initializeMobileAds: () async {
        initCalls++;
        return InitializationStatus({});
      },
      updateRequestConfiguration: (_) async {},
    );

    final state = await service.bootstrap();
    expect(state.adsEnabled, isTrue);
    expect(state.canRequestAds, isFalse);
    expect(state.mobileAdsInitialized, isFalse);
    expect(state.mayLoadAds, isFalse);
    expect(initCalls, 0);
  });

  test('bootstrap skips Mobile Ads when consent update fails', () async {
    var initCalls = 0;
    final service = AdInitializationService(
      consentService: _FakeConsent(
        gatherResult: const ConsentGatherResult(
          completed: false,
          canRequestAds: false,
          errorMessage: 'Consent information update failed',
        ),
      ),
      initializeMobileAds: () async {
        initCalls++;
        return InitializationStatus({});
      },
      updateRequestConfiguration: (_) async {},
    );

    final state = await service.bootstrap();
    expect(state.mayLoadAds, isFalse);
    expect(initCalls, 0);
  });

  test('bootstrap initializes Mobile Ads when consent allows', () async {
    var initCalls = 0;
    var configCalls = 0;
    final service = AdInitializationService(
      consentService: _FakeConsent(
        gatherResult: const ConsentGatherResult(
          completed: true,
          canRequestAds: true,
        ),
      ),
      initializeMobileAds: () async {
        initCalls++;
        return InitializationStatus({});
      },
      updateRequestConfiguration: (_) async {
        configCalls++;
      },
    );

    final state = await service.bootstrap();
    expect(state.mayLoadAds, isTrue);
    expect(initCalls, 1);
    expect(configCalls, 1);
    expect(service.isMobileAdsReady, isTrue);
  });

  test('bootstrap handles Mobile Ads init failure without throwing', () async {
    final service = AdInitializationService(
      consentService: _FakeConsent(
        gatherResult: const ConsentGatherResult(
          completed: true,
          canRequestAds: true,
        ),
      ),
      initializeMobileAds: () async {
        throw StateError('offline');
      },
      updateRequestConfiguration: (_) async {},
    );

    final state = await service.bootstrap();
    expect(state.mobileAdsInitialized, isFalse);
    expect(state.mayLoadAds, isFalse);
    expect(state.reason, contains('offline'));
  });

  test('privacy options required flag is readable from fake consent', () async {
    final consent = _FakeConsent(
      gatherResult: const ConsentGatherResult(
        completed: true,
        canRequestAds: true,
      ),
      privacyRequired: true,
    );
    expect(await consent.isPrivacyOptionsRequired, isTrue);
  });
}

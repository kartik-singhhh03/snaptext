import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Thin UMP wrapper. Production privacy messages must be configured in AdMob.
class AdConsentService {
  AdConsentService({
    ConsentInformation? consentInformation,
  }) : _consent = consentInformation ?? ConsentInformation.instance;

  final ConsentInformation _consent;

  Future<bool> get canRequestAds => _consent.canRequestAds();

  Future<PrivacyOptionsRequirementStatus> get privacyOptionsRequirementStatus =>
      _consent.getPrivacyOptionsRequirementStatus();

  Future<bool> get isPrivacyOptionsRequired async =>
      (await privacyOptionsRequirementStatus) ==
      PrivacyOptionsRequirementStatus.required;

  /// Request consent update and show form if required. Never throws to callers.
  Future<ConsentGatherResult> gatherConsent({
    bool debugGeographyEea = false,
  }) async {
    try {
      final params = ConsentRequestParameters(
        consentDebugSettings: kDebugMode && debugGeographyEea
            ? ConsentDebugSettings(
                debugGeography: DebugGeography.debugGeographyEea,
              )
            : null,
      );

      final updateOk = await _requestInfoUpdate(params);
      if (!updateOk) {
        return const ConsentGatherResult(
          completed: false,
          canRequestAds: false,
          errorMessage: 'Consent information update failed',
        );
      }

      await _loadAndShowIfRequired();
      final allowed = await _consent.canRequestAds();
      return ConsentGatherResult(completed: true, canRequestAds: allowed);
    } catch (e) {
      return ConsentGatherResult(
        completed: false,
        canRequestAds: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<bool> _requestInfoUpdate(ConsentRequestParameters params) {
    final completer = Completer<bool>();
    try {
      _consent.requestConsentInfoUpdate(
        params,
        () {
          if (!completer.isCompleted) completer.complete(true);
        },
        (error) {
          debugPrint('UMP consent update error: ${error.message}');
          if (!completer.isCompleted) completer.complete(false);
        },
      );
    } catch (e) {
      // MissingPluginException in tests is not a PlatformException.
      debugPrint('UMP consent update threw: $e');
      if (!completer.isCompleted) completer.complete(false);
    }
    return completer.future.timeout(
      const Duration(seconds: 8),
      onTimeout: () {
        debugPrint('UMP consent update timed out');
        return false;
      },
    );
  }

  Future<void> _loadAndShowIfRequired() async {
    try {
      await ConsentForm.loadAndShowConsentFormIfRequired((error) {
        if (error != null) {
          debugPrint('UMP form error: ${error.message}');
        }
      });
    } catch (e) {
      debugPrint('UMP form threw: $e');
    }
  }

  Future<FormError?> showPrivacyOptionsForm() async {
    try {
      FormError? result;
      await ConsentForm.showPrivacyOptionsForm((error) {
        result = error;
      });
      return result;
    } catch (e) {
      debugPrint('UMP privacy options threw: $e');
      return null;
    }
  }
}

class ConsentGatherResult {
  const ConsentGatherResult({
    required this.completed,
    required this.canRequestAds,
    this.errorMessage,
  });

  final bool completed;
  final bool canRequestAds;
  final String? errorMessage;
}

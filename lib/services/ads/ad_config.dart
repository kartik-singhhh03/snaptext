import 'package:flutter/foundation.dart';

/// AdMob configuration — debug uses Google sample IDs; release requires real IDs.
///
/// Production IDs are public configuration (not secrets). Supply via:
/// `--dart-define=ADMOB_APP_ID=... --dart-define=ADMOB_NATIVE_UNIT_ID=...`
/// and matching `android/ads.properties` for the APPLICATION_ID manifest entry.
///
/// `ADMOB_APP_ID` (manifest / APPLICATION_ID) and `ADMOB_NATIVE_UNIT_ID`
/// (Dart native ad requests) are distinct values and must both be configured.
abstract final class AdConfig {
  /// Intended AdMob console ad unit / placement name for the Home native ad.
  /// This is a human label — not an ad unit ID. Create the unit with this name
  /// in AdMob, then paste the real `ca-app-pub-…/…` ID into dart-defines.
  static const String homeNativePlacementName = 'Home_Native_Ad';

  /// Google sample App ID (debug / documentation only).
  static const String googleTestAppId = 'ca-app-pub-3940256099942544~3347511713';

  /// Google sample native unit (debug only).
  static const String googleTestNativeUnitId =
      'ca-app-pub-3940256099942544/2247696110';

  static const String _prodAppId = String.fromEnvironment('ADMOB_APP_ID');
  static const String _prodNativeUnitId =
      String.fromEnvironment('ADMOB_NATIVE_UNIT_ID');

  static bool _looksLikeGoogleSample(String value) =>
      value.contains('3940256099942544');

  /// True when release build has non-sample production IDs.
  static bool get hasProductionIds {
    if (_prodAppId.isEmpty || _prodNativeUnitId.isEmpty) return false;
    if (_looksLikeGoogleSample(_prodAppId)) return false;
    if (_looksLikeGoogleSample(_prodNativeUnitId)) return false;
    return true;
  }

  /// Whether this build may request ads at all.
  static bool get adsEnabled {
    if (kDebugMode) return true;
    return hasProductionIds;
  }

  static String get appId {
    if (kDebugMode) return googleTestAppId;
    return hasProductionIds ? _prodAppId : '';
  }

  static String get nativeAdUnitId {
    if (kDebugMode) return googleTestNativeUnitId;
    return hasProductionIds ? _prodNativeUnitId : '';
  }

  static bool get isUsingGoogleSampleIds =>
      kDebugMode ||
      _looksLikeGoogleSample(appId) ||
      _looksLikeGoogleSample(nativeAdUnitId);

  /// Max ad content rating — G (general). Audience policy is developer-confirmed.
  /// Value matches [MaxAdContentRating.g] from google_mobile_ads.
  static const String maxAdContentRating = 'G';
}

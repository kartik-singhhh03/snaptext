import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import 'ad_config.dart';

typedef NativeAdFactory = NativeAd Function({
  required String adUnitId,
  required NativeAdListener listener,
  required AdRequest request,
  NativeTemplateStyle? nativeTemplateStyle,
});

/// Test seam that never touches the Mobile Ads platform channel.
typedef NativeAdTestLoader = Future<NativeAd?> Function({
  required Color backgroundColor,
  required Color primaryTextColor,
  required Color secondaryTextColor,
});

/// Loads at most one Home native ad; handles dispose and single-flight loads.
class NativeAdService {
  NativeAdService({
    NativeAdFactory? adFactory,
    this.testLoader,
  })  : _adFactory = adFactory ?? _defaultFactory;

  final NativeAdFactory _adFactory;
  final NativeAdTestLoader? testLoader;

  NativeAd? _ad;
  bool _loading = false;
  bool _loadAttempted = false;

  NativeAd? get ad => _ad;
  bool get isLoading => _loading;
  bool get hasLoadedAd => _ad != null;
  bool get loadAttempted => _loadAttempted;

  static NativeAd _defaultFactory({
    required String adUnitId,
    required NativeAdListener listener,
    required AdRequest request,
    NativeTemplateStyle? nativeTemplateStyle,
  }) {
    return NativeAd(
      adUnitId: adUnitId,
      listener: listener,
      request: request,
      nativeTemplateStyle: nativeTemplateStyle,
    );
  }

  /// Loads a small-template native ad. Safe to call once; ignores duplicates.
  Future<NativeAd?> loadHomeNativeAd({
    required Color backgroundColor,
    required Color primaryTextColor,
    required Color secondaryTextColor,
    VoidCallback? onLoaded,
    void Function(String message)? onFailed,
  }) async {
    if (!AdConfig.adsEnabled || AdConfig.nativeAdUnitId.isEmpty) {
      onFailed?.call('Ads not configured');
      return null;
    }
    if (_loading || _loadAttempted) {
      return _ad;
    }
    _loading = true;
    _loadAttempted = true;

    if (testLoader != null) {
      try {
        final loaded = await testLoader!(
          backgroundColor: backgroundColor,
          primaryTextColor: primaryTextColor,
          secondaryTextColor: secondaryTextColor,
        );
        _ad = loaded;
        _loading = false;
        if (loaded != null) {
          onLoaded?.call();
        } else {
          onFailed?.call('Ad failed to load');
        }
        return _ad;
      } catch (e) {
        _ad = null;
        _loading = false;
        onFailed?.call(e.toString());
        return null;
      }
    }

    final completer = Completer<void>();

    final nativeAd = _adFactory(
      adUnitId: AdConfig.nativeAdUnitId,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: backgroundColor,
        cornerRadius: 10,
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: primaryTextColor,
          style: NativeTemplateFontStyle.normal,
          size: 14,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: secondaryTextColor,
          style: NativeTemplateFontStyle.normal,
          size: 12,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: secondaryTextColor,
          style: NativeTemplateFontStyle.normal,
          size: 12,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          _ad = ad as NativeAd;
          _loading = false;
          onLoaded?.call();
          if (!completer.isCompleted) completer.complete();
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Native ad failed: ${error.message}');
          ad.dispose();
          _ad = null;
          _loading = false;
          onFailed?.call(error.message);
          if (!completer.isCompleted) completer.complete();
        },
      ),
    );

    try {
      await nativeAd.load();
      await completer.future;
    } catch (e) {
      debugPrint('Native ad load exception: $e');
      nativeAd.dispose();
      _ad = null;
      _loading = false;
      onFailed?.call(e.toString());
    }

    return _ad;
  }

  /// Allows a single retry after an intentional reset (e.g. privacy change).
  void resetForReload() {
    dispose();
    _loadAttempted = false;
  }

  void dispose() {
    _ad?.dispose();
    _ad = null;
    _loading = false;
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/ads/ad_config.dart';

void main() {
  group('AdConfig', () {
    test('debug uses Google sample App ID and native unit', () {
      expect(AdConfig.googleTestAppId, 'ca-app-pub-3940256099942544~3347511713');
      expect(
        AdConfig.googleTestNativeUnitId,
        'ca-app-pub-3940256099942544/2247696110',
      );
      // flutter_test runs as debug → ads enabled with sample IDs.
      expect(AdConfig.adsEnabled, isTrue);
      expect(AdConfig.appId, AdConfig.googleTestAppId);
      expect(AdConfig.nativeAdUnitId, AdConfig.googleTestNativeUnitId);
      expect(AdConfig.isUsingGoogleSampleIds, isTrue);
    });

    test('production IDs are absent without dart-define', () {
      expect(AdConfig.hasProductionIds, isFalse);
    });

    test('max ad content rating is general audience G', () {
      expect(AdConfig.maxAdContentRating, 'G');
    });

    test('Home native placement name is documented for AdMob console', () {
      expect(AdConfig.homeNativePlacementName, 'Home_Native_Ad');
    });
  });
}

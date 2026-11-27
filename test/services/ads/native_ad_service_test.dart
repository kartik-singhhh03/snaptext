import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snaptext/services/ads/native_ad_service.dart';

void main() {
  test('dispose is safe before any load', () {
    final service = NativeAdService(
      testLoader: ({
        required backgroundColor,
        required primaryTextColor,
        required secondaryTextColor,
      }) async =>
          null,
    );
    service.dispose();
    expect(service.hasLoadedAd, isFalse);
    expect(service.loadAttempted, isFalse);
  });

  test('failed load hides inventory and blocks tight retries', () async {
    var loads = 0;
    final service = NativeAdService(
      testLoader: ({
        required backgroundColor,
        required primaryTextColor,
        required secondaryTextColor,
      }) async {
        loads++;
        return null;
      },
    );

    String? failure;
    final ad = await service.loadHomeNativeAd(
      backgroundColor: Colors.white,
      primaryTextColor: Colors.black,
      secondaryTextColor: Colors.grey,
      onFailed: (m) => failure = m,
    );

    expect(ad, isNull);
    expect(failure, isNotNull);
    expect(service.hasLoadedAd, isFalse);
    expect(loads, 1);

    final again = await service.loadHomeNativeAd(
      backgroundColor: Colors.white,
      primaryTextColor: Colors.black,
      secondaryTextColor: Colors.grey,
    );
    expect(again, isNull);
    expect(loads, 1);

    service.resetForReload();
    expect(service.loadAttempted, isFalse);

    await service.loadHomeNativeAd(
      backgroundColor: Colors.white,
      primaryTextColor: Colors.black,
      secondaryTextColor: Colors.grey,
    );
    expect(loads, 2);
  });

  test('loader exception does not throw to caller', () async {
    final service = NativeAdService(
      testLoader: ({
        required backgroundColor,
        required primaryTextColor,
        required secondaryTextColor,
      }) async {
        throw StateError('offline');
      },
    );

    final ad = await service.loadHomeNativeAd(
      backgroundColor: Colors.white,
      primaryTextColor: Colors.black,
      secondaryTextColor: Colors.grey,
    );
    expect(ad, isNull);
    expect(service.hasLoadedAd, isFalse);
  });
}

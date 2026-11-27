import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/subscription/subscription_config.dart';

void main() {
  group('SubscriptionConfig', () {
    test('Play product and base-plan identifiers are documented', () {
      expect(SubscriptionConfig.playSubscriptionId, 'snaptext_pro');
      expect(SubscriptionConfig.monthlyBasePlanId, 'monthly');
      expect(SubscriptionConfig.annualBasePlanId, 'annual');
      expect(
        SubscriptionConfig.monthlyStoreProductId,
        'snaptext_pro:monthly',
      );
      expect(
        SubscriptionConfig.annualStoreProductId,
        'snaptext_pro:annual',
      );
      expect(SubscriptionConfig.proEntitlementId, 'pro');
      expect(SubscriptionConfig.defaultOfferingId, 'default');
      expect(SubscriptionConfig.monthlyPackageId, r'$rc_monthly');
      expect(SubscriptionConfig.annualPackageId, r'$rc_annual');
    });

    test('missing public SDK key leaves purchases unconfigured', () {
      expect(SubscriptionConfig.androidPublicSdkKey, isEmpty);
      expect(SubscriptionConfig.hasAndroidPublicSdkKey, isFalse);
    });
  });
}

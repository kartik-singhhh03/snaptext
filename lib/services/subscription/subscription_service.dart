import 'subscription_models.dart';

/// Abstraction over RevenueCat / Play Billing for production and tests.
abstract class SubscriptionService {
  ProEntitlementStatus get status;

  bool get isProActive => status == ProEntitlementStatus.active;

  /// True once status is no longer [ProEntitlementStatus.loading].
  bool get isResolved => status != ProEntitlementStatus.loading;

  SubscriptionOfferingView? get currentOffering;

  String? get lastError;

  Stream<ProEntitlementStatus> get statusChanges;

  Future<void> initialize();

  Future<void> refreshCustomerInfo();

  Future<SubscriptionOfferingView?> loadOfferings();

  Future<PurchaseOutcome> purchase(PaywallPackageView package);

  Future<RestoreOutcome> restorePurchases();

  /// Opens Google Play subscription management (or a documented fallback URL).
  Future<bool> openManageSubscriptions();

  void dispose();
}

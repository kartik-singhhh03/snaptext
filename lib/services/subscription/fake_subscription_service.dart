import 'dart:async';

import 'subscription_models.dart';
import 'subscription_service.dart';

/// In-memory subscription double for widget/unit tests (never hits stores).
class FakeSubscriptionService implements SubscriptionService {
  FakeSubscriptionService({
    ProEntitlementStatus initialStatus = ProEntitlementStatus.inactive,
    this.offering,
    this.purchaseResult,
    this.restoreResult,
    this.manageOpens = true,
    this.initializeDelay = Duration.zero,
  }) : _status = initialStatus;

  final _statusController =
      StreamController<ProEntitlementStatus>.broadcast();

  ProEntitlementStatus _status;
  SubscriptionOfferingView? offering;
  PurchaseOutcome? purchaseResult;
  RestoreOutcome? restoreResult;
  bool manageOpens;
  Duration initializeDelay;

  int initializeCalls = 0;
  int refreshCalls = 0;
  int purchaseCalls = 0;
  int restoreCalls = 0;
  PaywallPackageView? lastPurchased;

  @override
  ProEntitlementStatus get status => _status;

  @override
  bool get isProActive => _status == ProEntitlementStatus.active;

  @override
  bool get isResolved => _status != ProEntitlementStatus.loading;

  @override
  SubscriptionOfferingView? get currentOffering => offering;

  @override
  String? get lastError => null;

  @override
  Stream<ProEntitlementStatus> get statusChanges => _statusController.stream;

  void setStatus(ProEntitlementStatus next) {
    _status = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }

  @override
  Future<void> initialize() async {
    initializeCalls++;
    if (initializeDelay > Duration.zero) {
      await Future<void>.delayed(initializeDelay);
    }
    if (_status == ProEntitlementStatus.loading) {
      setStatus(ProEntitlementStatus.inactive);
    }
  }

  @override
  Future<void> refreshCustomerInfo() async {
    refreshCalls++;
  }

  @override
  Future<SubscriptionOfferingView?> loadOfferings() async => offering;

  @override
  Future<PurchaseOutcome> purchase(PaywallPackageView package) async {
    purchaseCalls++;
    lastPurchased = package;
    final result = purchaseResult ??
        PurchaseOutcome.success(proActive: true);
    if (result.kind == PurchaseOutcomeKind.success && result.proActive) {
      setStatus(ProEntitlementStatus.active);
    }
    return result;
  }

  @override
  Future<RestoreOutcome> restorePurchases() async {
    restoreCalls++;
    final result = restoreResult ??
        const RestoreOutcome(
          proActive: false,
          message: 'No SnapText Pro subscription found',
        );
    if (result.proActive) {
      setStatus(ProEntitlementStatus.active);
    }
    return result;
  }

  @override
  Future<bool> openManageSubscriptions() async => manageOpens;

  @override
  void dispose() {
    _statusController.close();
  }
}

/// Sample store-priced packages for paywall widget tests.
SubscriptionOfferingView sampleOffering({
  String monthlyPrice = '₹99.00',
  String annualPrice = '₹699.00',
  double monthly = 99,
  double annual = 699,
}) {
  return SubscriptionOfferingView(
    identifier: 'default',
    monthly: PaywallPackageView(
      kind: SubscriptionPlanKind.monthly,
      packageIdentifier: r'$rc_monthly',
      storeProductId: 'snaptext_pro:monthly',
      priceString: monthlyPrice,
      currencyCode: 'INR',
      price: monthly,
      billingPeriodLabel: 'month',
      rawPackage: 'monthly-raw',
    ),
    annual: PaywallPackageView(
      kind: SubscriptionPlanKind.annual,
      packageIdentifier: r'$rc_annual',
      storeProductId: 'snaptext_pro:annual',
      priceString: annualPrice,
      currencyCode: 'INR',
      price: annual,
      billingPeriodLabel: 'year',
      pricePerMonthString: '₹58.25',
      rawPackage: 'annual-raw',
    ),
  );
}

/// Authoritative Pro entitlement lifecycle for SnapText.
enum ProEntitlementStatus {
  /// CustomerInfo / configure in flight.
  loading,

  /// `entitlements.active['pro']` present.
  active,

  /// Configured and known free (no active pro).
  inactive,

  /// Public SDK key missing — purchases disabled.
  notConfigured,

  /// Lookup failed; treat conservatively for ads.
  unknown,
}

enum SubscriptionPlanKind {
  monthly,
  annual,
}

/// Display model for a paywall package — prices come from the store only.
class PaywallPackageView {
  const PaywallPackageView({
    required this.kind,
    required this.packageIdentifier,
    required this.storeProductId,
    required this.priceString,
    required this.currencyCode,
    required this.price,
    required this.billingPeriodLabel,
    this.pricePerMonthString,
    this.rawPackage,
  });

  final SubscriptionPlanKind kind;
  final String packageIdentifier;
  final String storeProductId;
  final String priceString;
  final String currencyCode;
  final double price;
  final String billingPeriodLabel;
  final String? pricePerMonthString;

  /// Opaque store package handle (RevenueCat [Package] or test double).
  final Object? rawPackage;

  bool get isMonthly => kind == SubscriptionPlanKind.monthly;
  bool get isAnnual => kind == SubscriptionPlanKind.annual;
}

class SubscriptionOfferingView {
  const SubscriptionOfferingView({
    required this.identifier,
    this.monthly,
    this.annual,
  });

  final String identifier;
  final PaywallPackageView? monthly;
  final PaywallPackageView? annual;

  bool get hasAnyPackage => monthly != null || annual != null;

  List<PaywallPackageView> get packages => [
        ?monthly,
        ?annual,
      ];
}

enum PurchaseOutcomeKind {
  success,
  cancelled,
  pending,
  alreadyOwned,
  productUnavailable,
  notConfigured,
  networkError,
  failed,
}

class PurchaseOutcome {
  const PurchaseOutcome({
    required this.kind,
    this.message,
    this.proActive = false,
  });

  final PurchaseOutcomeKind kind;
  final String? message;
  final bool proActive;

  static const cancelled = PurchaseOutcome(kind: PurchaseOutcomeKind.cancelled);
  static const pending = PurchaseOutcome(kind: PurchaseOutcomeKind.pending);

  factory PurchaseOutcome.success({required bool proActive}) => PurchaseOutcome(
        kind: PurchaseOutcomeKind.success,
        proActive: proActive,
      );

  factory PurchaseOutcome.failed(String message) => PurchaseOutcome(
        kind: PurchaseOutcomeKind.failed,
        message: message,
      );
}

class RestoreOutcome {
  const RestoreOutcome({
    required this.proActive,
    this.message,
    this.error = false,
  });

  final bool proActive;
  final String? message;
  final bool error;
}

/// Computes annual savings only from live store prices (never hardcoded).
String? annualSavingsLabel({
  required PaywallPackageView? monthly,
  required PaywallPackageView? annual,
}) {
  if (monthly == null || annual == null) return null;
  if (monthly.price <= 0 || annual.price <= 0) return null;
  final yearlyIfMonthly = monthly.price * 12;
  if (yearlyIfMonthly <= annual.price) return null;
  final saved = yearlyIfMonthly - annual.price;
  final pct = ((saved / yearlyIfMonthly) * 100).round();
  if (pct <= 0) return null;
  return 'Save about $pct% vs paying monthly';
}

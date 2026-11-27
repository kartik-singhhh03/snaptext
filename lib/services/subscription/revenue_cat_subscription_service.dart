import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'subscription_config.dart';
import 'subscription_models.dart';
import 'subscription_service.dart';

/// Production RevenueCat-backed subscription service (Android public SDK key).
class RevenueCatSubscriptionService implements SubscriptionService {
  RevenueCatSubscriptionService();

  final _statusController =
      StreamController<ProEntitlementStatus>.broadcast();

  ProEntitlementStatus _status = ProEntitlementStatus.loading;
  SubscriptionOfferingView? _offering;
  String? _lastError;
  bool _initialized = false;

  @override
  ProEntitlementStatus get status => _status;

  @override
  bool get isProActive => _status == ProEntitlementStatus.active;

  @override
  bool get isResolved => _status != ProEntitlementStatus.loading;

  @override
  SubscriptionOfferingView? get currentOffering => _offering;

  @override
  String? get lastError => _lastError;

  @override
  Stream<ProEntitlementStatus> get statusChanges => _statusController.stream;

  void _setStatus(ProEntitlementStatus next) {
    if (_status == next) return;
    _status = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }

  bool _proFromCustomerInfo(CustomerInfo info) {
    return info.entitlements.active.containsKey(
      SubscriptionConfig.proEntitlementId,
    );
  }

  PaywallPackageView? _mapPackage(Package? package, SubscriptionPlanKind kind) {
    if (package == null) return null;
    final product = package.storeProduct;
    return PaywallPackageView(
      kind: kind,
      packageIdentifier: package.identifier,
      storeProductId: product.identifier,
      priceString: product.priceString,
      currencyCode: product.currencyCode,
      price: product.price,
      billingPeriodLabel:
          kind == SubscriptionPlanKind.monthly ? 'month' : 'year',
      pricePerMonthString: product.pricePerMonthString,
      rawPackage: package,
    );
  }

  SubscriptionOfferingView _mapOffering(Offering offering) {
    return SubscriptionOfferingView(
      identifier: offering.identifier,
      monthly: _mapPackage(offering.monthly, SubscriptionPlanKind.monthly),
      annual: _mapPackage(offering.annual, SubscriptionPlanKind.annual),
    );
  }

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _setStatus(ProEntitlementStatus.loading);

    if (!SubscriptionConfig.purchasesConfigured) {
      _lastError = 'RevenueCat Android public SDK key not configured';
      _setStatus(ProEntitlementStatus.notConfigured);
      return;
    }

    try {
      if (kDebugMode) {
        await Purchases.setLogLevel(LogLevel.debug);
      }
      final configuration = PurchasesConfiguration(
        SubscriptionConfig.androidPublicSdkKey,
      );
      await Purchases.configure(configuration);

      // Prefer cached CustomerInfo first to avoid Pro ad flash.
      try {
        final cached = await Purchases.getCustomerInfo();
        _setStatus(
          _proFromCustomerInfo(cached)
              ? ProEntitlementStatus.active
              : ProEntitlementStatus.inactive,
        );
      } catch (_) {
        // Continue to network refresh.
      }

      await refreshCustomerInfo();
      await loadOfferings();
    } catch (e) {
      debugPrint('RevenueCat initialize failed: $e');
      _lastError = e.toString();
      if (_status == ProEntitlementStatus.loading) {
        _setStatus(ProEntitlementStatus.unknown);
      }
    }
  }

  @override
  Future<void> refreshCustomerInfo() async {
    if (!SubscriptionConfig.purchasesConfigured) {
      _setStatus(ProEntitlementStatus.notConfigured);
      return;
    }
    try {
      final info = await Purchases.getCustomerInfo();
      _lastError = null;
      _setStatus(
        _proFromCustomerInfo(info)
            ? ProEntitlementStatus.active
            : ProEntitlementStatus.inactive,
      );
    } catch (e) {
      debugPrint('RevenueCat CustomerInfo refresh failed: $e');
      _lastError = e.toString();
      if (_status != ProEntitlementStatus.active) {
        _setStatus(ProEntitlementStatus.unknown);
      }
    }
  }

  @override
  Future<SubscriptionOfferingView?> loadOfferings() async {
    if (!SubscriptionConfig.purchasesConfigured) {
      _offering = null;
      return null;
    }
    try {
      final offerings = await Purchases.getOfferings();
      final current = offerings.current ??
          offerings.all[SubscriptionConfig.defaultOfferingId];
      if (current == null) {
        _offering = null;
        _lastError = 'No current offering available';
        return null;
      }
      _offering = _mapOffering(current);
      _lastError = null;
      return _offering;
    } catch (e) {
      debugPrint('RevenueCat offerings failed: $e');
      _lastError = e.toString();
      _offering = null;
      return null;
    }
  }

  @override
  Future<PurchaseOutcome> purchase(PaywallPackageView package) async {
    if (!SubscriptionConfig.purchasesConfigured) {
      return const PurchaseOutcome(
        kind: PurchaseOutcomeKind.notConfigured,
        message: 'Subscriptions are not configured for this build',
      );
    }
    final raw = package.rawPackage;
    if (raw is! Package) {
      return PurchaseOutcome.failed('Product unavailable');
    }

    try {
      final result = await Purchases.purchase(PurchaseParams.package(raw));
      final pro = _proFromCustomerInfo(result.customerInfo);
      _setStatus(
        pro ? ProEntitlementStatus.active : ProEntitlementStatus.inactive,
      );
      if (!pro) {
        return PurchaseOutcome.failed(
          'Purchase completed but Pro entitlement is not active yet',
        );
      }
      return PurchaseOutcome.success(proActive: true);
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      switch (code) {
        case PurchasesErrorCode.purchaseCancelledError:
          return PurchaseOutcome.cancelled;
        case PurchasesErrorCode.paymentPendingError:
          return PurchaseOutcome.pending;
        case PurchasesErrorCode.productAlreadyPurchasedError:
          await refreshCustomerInfo();
          return PurchaseOutcome(
            kind: PurchaseOutcomeKind.alreadyOwned,
            proActive: isProActive,
            message: e.message,
          );
        case PurchasesErrorCode.networkError:
          return PurchaseOutcome(
            kind: PurchaseOutcomeKind.networkError,
            message: e.message ?? 'Network error',
          );
        case PurchasesErrorCode.productNotAvailableForPurchaseError:
          return const PurchaseOutcome(
            kind: PurchaseOutcomeKind.productUnavailable,
            message: 'This subscription is not available right now',
          );
        default:
          return PurchaseOutcome.failed(e.message ?? 'Purchase failed');
      }
    } catch (e) {
      return PurchaseOutcome.failed(e.toString());
    }
  }

  @override
  Future<RestoreOutcome> restorePurchases() async {
    if (!SubscriptionConfig.purchasesConfigured) {
      return const RestoreOutcome(
        proActive: false,
        error: true,
        message: 'Subscriptions are not configured for this build',
      );
    }
    try {
      final info = await Purchases.restorePurchases();
      final pro = _proFromCustomerInfo(info);
      _setStatus(
        pro ? ProEntitlementStatus.active : ProEntitlementStatus.inactive,
      );
      return RestoreOutcome(
        proActive: pro,
        message: pro
            ? null
            : 'No SnapText Pro subscription found for this Google Play account',
      );
    } catch (e) {
      return RestoreOutcome(
        proActive: isProActive,
        error: true,
        message: e.toString(),
      );
    }
  }

  @override
  Future<bool> openManageSubscriptions() async {
    final uri = Uri.parse(
      'https://play.google.com/store/account/subscriptions'
      '?package=${Uri.encodeComponent('com.snaptext.snaptext')}'
      '&sku=${Uri.encodeComponent(SubscriptionConfig.playSubscriptionId)}',
    );
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      final fallback = Uri.parse(
        'https://play.google.com/store/account/subscriptions',
      );
      return await launchUrl(fallback, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Manage subscriptions failed: $e');
      return false;
    }
  }

  @override
  void dispose() {
    _statusController.close();
  }
}

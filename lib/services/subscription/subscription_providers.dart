import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'revenue_cat_subscription_service.dart';
import 'subscription_models.dart';
import 'subscription_service.dart';

final subscriptionServiceProvider = Provider<SubscriptionService>((ref) {
  final service = RevenueCatSubscriptionService();
  ref.onDispose(service.dispose);
  return service;
});

/// Initializes RevenueCat and exposes entitlement status.
final subscriptionControllerProvider =
    NotifierProvider<SubscriptionController, ProEntitlementStatus>(
  SubscriptionController.new,
);

class SubscriptionController extends Notifier<ProEntitlementStatus> {
  bool _started = false;

  SubscriptionService get _service => ref.read(subscriptionServiceProvider);

  @override
  ProEntitlementStatus build() {
    Future.microtask(_ensureInitialized);
    return _service.status;
  }

  Future<void> _ensureInitialized() async {
    if (_started) return;
    _started = true;
    await _service.initialize();
    if (!ref.mounted) return;
    state = _service.status;
    _service.statusChanges.listen((status) {
      if (ref.mounted) state = status;
    });
  }

  Future<void> refresh() async {
    await _ensureInitialized();
    await _service.refreshCustomerInfo();
    if (ref.mounted) state = _service.status;
  }

  Future<SubscriptionOfferingView?> loadOfferings() async {
    await _ensureInitialized();
    return _service.loadOfferings();
  }

  Future<PurchaseOutcome> purchase(PaywallPackageView package) async {
    await _ensureInitialized();
    final outcome = await _service.purchase(package);
    if (!ref.mounted) return outcome;
    state = _service.status;
    return outcome;
  }

  Future<RestoreOutcome> restore() async {
    await _ensureInitialized();
    final outcome = await _service.restorePurchases();
    if (!ref.mounted) return outcome;
    state = _service.status;
    return outcome;
  }

  Future<bool> openManageSubscriptions() =>
      _service.openManageSubscriptions();

  /// Call when app returns to foreground.
  Future<void> onAppResumed() async {
    if (!_started) return;
    await refresh();
  }
}

/// True only when Pro entitlement is confirmed active.
final isProActiveProvider = Provider<bool>((ref) {
  return ref.watch(subscriptionControllerProvider) ==
      ProEntitlementStatus.active;
});

/// Offerings for the paywall (null while loading / unavailable).
final subscriptionOfferingProvider =
    FutureProvider<SubscriptionOfferingView?>((ref) async {
  // Ensure controller has started.
  ref.watch(subscriptionControllerProvider);
  final controller = ref.read(subscriptionControllerProvider.notifier);
  return controller.loadOfferings();
});

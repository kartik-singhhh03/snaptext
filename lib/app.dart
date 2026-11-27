import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/theme_controller.dart';
import 'services/ads/ad_providers.dart';
import 'services/image/image_selection_provider.dart';
import 'services/subscription/subscription_models.dart';
import 'services/subscription/subscription_providers.dart';

/// Root SnapText application widget.
class SnapTextApp extends ConsumerStatefulWidget {
  const SnapTextApp({
    super.key,
    this.router,
    this.skipLostDataRecovery = false,
    this.skipAdBootstrap = false,
    this.skipSubscriptionBootstrap = false,
  });

  /// Optional router override for tests.
  final GoRouter? router;

  /// Tests can skip Android lost-data recovery.
  final bool skipLostDataRecovery;

  /// Tests skip UMP / Mobile Ads bootstrap (no platform plugins).
  final bool skipAdBootstrap;

  /// Tests skip RevenueCat initialize when a fake service is injected.
  final bool skipSubscriptionBootstrap;

  @override
  ConsumerState<SnapTextApp> createState() => _SnapTextAppState();
}

class _SnapTextAppState extends ConsumerState<SnapTextApp>
    with WidgetsBindingObserver {
  late final GoRouter _router;
  bool _recoveryStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router = widget.router ?? createAppRouter();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runLostDataRecovery();
      // 1) Subscription entitlement first (non-blocking for first paint).
      // 2) Ads bootstrap waits inside for entitlement before UMP/ad requests.
      if (!widget.skipSubscriptionBootstrap) {
        ref.read(subscriptionControllerProvider);
      }
      if (!widget.skipAdBootstrap) {
        ref.read(adBootstrapProvider);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !widget.skipSubscriptionBootstrap) {
      ref.read(subscriptionControllerProvider.notifier).onAppResumed();
    }
  }

  Future<void> _runLostDataRecovery() async {
    if (widget.skipLostDataRecovery || _recoveryStarted || !mounted) return;
    _recoveryStarted = true;

    final recovered = await ref
        .read(imageSelectionProvider.notifier)
        .recoverLostData();
    if (!mounted || !recovered) return;

    final location = _router.state.uri.toString();
    if (location != AppRoutes.preview) {
      _router.go(AppRoutes.preview);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeControllerProvider);

    // Keep Home ad inventory in sync with Pro entitlement changes.
    ref.listen<ProEntitlementStatus>(subscriptionControllerProvider,
        (previous, next) {
      if (next == ProEntitlementStatus.active) {
        ref.read(nativeAdServiceProvider).dispose();
        ref.invalidate(adBootstrapProvider);
      } else if (previous == ProEntitlementStatus.active &&
          next != ProEntitlementStatus.active) {
        ref.read(nativeAdServiceProvider).resetForReload();
        ref.invalidate(adBootstrapProvider);
      }
    });

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}

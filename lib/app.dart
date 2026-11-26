import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/theme_controller.dart';
import 'services/image/image_selection_provider.dart';

/// Root SnapText application widget.
class SnapTextApp extends ConsumerStatefulWidget {
  const SnapTextApp({
    super.key,
    this.router,
    this.skipLostDataRecovery = false,
  });

  /// Optional router override for tests.
  final GoRouter? router;

  /// Tests can skip Android lost-data recovery.
  final bool skipLostDataRecovery;

  @override
  ConsumerState<SnapTextApp> createState() => _SnapTextAppState();
}

class _SnapTextAppState extends ConsumerState<SnapTextApp> {
  late final GoRouter _router;
  bool _recoveryStarted = false;

  @override
  void initState() {
    super.initState();
    _router = widget.router ?? createAppRouter();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runLostDataRecovery();
    });
  }

  Future<void> _runLostDataRecovery() async {
    if (widget.skipLostDataRecovery || _recoveryStarted || !mounted) return;
    _recoveryStarted = true;

    final recovered = await ref
        .read(imageSelectionProvider.notifier)
        .recoverLostData();
    if (!mounted || !recovered) return;

    // Navigate only after router + state are ready; avoid duplicates via
    // replaceExisting save path inside the controller.
    final location = _router.state.uri.toString();
    if (location != AppRoutes.preview) {
      _router.go(AppRoutes.preview);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeControllerProvider);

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

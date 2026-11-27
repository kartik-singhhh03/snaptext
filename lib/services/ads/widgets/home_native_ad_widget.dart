import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../ad_providers.dart';

/// Compact Home feed native ad. Hidden when load fails or ads are gated off.
class HomeNativeAdWidget extends ConsumerStatefulWidget {
  const HomeNativeAdWidget({super.key});

  /// Official small native template height (approx).
  static const double templateHeight = 96;

  @override
  ConsumerState<HomeNativeAdWidget> createState() => _HomeNativeAdWidgetState();
}

class _HomeNativeAdWidgetState extends ConsumerState<HomeNativeAdWidget> {
  NativeAd? _ad;
  bool _failed = false;
  bool _started = false;

  @override
  void dispose() {
    _ad = null;
    super.dispose();
  }

  Future<void> _tryLoad() async {
    if (_started || _failed) return;
    final placementOn = ref.read(homeAdPlacementEnabledProvider);
    if (!placementOn) return;

    final bootstrap = await ref.read(adBootstrapProvider.future);
    if (!mounted || !bootstrap.mayLoadAds) {
      if (mounted) setState(() => _failed = true);
      return;
    }

    _started = true;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final service = ref.read(nativeAdServiceProvider);
    final ad = await service.loadHomeNativeAd(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      primaryTextColor:
          isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
      secondaryTextColor:
          isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
      onLoaded: () {
        if (mounted) setState(() => _ad = service.ad);
      },
      onFailed: (_) {
        if (mounted) {
          setState(() {
            _ad = null;
            _failed = true;
          });
        }
      },
    );

    if (!mounted) return;
    if (ad != null) {
      setState(() => _ad = ad);
    } else if (!_failed) {
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final placementOn = ref.watch(homeAdPlacementEnabledProvider);
    if (!placementOn) return const SizedBox.shrink();

    final bootstrapAsync = ref.watch(adBootstrapProvider);
    return bootstrapAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (state) {
        if (!state.mayLoadAds || _failed) return const SizedBox.shrink();

        if (_ad == null && !_started) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _tryLoad();
          });
          return const SizedBox.shrink();
        }

        if (_ad == null) return const SizedBox.shrink();

        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        return Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sponsored',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(AppRadii.md12),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.md12),
                  child: SizedBox(
                    height: HomeNativeAdWidget.templateHeight,
                    width: double.infinity,
                    child: AdWidget(ad: _ad!),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

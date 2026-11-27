import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../services/subscription/subscription_models.dart';
import '../../../services/subscription/subscription_providers.dart';
import '../../../shared/widgets/snap_text_logo.dart';
import '../../../shared/widgets/snap_text_wordmark.dart';

/// SnapText Pro paywall — Quiet Paper Studio, store-localized prices only.
class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  SubscriptionPlanKind _selected = SubscriptionPlanKind.annual;
  bool _busy = false;

  Future<void> _openUrl(String url) async {
    if (url.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A public policy URL is not configured yet. See release docs.',
          ),
        ),
      );
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _purchase(PaywallPackageView package) async {
    if (_busy) return;
    setState(() => _busy = true);
    final outcome =
        await ref.read(subscriptionControllerProvider.notifier).purchase(package);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (outcome.kind) {
      case PurchaseOutcomeKind.cancelled:
        return;
      case PurchaseOutcomeKind.pending:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Payment is pending. Pro unlocks after Google Play confirms.',
            ),
          ),
        );
      case PurchaseOutcomeKind.success:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('SnapText Pro is active. Ads removed.')),
        );
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.home);
        }
      case PurchaseOutcomeKind.alreadyOwned:
        await ref.read(subscriptionControllerProvider.notifier).refresh();
        if (!mounted) return;
        if (ref.read(isProActiveProvider)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('SnapText Pro restored on this account.')),
          );
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.home);
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                outcome.message ??
                    'This Google Play account already owns a related product.',
              ),
            ),
          );
        }
      case PurchaseOutcomeKind.notConfigured:
      case PurchaseOutcomeKind.productUnavailable:
      case PurchaseOutcomeKind.networkError:
      case PurchaseOutcomeKind.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(outcome.message ?? 'Could not complete purchase.'),
          ),
        );
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    setState(() => _busy = true);
    final outcome =
        await ref.read(subscriptionControllerProvider.notifier).restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (outcome.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(outcome.message ?? 'Restore failed.')),
      );
      return;
    }
    if (outcome.proActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('SnapText Pro restored. Ads removed.')),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.home);
      }
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          outcome.message ??
              'No SnapText Pro subscription found for this Google Play account.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final proActive = ref.watch(isProActiveProvider);
    final status = ref.watch(subscriptionControllerProvider);
    final offeringAsync = ref.watch(subscriptionOfferingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SnapText Pro'),
        leading: Semantics(
          button: true,
          label: 'Close',
          child: IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.home);
              }
            },
          ),
        ),
      ),
      body: SafeArea(
        child: offeringAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _UnavailableBody(
            message: 'Could not load subscription options.\n$e',
            onRetry: () => ref.invalidate(subscriptionOfferingProvider),
            onRestore: _restore,
            onManage: () => ref
                .read(subscriptionControllerProvider.notifier)
                .openManageSubscriptions(),
            onPrivacy: () => _openUrl(AppConstants.privacyPolicyUrl),
            onTerms: () => _openUrl(AppConstants.termsOfUseUrl),
          ),
          data: (offering) {
            if (proActive) {
              return _ActiveProBody(
                onManage: () => ref
                    .read(subscriptionControllerProvider.notifier)
                    .openManageSubscriptions(),
                onClose: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.home);
                  }
                },
              );
            }

            if (status == ProEntitlementStatus.notConfigured ||
                offering == null ||
                !offering.hasAnyPackage) {
              return _UnavailableBody(
                message: status == ProEntitlementStatus.notConfigured
                    ? 'Subscriptions are not configured in this build. '
                        'Free scanning and OCR remain available.'
                    : 'Subscription products are unavailable right now. '
                        'Free scanning and OCR remain available.',
                onRetry: () => ref.invalidate(subscriptionOfferingProvider),
                onRestore: _restore,
                onManage: () => ref
                    .read(subscriptionControllerProvider.notifier)
                    .openManageSubscriptions(),
                onPrivacy: () => _openUrl(AppConstants.privacyPolicyUrl),
                onTerms: () => _openUrl(AppConstants.termsOfUseUrl),
              );
            }

            final monthly = offering.monthly;
            final annual = offering.annual;
            var effective = _selected;
            if (effective == SubscriptionPlanKind.annual && annual == null) {
              effective = SubscriptionPlanKind.monthly;
            }
            if (effective == SubscriptionPlanKind.monthly && monthly == null) {
              effective = SubscriptionPlanKind.annual;
            }
            final selectedPackage = effective == SubscriptionPlanKind.annual
                ? annual
                : monthly;
            final savings =
                annualSavingsLabel(monthly: monthly, annual: annual);

            return ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                const Row(
                  children: [
                    SnapTextLogo(size: 40),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(child: SnapTextWordmark()),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'A more focused SnapText experience.',
                  style: AppTypography.editorialAccent(
                    brightness: theme.brightness,
                    fontSize: 26,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Keep scanning, verifying, and managing documents without '
                  'Home-screen advertisements. Basic scanning, OCR, editing, '
                  'history, and standard exports stay free.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const _BenefitRow(
                  icon: Icons.block,
                  title: 'Ad-free Home',
                  subtitle:
                      'No sponsored placement while your Pro subscription is active.',
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Choose a plan', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                if (annual != null)
                  _PlanTile(
                    selected: effective == SubscriptionPlanKind.annual,
                    title: 'Annual',
                    priceLine: '${annual.priceString} / year',
                    detail: annual.pricePerMonthString != null
                        ? '${annual.pricePerMonthString} / month equivalent'
                        : 'Billed once per year',
                    badge: savings,
                    onTap: _busy
                        ? null
                        : () => setState(
                              () => _selected = SubscriptionPlanKind.annual,
                            ),
                  ),
                if (annual != null && monthly != null)
                  const SizedBox(height: AppSpacing.sm),
                if (monthly != null)
                  _PlanTile(
                    selected: effective == SubscriptionPlanKind.monthly,
                    title: 'Monthly',
                    priceLine: '${monthly.priceString} / month',
                    detail: 'Billed every month',
                    onTap: _busy
                        ? null
                        : () => setState(
                              () => _selected = SubscriptionPlanKind.monthly,
                            ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                if (selectedPackage != null) ...[
                  Text(
                    'You will be charged ${selectedPackage.priceString} '
                    'for the ${effective == SubscriptionPlanKind.annual ? 'annual' : 'monthly'} '
                    'SnapText Pro subscription. It renews automatically until you cancel '
                    'in Google Play. Cancel anytime; access continues until the end of '
                    'the current billing period. SnapText remains usable without a '
                    'subscription.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () => _purchase(selectedPackage),
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            'Subscribe · ${selectedPackage.priceString}',
                          ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: _busy ? null : _restore,
                  child: const Text('Restore purchases'),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => ref
                          .read(subscriptionControllerProvider.notifier)
                          .openManageSubscriptions(),
                  child: const Text('Manage subscription'),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Prices are set by Google Play for your account and region. '
                  'The amount shown above is the store price for your account. '
                  'Subscriptions renew automatically until cancelled. Manage or cancel in Google Play.',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => _openUrl(AppConstants.termsOfUseUrl),
                      child: const Text('Terms'),
                    ),
                    Text('·', style: theme.textTheme.bodySmall),
                    TextButton(
                      onPressed: () => _openUrl(AppConstants.privacyPolicyUrl),
                      child: const Text('Privacy'),
                    ),
                  ],
                ),
                SizedBox(height: isDark ? AppSpacing.lg : AppSpacing.md),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accent),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleSmall),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.selected,
    required this.title,
    required this.priceLine,
    required this.detail,
    this.badge,
    this.onTap,
  });

  final bool selected;
  final String title;
  final String priceLine;
  final String detail;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md12),
        child: AnimatedContainer(
          duration: AppMotion.fast,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md12),
            color: selected
                ? (isDark ? AppColors.darkSurfaceAlt : AppColors.accentMuted)
                : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
            border: Border.all(
              color: selected
                  ? AppColors.accent
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: selected
                    ? AppColors.accent
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    Text(priceLine, style: theme.textTheme.bodyLarge),
                    Text(
                      detail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        badge!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveProBody extends StatelessWidget {
  const _ActiveProBody({
    required this.onManage,
    required this.onClose,
  });

  final VoidCallback onManage;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('SnapText Pro is active', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Home-screen advertisements stay off while this subscription renews. '
            'Cancel anytime in Google Play — access continues through the paid period.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            onPressed: onManage,
            child: const Text('Manage subscription'),
          ),
          TextButton(onPressed: onClose, child: const Text('Done')),
        ],
      ),
    );
  }
}

class _UnavailableBody extends StatelessWidget {
  const _UnavailableBody({
    required this.message,
    required this.onRetry,
    required this.onRestore,
    required this.onManage,
    required this.onPrivacy,
    required this.onTerms,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onRestore;
  final VoidCallback onManage;
  final VoidCallback onPrivacy;
  final VoidCallback onTerms;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('SnapText Pro', style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(message, style: theme.textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        TextButton(onPressed: onRestore, child: const Text('Restore purchases')),
        TextButton(
          onPressed: onManage,
          child: const Text('Manage subscription'),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(onPressed: onTerms, child: const Text('Terms')),
            TextButton(onPressed: onPrivacy, child: const Text('Privacy')),
          ],
        ),
      ],
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';

/// Premium presentation only — no purchases or fake success states.
class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  static const _benefits = [
    (Icons.block, 'Ad-free experience'),
    (Icons.layers_outlined, 'Batch OCR'),
    (Icons.history_rounded, 'Extended scan history'),
    (Icons.file_present_outlined, 'Advanced export features'),
  ];

  void _showBillingPlaceholder(BuildContext context, String action) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$action is not active yet. Billing arrives in a later phase.',
        ),
      ),
    );
  }

  void _showLinkPlaceholder(BuildContext context, String label) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$label link placeholder.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Premium'),
        leading: Semantics(
          button: true,
          label: 'Go back',
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                color: theme.brightness == Brightness.dark
                    ? AppColors.darkSurfaceAlt
                    : const Color(0xFFF7F3E8),
                border: Border.all(
                  color: AppColors.premiumGold.withValues(alpha: 0.5),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.premiumGold.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        size: 40,
                        color: AppColors.premiumGold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'SnapText Premium Lifetime',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Unlock the planned Pro toolkit when billing is integrated.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ..._benefits.map(
                (benefit) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Icon(benefit.$1, color: theme.colorScheme.secondary),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            benefit.$2,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        Icon(
                          Icons.check_circle_outline,
                          color: theme.colorScheme.secondary,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  children: [
                    Text(
                      'Price placeholder',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '— — —',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.premiumGold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'The actual price will come from Google Play or the App Store after billing integration.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                expanded: true,
                icon: Icons.upgrade_rounded,
                label: 'Upgrade',
                onPressed: () => _showBillingPlaceholder(context, 'Upgrade'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                expanded: true,
                variant: AppButtonVariant.outline,
                icon: Icons.restore_rounded,
                label: 'Restore purchase',
                onPressed: () =>
                    _showBillingPlaceholder(context, 'Restore purchase'),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () =>
                        _showLinkPlaceholder(context, 'Terms of Service'),
                    child: const Text('Terms'),
                  ),
                  Text('·', style: theme.textTheme.bodySmall),
                  TextButton(
                    onPressed: () =>
                        _showLinkPlaceholder(context, 'Privacy Policy'),
                    child: const Text('Privacy'),
                  ),
                ],
              ),
              Text(
                'Purchases are not processed in this phase. Premium is not activated.',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

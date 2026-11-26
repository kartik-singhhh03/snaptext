import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../services/image/image_selection_provider.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/empty_state.dart';
import 'widgets/action_tile.dart';
import 'widgets/premium_promo_card.dart';

/// Primary landing screen for SnapText.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _handleSelection(
    BuildContext context,
    WidgetRef ref, {
    required Future<bool> Function() action,
  }) async {
    final notifier = ref.read(imageSelectionProvider.notifier);
    if (ref.read(imageSelectionProvider).isBusy) return;

    final ok = await action();
    if (!context.mounted) return;

    final state = ref.read(imageSelectionProvider);
    if (ok) {
      context.push(AppRoutes.preview);
      return;
    }

    if (state.status == ImageSelectionStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.errorMessage ?? 'Unable to select an image.'),
        ),
      );
      await notifier.clearError();
    }
    // Cancellation: stay on Home quietly.
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final busy = ref.watch(imageSelectionProvider.select((s) => s.isBusy));

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: AppHeader(
                      showLogo: true,
                      title: AppConstants.appName,
                      subtitle: AppConstants.greeting,
                      trailing: Semantics(
                        button: true,
                        label: 'Open settings',
                        child: IconButton(
                          tooltip: 'Settings',
                          onPressed: () => context.go(AppRoutes.settings),
                          icon: const Icon(Icons.settings_outlined),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          AppConstants.tagline,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.secondary,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ActionTile(
                          emphasized: true,
                          title: 'Scan Document',
                          subtitle: 'Extract text from printed documents.',
                          icon: Icons.photo_camera_outlined,
                          onTap: busy
                              ? () {}
                              : () => _handleSelection(
                                  context,
                                  ref,
                                  action: () => ref
                                      .read(imageSelectionProvider.notifier)
                                      .captureFromCamera(),
                                ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ActionTile(
                          title: 'Import Image',
                          subtitle: 'Choose an image from your device.',
                          icon: Icons.photo_library_outlined,
                          onTap: busy
                              ? () {}
                              : () => _handleSelection(
                                  context,
                                  ref,
                                  action: () => ref
                                      .read(imageSelectionProvider.notifier)
                                      .importMultipleImages(),
                                ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Recent scans',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.go(AppRoutes.history),
                              child: const Text('View all'),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        EmptyState(
                          icon: Icons.folder_open_outlined,
                          title: 'No scans yet',
                          message: 'Your scans will appear here.',
                          actionLabel: 'Scan a document',
                          onAction: busy
                              ? null
                              : () => context.push(AppRoutes.scanner),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const PremiumPromoCard(),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (busy)
              const ColoredBox(
                color: Color(0x66000000),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../services/ads/widgets/home_native_ad_widget.dart';
import '../../../services/documents/models/saved_document.dart';
import '../../../services/documents/providers/document_providers.dart';
import '../../../services/image/image_selection_provider.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/snap_text_logo.dart';
import '../../../shared/widgets/snap_text_wordmark.dart';
import 'widgets/action_tile.dart';
import 'widgets/premium_promo_card.dart';

/// Primary landing screen — Phase 5E editorial composition.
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final busy = ref.watch(imageSelectionProvider.select((s) => s.isBusy));
    final docsAsync = ref.watch(documentListProvider);
    final isDark = theme.brightness == Brightness.dark;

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
                    AppSpacing.sm,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        const SnapTextLogo(size: 36),
                        const SizedBox(width: AppSpacing.sm),
                        const Expanded(child: SnapTextWordmark()),
                        Semantics(
                          button: true,
                          label: 'Open settings',
                          child: IconButton(
                            tooltip: 'Settings',
                            onPressed: () => context.go(AppRoutes.settings),
                            icon: const Icon(Icons.settings_outlined),
                          ),
                        ),
                      ],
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
                          'Documents',
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text.rich(
                          TextSpan(
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            children: [
                              const TextSpan(text: 'Pages '),
                              TextSpan(
                                text: AppConstants.editorialAccent,
                                style: AppTypography.editorialAccent(
                                  brightness: theme.brightness,
                                  fontSize: 18,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          AppConstants.greeting,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ActionTile(
                          emphasized: true,
                          title: 'Scan Document',
                          subtitle:
                              'Document scan when available, otherwise system camera.',
                          icon: Icons.photo_camera_outlined,
                          onTap: busy
                              ? () {}
                              : () => _handleSelection(
                                  context,
                                  ref,
                                  action: () => ref
                                      .read(imageSelectionProvider.notifier)
                                      .captureDocumentScan(),
                                ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ActionTile(
                          title: 'Import Image',
                          subtitle: 'Choose photos from your gallery.',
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
                                'Recent documents',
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
                        docsAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.lg,
                            ),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                          error: (_, _) => EmptyState(
                            icon: Icons.error_outline,
                            title: 'Could not load recent scans',
                            message: 'Open History to browse saved documents.',
                            actionLabel: 'Open History',
                            onAction: () => context.go(AppRoutes.history),
                          ),
                          data: (docs) {
                            if (docs.isEmpty) {
                              // Primary Scan action is already above — no duplicate CTA.
                              return const EmptyState(
                                icon: Icons.folder_open_outlined,
                                title: 'No scans yet',
                                message:
                                    'Saved documents from Scan or Import appear here.',
                              );
                            }
                            final recent =
                                docs.take(5).toList(growable: false);
                            return DecoratedBox(
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.lg),
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder,
                                ),
                              ),
                              child: Column(
                                children: [
                                  for (var i = 0; i < recent.length; i++) ...[
                                    if (i > 0)
                                      Divider(
                                        height: 1,
                                        color: isDark
                                            ? AppColors.darkBorder
                                            : AppColors.lightBorder,
                                      ),
                                    _RecentDocumentTile(document: recent[i]),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                        // After recent documents / empty state — not next to Scan/Import.
                        const HomeNativeAdWidget(),
                        const SizedBox(height: AppSpacing.lg),
                        const PremiumPromoCard(),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (busy)
              ColoredBox(
                color: Colors.black.withValues(alpha: 0.28),
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecentDocumentTile extends StatelessWidget {
  const _RecentDocumentTile({required this.document});

  final SavedDocument document;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stamp = DateFormat.yMMMd().add_jm().format(document.updatedAt);
    return ListTile(
      leading: Icon(
        Icons.description_outlined,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(
        document.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: Text(
        '$stamp · ${document.pageCount} page${document.pageCount == 1 ? '' : 's'}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () => context.push(AppRoutes.documentPath(document.id)),
      minVerticalPadding: AppSpacing.sm,
    );
  }
}
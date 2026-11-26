import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/theme_controller.dart';
import '../../../services/image/image_selection_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';

/// Scanner screen with working camera/gallery actions (OCR in Phase 3).
class ScannerScreen extends ConsumerWidget {
  const ScannerScreen({super.key});

  Future<void> _handleSelection(
    BuildContext context,
    WidgetRef ref, {
    required Future<bool> Function() action,
  }) async {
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
      await ref.read(imageSelectionProvider.notifier).clearError();
      return;
    }

    // Cancellation: return gracefully to Home.
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final language = ref.watch(ocrLanguageProvider);
    final busy = ref.watch(imageSelectionProvider.select((s) => s.isBusy));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner'),
        leading: Semantics(
          button: true,
          label: 'Go back',
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: busy
                ? null
                : () {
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
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(
                    color: theme.colorScheme.primaryContainer.withValues(
                      alpha: 0.45,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(AppRadii.xl),
                            border: Border.all(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                          child: Icon(
                            Icons.document_scanner_outlined,
                            size: 56,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Scan your document',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Capture with the camera or import from your gallery. '
                          'Text extraction arrives in the next phase.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('OCR language', style: theme.textTheme.titleSmall),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Language selection UI only — OCR engines are not installed yet.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<String>(
                          // ignore: deprecated_member_use
                          value: language,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.translate_outlined),
                          ),
                          items: AppConstants.ocrLanguages
                              .map(
                                (lang) => DropdownMenuItem(
                                  value: lang,
                                  child: Text(lang),
                                ),
                              )
                              .toList(),
                          onChanged: busy
                              ? null
                              : (value) {
                                  if (value != null) {
                                    ref
                                        .read(ocrLanguageProvider.notifier)
                                        .setLanguage(value);
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    expanded: true,
                    icon: Icons.photo_camera_outlined,
                    label: 'Take Photo',
                    onPressed: busy
                        ? null
                        : () => _handleSelection(
                            context,
                            ref,
                            action: () => ref
                                .read(imageSelectionProvider.notifier)
                                .captureFromCamera(),
                          ),
                    semanticLabel: 'Take photo with camera',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    expanded: true,
                    variant: AppButtonVariant.outline,
                    icon: Icons.photo_library_outlined,
                    label: 'Select From Gallery',
                    onPressed: busy
                        ? null
                        : () => _handleSelection(
                            context,
                            ref,
                            action: () => ref
                                .read(imageSelectionProvider.notifier)
                                .importSingleImage(),
                          ),
                    semanticLabel: 'Select a single image from gallery',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    expanded: true,
                    variant: AppButtonVariant.outline,
                    icon: Icons.collections_outlined,
                    label: 'Select Multiple Images',
                    onPressed: busy
                        ? null
                        : () => _handleSelection(
                            context,
                            ref,
                            action: () => ref
                                .read(imageSelectionProvider.notifier)
                                .importMultipleImages(),
                          ),
                    semanticLabel: 'Select multiple images from gallery',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.accentMuted.withValues(
                        alpha: theme.brightness == Brightness.dark ? 0.15 : 1,
                      ),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: theme.colorScheme.secondary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Images are saved privately on this device. '
                            'OCR text extraction is not enabled in this phase.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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

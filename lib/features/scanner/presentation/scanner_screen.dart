import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/theme_controller.dart';
import '../../../services/image/image_selection_provider.dart';
import '../../../services/ocr/ocr_script.dart';
import '../../../services/ocr/ocr_service_provider.dart';
import '../../../shared/widgets/app_button.dart';

/// Scanner — capture-focused layout (camera via system picker; no fake live preview).
class ScannerScreen extends ConsumerWidget {
  const ScannerScreen({super.key});

  OcrScript _scriptForLanguage(String language) {
    switch (language) {
      case 'Hindi':
        return OcrScript.devanagari;
      case 'English':
        return OcrScript.latin;
      default:
        return OcrScript.auto;
    }
  }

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
    final resolvedLanguage = AppConstants.ocrLanguages.contains(language)
        ? language
        : AppConstants.ocrLanguages.first;
    final isDark = theme.brightness == Brightness.dark;
    final media = MediaQuery.sizeOf(context);
    final stageHeight = (media.height * 0.34).clamp(160.0, 280.0);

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
            ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              children: [
                SizedBox(
                  height: stageHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurface
                          : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.document_scanner_outlined,
                                  size: 40,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'Capture or import',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.headlineSmall,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Opens the system camera or gallery picker. '
                                  'There is no in-app live preview. OCR stays offline.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('OCR mode', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: resolvedLanguage,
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
                          if (value == null) return;
                          ref
                              .read(ocrLanguageProvider.notifier)
                              .setLanguage(value);
                          ref
                              .read(ocrSessionProvider.notifier)
                              .setScript(_scriptForLanguage(value));
                        },
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  expanded: true,
                  icon: Icons.document_scanner_outlined,
                  label: 'Scan Document',
                  onPressed: busy
                      ? null
                      : () => _handleSelection(
                          context,
                          ref,
                          action: () => ref
                              .read(imageSelectionProvider.notifier)
                              .captureDocumentScan(),
                        ),
                  semanticLabel: 'Scan document with edge detection when available',
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  expanded: true,
                  variant: AppButtonVariant.outline,
                  icon: Icons.photo_camera_outlined,
                  label: 'System Camera',
                  onPressed: busy
                      ? null
                      : () => _handleSelection(
                          context,
                          ref,
                          action: () => ref
                              .read(imageSelectionProvider.notifier)
                              .captureFromCamera(),
                        ),
                  semanticLabel: 'Take photo with system camera',
                ),
                const SizedBox(height: AppSpacing.sm),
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
                const SizedBox(height: AppSpacing.sm),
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
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Images and recognition stay on this device. SnapText does not upload scans for OCR.',
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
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
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../services/image/image_selection_provider.dart';
import '../../../services/image/selected_image.dart';
import '../../../services/ocr/ocr_script.dart';
import '../../../services/ocr/ocr_service_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';

/// Preview workflow: review images, pick OCR script, extract text.
class ImagePreviewScreen extends ConsumerWidget {
  const ImagePreviewScreen({super.key});

  Future<void> _runAction(
    BuildContext context,
    WidgetRef ref,
    Future<bool> Function() action,
  ) async {
    final ok = await action();
    if (!context.mounted) return;
    final state = ref.read(imageSelectionProvider);
    if (!ok && state.status == ImageSelectionStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage ?? 'Something went wrong.')),
      );
    }
  }

  Future<void> _extractText(BuildContext context, WidgetRef ref) async {
    final ocr = ref.read(ocrSessionProvider);
    if (ocr.isProcessing) return;

    await ref.read(ocrSessionProvider.notifier).extractText();
    if (!context.mounted) return;

    final next = ref.read(ocrSessionProvider);
    if (next.status == OcrStatus.success ||
        next.status == OcrStatus.partialSuccess ||
        next.status == OcrStatus.noTextFound) {
      context.push(AppRoutes.editor);
      return;
    }

    if (next.status == OcrStatus.error || next.status == OcrStatus.cancelled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(next.errorMessage ?? 'Text recognition failed.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(imageSelectionProvider);
    final ocr = ref.watch(ocrSessionProvider);
    final theme = Theme.of(context);
    final busy = state.isBusy || ocr.isProcessing;
    final active = state.activeImage;
    final scriptsAsync = ref.watch(supportedOcrScriptsProvider);
    final selectableScripts = scriptsAsync.when(
      data: (scripts) => scripts.isEmpty ? const [OcrScript.latin] : scripts,
      loading: () => const [OcrScript.latin],
      error: (_, _) => const [OcrScript.latin],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.hasImages ? '${state.images.length} selected' : 'Image preview',
        ),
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
        actions: [
          if (state.hasImages)
            IconButton(
              tooltip: 'Clear selection',
              onPressed: busy
                  ? null
                  : () async {
                      await ref
                          .read(imageSelectionProvider.notifier)
                          .clearSelection();
                      ref.read(ocrSessionProvider.notifier).reset();
                    },
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: state.isBusy
            ? const Center(child: CircularProgressIndicator())
            : !state.hasImages
            ? EmptyState(
                icon: Icons.image_not_supported_outlined,
                title: 'No images selected',
                message:
                    'Capture a document or import images to preview them here.',
                actionLabel: 'Open scanner',
                onAction: () => context.go(AppRoutes.scanner),
              )
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (active != null) _PrimaryPreview(image: active),
                          if (state.images.length > 1) ...[
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              'All images',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _ThumbnailGrid(
                              images: state.images,
                              activeId: state.activeImageId,
                              onSelect: busy
                                  ? (_) {}
                                  : (id) => ref
                                        .read(imageSelectionProvider.notifier)
                                        .setActiveImage(id),
                              onRemove: busy
                                  ? (_) {}
                                  : (id) => ref
                                        .read(imageSelectionProvider.notifier)
                                        .removeImage(id),
                            ),
                          ] else if (active != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            AppCard(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          active.fileName,
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        Text(
                                          active.formattedSize,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove image',
                                    onPressed: busy
                                        ? null
                                        : () => ref
                                              .read(
                                                imageSelectionProvider.notifier,
                                              )
                                              .removeImage(active.id),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Recognition script',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              for (final script in selectableScripts)
                                ChoiceChip(
                                  label: Text(script.label),
                                  selected: ocr.script == script,
                                  onSelected: busy
                                      ? null
                                      : (selected) {
                                          if (selected) {
                                            ref
                                                .read(
                                                  ocrSessionProvider.notifier,
                                                )
                                                .setScript(script);
                                          }
                                        },
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            ocr.script.description,
                            style: theme.textTheme.bodySmall,
                          ),
                          if (ocr.isProcessing) ...[
                            const SizedBox(height: AppSpacing.lg),
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const LinearProgressIndicator(),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    ocr.totalCount > 1
                                        ? 'Extracting text… image ${ocr.currentIndex} of ${ocr.totalCount}'
                                        : 'Extracting text…',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                  Text(
                                    'Completed ${ocr.completedCount} of ${ocr.totalCount}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton(
                                      onPressed: () => ref
                                          .read(ocrSessionProvider.notifier)
                                          .cancel(),
                                      child: const Text('Cancel'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                variant: AppButtonVariant.outline,
                                icon: Icons.photo_camera_outlined,
                                label: 'Retake',
                                onPressed: busy
                                    ? null
                                    : () => _runAction(
                                        context,
                                        ref,
                                        () => ref
                                            .read(
                                              imageSelectionProvider.notifier,
                                            )
                                            .captureFromCamera(),
                                      ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: AppButton(
                                variant: AppButtonVariant.outline,
                                icon: Icons.add_photo_alternate_outlined,
                                label: 'Add more',
                                onPressed: busy
                                    ? null
                                    : () => _runAction(
                                        context,
                                        ref,
                                        () => ref
                                            .read(
                                              imageSelectionProvider.notifier,
                                            )
                                            .importMultipleImages(append: true),
                                      ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          expanded: true,
                          icon: Icons.document_scanner_outlined,
                          label: ocr.isProcessing
                              ? 'Extracting…'
                              : 'Extract Text',
                          onPressed: busy
                              ? null
                              : () => _extractText(context, ref),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          expanded: true,
                          variant: AppButtonVariant.outline,
                          icon: Icons.edit_note_outlined,
                          label: 'Open editor',
                          onPressed: busy
                              ? null
                              : () => context.push(AppRoutes.editor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _PrimaryPreview extends StatelessWidget {
  const _PrimaryPreview({required this.image});

  final SelectedImage image;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final file = File(image.filePath);
    final exists = file.existsSync();

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadii.lg),
            ),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: exists
                  ? Image.file(
                      file,
                      fit: BoxFit.contain,
                      cacheWidth: 1200,
                      errorBuilder: (context, error, stackTrace) {
                        return _MissingImagePlaceholder(
                          message: 'Could not decode this image.',
                        );
                      },
                    )
                  : const _MissingImagePlaceholder(
                      message: 'Image file is missing from storage.',
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(image.fileName, style: theme.textTheme.titleSmall),
                      Text(
                        image.formattedSize,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (!exists)
                  Icon(
                    Icons.warning_amber_rounded,
                    color: theme.colorScheme.error,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThumbnailGrid extends StatelessWidget {
  const _ThumbnailGrid({
    required this.images,
    required this.activeId,
    required this.onSelect,
    required this.onRemove,
  });

  final List<SelectedImage> images;
  final String? activeId;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 4 : 3;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: images.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
          ),
          itemBuilder: (context, index) {
            final image = images[index];
            final selected = image.id == activeId;
            final file = File(image.filePath);
            final exists = file.existsSync();

            return Semantics(
              button: true,
              selected: selected,
              label: '${image.fileName}, ${image.formattedSize}',
              child: Material(
                color: Theme.of(context).cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  side: BorderSide(
                    color: selected
                        ? Theme.of(context).colorScheme.secondary
                        : Theme.of(context).colorScheme.outline,
                    width: selected ? 2 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelect(image.id),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      exists
                          ? Image.file(
                              file,
                              fit: BoxFit.cover,
                              cacheWidth: 320,
                              errorBuilder: (context, error, stackTrace) {
                                return const ColoredBox(
                                  color: Color(0xFFE8EEF5),
                                  child: Icon(Icons.broken_image_outlined),
                                );
                              },
                            )
                          : const ColoredBox(
                              color: Color(0xFFE8EEF5),
                              child: Icon(Icons.image_not_supported_outlined),
                            ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Remove image',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => onRemove(image.id),
                          icon: const Icon(Icons.close, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MissingImagePlaceholder extends StatelessWidget {
  const _MissingImagePlaceholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.image_not_supported_outlined,
                size: 40,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

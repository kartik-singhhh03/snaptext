import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../services/ocr/ocr_result.dart';
import '../../../services/ocr/ocr_service_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';

/// Editable OCR results with clipboard actions and batch navigation.
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  ProviderSubscription<OcrSessionState>? _ocrSub;
  bool _syncingFromProvider = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: 'Untitled document');
    _bodyController = TextEditingController();

    _ocrSub = ref.listenManual<OcrSessionState>(ocrSessionProvider, (
      previous,
      next,
    ) {
      _syncBodyIfNeeded(previous, next);
    });

    // Initial sync after first frame so we don't fight rebuilds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final session = ref.read(ocrSessionProvider);
      _applyBodyText(session.displayText, force: true);
    });
  }

  void _syncBodyIfNeeded(OcrSessionState? previous, OcrSessionState next) {
    if (previous == null) {
      _applyBodyText(next.displayText, force: true);
      return;
    }

    final switchedResult =
        previous.activeResultIndex != next.activeResultIndex ||
        previous.viewAggregated != next.viewAggregated ||
        previous.results != next.results;

    if (switchedResult) {
      _applyBodyText(next.displayText, force: true);
    }
  }

  void _applyBodyText(String text, {required bool force}) {
    if (!force && _bodyController.text == text) return;
    _syncingFromProvider = true;
    _bodyController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _syncingFromProvider = false;
  }

  @override
  void dispose() {
    _ocrSub?.close();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  int _wordCount(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }

  Future<void> _copyAll() async {
    final text = _bodyController.text;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
  }

  void _selectAll() {
    _bodyController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _bodyController.text.length,
    );
  }

  void _clearText() {
    _bodyController.clear();
    ref.read(ocrSessionProvider.notifier).clearDisplayedText();
  }

  void _showExportPlaceholder(String action) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$action will be available in a later update.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = ref.watch(ocrSessionProvider);
    final active = session.activeResult;
    final bodyText = _bodyController.text;
    final chars = bodyText.characters.length;
    final words = _wordCount(bodyText);
    final timestamp = active == null
        ? null
        : DateFormat.yMMMd().add_jm().format(active.processedAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editor'),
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
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StatusBanner(session: session),
                    if (session.hasResults) ...[
                      const SizedBox(height: AppSpacing.md),
                      _ResultSwitcher(
                        session: session,
                        onSelect: (index) => ref
                            .read(ocrSessionProvider.notifier)
                            .selectResult(index),
                        onToggleAggregated: (value) => ref
                            .read(ocrSessionProvider.notifier)
                            .setViewAggregated(value),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (!session.viewAggregated && active != null)
                        _SourceMeta(
                          result: active,
                          timestampLabel: timestamp ?? '',
                        ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    TextField(
                      controller: _titleController,
                      style: theme.textTheme.titleLarge,
                      decoration: const InputDecoration(
                        labelText: 'Document title',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _bodyController,
                      minLines: 10,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textAlignVertical: TextAlignVertical.top,
                      onChanged: (value) {
                        if (_syncingFromProvider) return;
                        ref
                            .read(ocrSessionProvider.notifier)
                            .updateDisplayedText(value);
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: session.hasResults ? 'Edit recognized text…' : 'No extracted text yet. Run Extract Text from the preview screen.',
                        alignLabelWithHint: true,
                        fillColor: theme.cardColor,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '$chars characters · $words words',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        AppButton(
                          variant: AppButtonVariant.outline,
                          icon: Icons.copy_outlined,
                          label: 'Copy all',
                          onPressed: _copyAll,
                        ),
                        AppButton(
                          variant: AppButtonVariant.outline,
                          icon: Icons.select_all,
                          label: 'Select all',
                          onPressed: _selectAll,
                        ),
                        AppButton(
                          variant: AppButtonVariant.outline,
                          icon: Icons.clear_all,
                          label: 'Clear',
                          onPressed: _clearText,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    AppButton(
                      variant: AppButtonVariant.outline,
                      icon: Icons.description_outlined,
                      label: 'Export TXT',
                      onPressed: () => _showExportPlaceholder('Export TXT'),
                    ),
                    AppButton(
                      variant: AppButtonVariant.outline,
                      icon: Icons.picture_as_pdf_outlined,
                      label: 'Export PDF',
                      onPressed: () => _showExportPlaceholder('Export PDF'),
                    ),
                    AppButton(
                      variant: AppButtonVariant.secondary,
                      icon: Icons.share_outlined,
                      label: 'Share',
                      onPressed: () => _showExportPlaceholder('Share'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.session});

  final OcrSessionState session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String message;
    switch (session.status) {
      case OcrStatus.idle:
        message = session.hasResults ? 'Recognized text is ready to edit.' : 'Waiting for text extraction. Use Extract Text on the preview screen.';
      case OcrStatus.processing:
        message =
            'Extracting text… ${session.completedCount}/${session.totalCount}';
      case OcrStatus.success:
        message = 'Text recognition complete.';
      case OcrStatus.noTextFound:
        message = session.errorMessage ?? 'No text was found.';
      case OcrStatus.partialSuccess:
        message = session.errorMessage ?? 'Some images were recognized.';
      case OcrStatus.cancelled:
        message = session.errorMessage ?? 'Text recognition was cancelled.';
      case OcrStatus.error:
        message = session.errorMessage ?? 'Text recognition failed.';
    }

    return AppCard(
      color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.55),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: theme.colorScheme.secondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(message, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}

class _ResultSwitcher extends StatelessWidget {
  const _ResultSwitcher({
    required this.session,
    required this.onSelect,
    required this.onToggleAggregated,
  });

  final OcrSessionState session;
  final ValueChanged<int> onSelect;
  final ValueChanged<bool> onToggleAggregated;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (session.results.length > 1) ...[
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(
                value: false,
                label: Text('Per image'),
                icon: Icon(Icons.image_outlined),
              ),
              ButtonSegment<bool>(
                value: true,
                label: Text('All text'),
                icon: Icon(Icons.view_agenda_outlined),
              ),
            ],
            selected: {session.viewAggregated},
            onSelectionChanged: (values) {
              if (values.isEmpty) return;
              onToggleAggregated(values.first);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (!session.viewAggregated)
          SizedBox(
            height: 88,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: session.results.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final result = session.results[index];
                final selected = index == session.activeResultIndex;
                final file = File(result.sourceImagePath);
                return Semantics(
                  button: true,
                  selected: selected,
                  label: 'OCR result ${index + 1}',
                  child: InkWell(
                    onTap: () => onSelect(index),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    child: Container(
                      width: 88,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(
                          color: selected
                              ? theme.colorScheme.secondary
                              : theme.colorScheme.outline,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: file.existsSync()
                          ? Image.file(file, fit: BoxFit.cover, cacheWidth: 200)
                          : ColoredBox(
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _SourceMeta extends StatelessWidget {
  const _SourceMeta({required this.result, required this.timestampLabel});

  final OcrResult result;
  final String timestampLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final file = File(result.sourceImagePath);
    return AppCard(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.sm),
            child: SizedBox(
              width: 56,
              height: 56,
              child: file.existsSync()
                  ? Image.file(file, fit: BoxFit.cover, cacheWidth: 120)
                  : ColoredBox(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.image_not_supported_outlined),
                    ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Script: ${result.script.label}',
                  style: theme.textTheme.titleSmall,
                ),
                Text(timestampLabel, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

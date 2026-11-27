import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../services/documents/models/document_page.dart';
import '../../../services/documents/models/saved_document.dart';
import '../../../services/documents/providers/document_providers.dart';
import '../../../services/export/export_models.dart';
import '../../../services/export/export_providers.dart';
import '../../../services/export/searchable_pdf_export_service.dart';
import '../../../services/image/image_selection_provider.dart';
import '../../../services/ocr/ocr_result.dart';
import '../../../services/ocr/ocr_script.dart';
import '../../../services/ocr/ocr_service_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';

String _scriptLabel(String raw) {
  for (final script in OcrScript.values) {
    if (script.name == raw) return script.label;
  }
  return raw;
}

/// Editable OCR results with save / reopen persistence.
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key, this.documentId});

  /// When set, loads a saved SQLite document instead of the OCR session.
  final String? documentId;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  ProviderSubscription<OcrSessionState>? _ocrSub;
  bool _syncingFromProvider = false;
  bool _loadedSavedDocument = false;
  bool _loadFailed = false;
  String? _loadError;
  List<DocumentPage> _savedPages = const [];
  SavedDocument? _savedDocument;
  int _activePageIndex = 0;
  bool _viewAggregated = true;

  /// Document id created/updated by this editor instance (new-scan flow only).
  String? _sessionOwnedSaveId;

  bool get _isSavedMode => widget.documentId != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: 'Untitled document');
    _bodyController = TextEditingController();

    if (!_isSavedMode) {
      _ocrSub = ref.listenManual<OcrSessionState>(ocrSessionProvider, (
        previous,
        next,
      ) {
        _syncBodyIfNeeded(previous, next);
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // Clear any History binding so Save creates a new document.
        ref.read(documentSaveProvider.notifier).reset();
        final session = ref.read(ocrSessionProvider);
        _applyBodyText(session.displayText, force: true);
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadSavedDocument();
      });
    }

    _titleController.addListener(_onUserEdited);
    _bodyController.addListener(_onUserEdited);
  }

  void _onUserEdited() {
    if (_syncingFromProvider) return;
    ref.read(documentSaveProvider.notifier).markDirty();
    setState(() {});
  }

  Future<void> _loadSavedDocument() async {
    final id = widget.documentId;
    if (id == null) return;
    try {
      final detail = await ref
          .read(documentRepositoryProvider)
          .getDocumentById(id);
      if (!mounted) return;
      if (detail == null) {
        setState(() {
          _loadFailed = true;
          _loadError = 'This document could not be found.';
        });
        return;
      }
      final pages = await ref
          .read(documentRepositoryProvider)
          .getDocumentPages(id);
      if (!mounted) return;
      _syncingFromProvider = true;
      _titleController.text = detail.title;
      _bodyController.text = detail.editedText;
      _syncingFromProvider = false;
      ref.read(documentSaveProvider.notifier).bindExistingDocument(id);
      setState(() {
        _savedDocument = detail;
        _savedPages = pages;
        _loadedSavedDocument = true;
        _viewAggregated = pages.length > 1;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _loadError = 'Could not open this document.';
      });
    }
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
    // TextField updates from the controller, but the character/word counter
    // is built from controller text during build — force a rebuild.
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _titleController.removeListener(_onUserEdited);
    _bodyController.removeListener(_onUserEdited);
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
    _syncingFromProvider = true;
    _bodyController.clear();
    _syncingFromProvider = false;
    if (!_isSavedMode) {
      ref.read(ocrSessionProvider.notifier).clearDisplayedText();
    }
    ref.read(documentSaveProvider.notifier).markDirty();
    setState(() {});
  }

  Future<bool> _confirmLeaveIfDirty() async {
    final dirty = ref.read(documentSaveProvider).isDirty;
    if (!dirty) return true;

    final choice = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Unsaved changes'),
          content: const Text(
            'You have unsaved edits. Save them before leaving?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop('cancel'),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('discard'),
              child: const Text('Discard'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop('save'),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (choice == 'cancel' || choice == null) return false;
    if (choice == 'discard') {
      ref.read(documentSaveProvider.notifier).markClean();
      return true;
    }
    final ok = await _save();
    return ok;
  }

  Future<bool> _save() async {
    final save = ref.read(documentSaveProvider.notifier);
    final SavedDocument? result;
    if (_isSavedMode) {
      result = await save.updateSavedDocument(
        documentId: widget.documentId!,
        title: _titleController.text,
        editedText: _bodyController.text,
      );
    } else {
      final boundId = ref.read(documentSaveProvider).savedDocumentId;
      // Never update a document opened earlier from History in a new-scan editor.
      if (boundId != null && boundId != _sessionOwnedSaveId) {
        save.reset();
      }
      result = await save.saveFromOcrSession(
        title: _titleController.text,
        editedText: _bodyController.text,
      );
      if (result != null) {
        _sessionOwnedSaveId = result.id;
      }
    }
    if (!mounted) return false;
    if (result == null) {
      final message =
          ref.read(documentSaveProvider).errorMessage ??
          'Could not save the document.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return false;
    }

    _savedDocument = result;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Document saved')));
    setState(() {});
    return true;
  }

  Future<void> _rename() async {
    final controller = TextEditingController(text: _titleController.text);
    final next = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Rename document'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: const Text('Rename'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (next == null || !mounted) return;

    final id = ref.read(documentSaveProvider).savedDocumentId;
    if (id != null) {
      final renamed = await ref
          .read(documentSaveProvider.notifier)
          .rename(documentId: id, title: next);
      if (!mounted) return;
      if (renamed == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ref.read(documentSaveProvider).errorMessage ??
                  'Could not rename.',
            ),
          ),
        );
        return;
      }
      _syncingFromProvider = true;
      _titleController.text = renamed.title;
      _syncingFromProvider = false;
      _savedDocument = renamed;
    } else {
      _syncingFromProvider = true;
      _titleController.text = next.trim().isEmpty ? 'Untitled document' : next;
      _syncingFromProvider = false;
      ref.read(documentSaveProvider.notifier).markDirty();
    }
    setState(() {});
  }

  List<String> _currentPageImagePaths() {
    if (_isSavedMode) {
      final pages = List<DocumentPage>.from(_savedPages)
        ..sort((a, b) => a.pageIndex.compareTo(b.pageIndex));
      return pages
          .map((page) => page.sourceImagePath)
          .whereType<String>()
          .map((path) => path.trim())
          .where((path) => path.isNotEmpty)
          .toList(growable: false);
    }

    // Prefer live selection paths — these include Phase 5A rotated working copies.
    final selected = ref.read(imageSelectionProvider).images;
    if (selected.isNotEmpty) {
      return selected
          .map((image) => image.filePath.trim())
          .where((path) => path.isNotEmpty)
          .toList(growable: false);
    }

    final session = ref.read(ocrSessionProvider);
    return session.results
        .map((result) => result.sourceImagePath.trim())
        .where((path) => path.isNotEmpty)
        .toList(growable: false);
  }

  ExportContent _currentExportContent() {
    final session = ref.read(ocrSessionProvider);
    final pageTexts = _isSavedMode
        ? _savedPages.map((page) => page.recognizedText).toList(growable: false)
        : session.results.map((r) => r.fullText).toList(growable: false);
    final overlays = <ExportPageOverlay>[];
    for (var i = 0; i < session.results.length; i++) {
      overlays.add(
        SearchablePdfOverlayBuilder.fromOcrResult(
          result: session.results[i],
          pageIndex: i,
        ),
      );
    }
    return ExportContent(
      title: _titleController.text,
      // Always export the visible editor body so unsaved edits are included.
      bodyText: _bodyController.text,
      pageTexts: _bodyController.text.trim().isEmpty ? pageTexts : const [],
      pageImagePaths: _currentPageImagePaths(),
      pageOverlays: overlays,
      createdAt: _savedDocument?.createdAt ??
          session.activeResult?.processedAt ??
          DateTime.now(),
    );
  }

  Future<void> _showExportSheet() async {
    final exportState = ref.read(exportUiProvider);
    if (exportState.isExporting) return;

    final choice = await showModalBottomSheet<ExportFormat>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(
                    'Export Document',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Plain Text (.txt)'),
                  subtitle: const Text(
                    'Editable plain text, preserves Unicode.',
                  ),
                  onTap: () => Navigator.of(context).pop(ExportFormat.txt),
                ),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: const Text('Text PDF'),
                  subtitle: const Text(
                    'Selectable extracted text.',
                  ),
                  onTap: () => Navigator.of(context).pop(ExportFormat.textPdf),
                ),
                ListTile(
                  leading: const Icon(Icons.document_scanner_outlined),
                  title: const Text('Scanned PDF'),
                  subtitle: const Text(
                    'Original appearance, image-based.',
                  ),
                  onTap: () =>
                      Navigator.of(context).pop(ExportFormat.scannedPdf),
                ),
                ListTile(
                  leading: const Icon(Icons.find_in_page_outlined),
                  title: const Text('Searchable PDF'),
                  subtitle: const Text(
                    'Original appearance plus searchable OCR.',
                  ),
                  onTap: () =>
                      Navigator.of(context).pop(ExportFormat.searchablePdf),
                ),
                ListTile(
                  leading: const Icon(Icons.close),
                  title: const Text('Cancel'),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (choice == null || !mounted) return;
    await _runExport(choice);
  }

  /// Returns chosen format, or null if the user cancelled.
  Future<ExportFormat?> _confirmHindiTextPdfIfNeeded(
    ExportContent content,
  ) async {
    final sample =
        '${content.title}\n${content.bodyText}\n${content.pageTexts.join('\n')}';
    final hasDevanagari = sample.runes.any((r) => r >= 0x0900 && r <= 0x097F);
    if (!hasDevanagari) return ExportFormat.textPdf;

    return showModalBottomSheet<ExportFormat>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final theme = Theme.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Hindi in Text PDF',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Devanagari in Text PDF may show incorrect matras or '
                  'conjuncts. Prefer Searchable or Scanned PDF for faithful '
                  'layout, or TXT for editable Unicode.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: () =>
                      Navigator.of(context).pop(ExportFormat.searchablePdf),
                  child: const Text('Use Searchable PDF'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () =>
                      Navigator.of(context).pop(ExportFormat.scannedPdf),
                  child: const Text('Use Scanned PDF'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () =>
                      Navigator.of(context).pop(ExportFormat.txt),
                  child: const Text('Export TXT'),
                ),
                const SizedBox(height: AppSpacing.xs),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pop(ExportFormat.textPdf),
                  child: const Text('Continue with Text PDF'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _runExport(ExportFormat format) async {
    var resolved = format;
    final content = _currentExportContent();

    if (format == ExportFormat.textPdf) {
      final choice = await _confirmHindiTextPdfIfNeeded(content);
      if (choice == null || !mounted) return;
      resolved = choice;
    }

    if ((resolved == ExportFormat.scannedPdf ||
            resolved == ExportFormat.searchablePdf) &&
        !content.hasPageImages) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resolved == ExportFormat.searchablePdf
                ? 'Searchable PDF needs page images. Capture or open a document with images first.'
                : 'Scanned PDF needs page images. Capture or open a document with images first.',
          ),
        ),
      );
      return;
    }

    if (resolved == ExportFormat.searchablePdf &&
        !content.hasSearchableGeometry) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Searchable text is unavailable for this document. '
            'OCR positions are only kept for the current scan session — '
            'use Scanned PDF, or re-scan to capture layout.',
          ),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: AppSpacing.lg),
              Expanded(child: Text('Preparing export…')),
            ],
          ),
        );
      },
    );

    final file = await ref
        .read(exportUiProvider.notifier)
        .exportAndShare(content: content, format: resolved);

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    final result = ref.read(exportUiProvider);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (file != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.message ?? 'Export ready')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'Export failed.')),
      );
    }
  }

  Future<void> _handleBack() async {
    final leave = await _confirmLeaveIfDirty();
    if (!leave || !mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final saveState = ref.watch(documentSaveProvider);
    final session = ref.watch(ocrSessionProvider);
    final bodyText = _bodyController.text;
    final chars = bodyText.characters.length;
    final words = _wordCount(bodyText);
    final dirty = saveState.isDirty;
    final hasSavedId = saveState.savedDocumentId != null;

    if (_isSavedMode && _loadFailed) {
      return Scaffold(
        appBar: AppBar(title: const Text('Editor')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(_loadError ?? 'Could not open document.'),
          ),
        ),
      );
    }

    if (_isSavedMode && !_loadedSavedDocument) {
      return Scaffold(
        appBar: AppBar(title: const Text('Editor')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final scriptLabel = _savedDocument != null
        ? _scriptLabel(_savedDocument!.script)
        : session.script.label;
    final activePage = _savedPages.isEmpty
        ? null
        : _savedPages[_activePageIndex.clamp(0, _savedPages.length - 1)];
    final OcrResult? activeOcr = session.activeResult;
    final timestamp = _isSavedMode
        ? (_savedDocument == null
              ? null
              : DateFormat.yMMMd().add_jm().format(_savedDocument!.updatedAt))
        : (activeOcr == null
              ? null
              : DateFormat.yMMMd().add_jm().format(activeOcr.processedAt));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(dirty ? 'Editor •' : 'Editor'),
          leading: Semantics(
            button: true,
            label: 'Go back',
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: _handleBack,
            ),
          ),
          actions: [
            if (session.hasResults)
              IconButton(
                tooltip: 'SnapText Verify',
                onPressed: () => context.push(AppRoutes.verify),
                icon: const Icon(Icons.fact_check_outlined),
              ),
            IconButton(
              tooltip: 'Export',
              onPressed:
                  saveState.isSaving || ref.watch(exportUiProvider).isExporting
                  ? null
                  : _showExportSheet,
              icon: const Icon(Icons.share_outlined),
            ),
            IconButton(
              tooltip: 'Rename',
              onPressed: saveState.isSaving ? null : _rename,
              icon: const Icon(Icons.drive_file_rename_outline),
            ),
          ],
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
                      if (!_isSavedMode) _OcrStatusBanner(session: session),
                      if (_isSavedMode && _savedDocument != null)
                        AppCard(
                          color: theme.colorScheme.secondaryContainer
                              .withValues(alpha: 0.55),
                          child: Text(
                            dirty
                                ? 'Unsaved changes — tap Save Changes to keep them.'
                                : 'Saved document · ${_savedDocument!.pageCount} page${_savedDocument!.pageCount == 1 ? '' : 's'}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      if (!_isSavedMode && session.hasResults) ...[
                        const SizedBox(height: AppSpacing.md),
                        _OcrResultSwitcher(
                          session: session,
                          onSelect: (index) => ref
                              .read(ocrSessionProvider.notifier)
                              .selectResult(index),
                          onToggleAggregated: (value) => ref
                              .read(ocrSessionProvider.notifier)
                              .setViewAggregated(value),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (!session.viewAggregated && activeOcr != null)
                          _SourceMeta(
                            imagePath: activeOcr.sourceImagePath,
                            scriptLabel: activeOcr.script.label,
                            timestampLabel: timestamp ?? '',
                          ),
                      ],
                      if (_isSavedMode && _savedPages.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        if (_savedPages.length > 1) ...[
                          SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(
                                value: false,
                                label: Text('Per page'),
                                icon: Icon(Icons.image_outlined),
                              ),
                              ButtonSegment(
                                value: true,
                                label: Text('All text'),
                                icon: Icon(Icons.view_agenda_outlined),
                              ),
                            ],
                            selected: {_viewAggregated},
                            onSelectionChanged: (values) {
                              if (values.isEmpty) return;
                              setState(() => _viewAggregated = values.first);
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        if (!_viewAggregated)
                          SizedBox(
                            height: 88,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _savedPages.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: AppSpacing.sm),
                              itemBuilder: (context, index) {
                                final page = _savedPages[index];
                                final selected = index == _activePageIndex;
                                final path = page.sourceImagePath;
                                final exists =
                                    path != null && File(path).existsSync();
                                return InkWell(
                                  onTap: () {
                                    setState(() => _activePageIndex = index);
                                  },
                                  child: Container(
                                    width: 88,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.md,
                                      ),
                                      border: Border.all(
                                        color: selected
                                            ? theme.colorScheme.secondary
                                            : theme.colorScheme.outline,
                                        width: selected ? 2 : 1,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: exists
                                        ? Image.file(
                                            File(path),
                                            fit: BoxFit.cover,
                                            cacheWidth: 200,
                                          )
                                        : ColoredBox(
                                            color: theme
                                                .colorScheme
                                                .surfaceContainerHighest,
                                            child: Center(
                                              child: Text('${index + 1}'),
                                            ),
                                          ),
                                  ),
                                );
                              },
                            ),
                          ),
                        const SizedBox(height: AppSpacing.md),
                        _SourceMeta(
                          imagePath: activePage?.sourceImagePath,
                          scriptLabel: scriptLabel,
                          timestampLabel: timestamp ?? '',
                          missingImageNote:
                              activePage?.sourceImagePath == null ||
                                  !(activePage?.sourceImagePath != null &&
                                      File(activePage!.sourceImagePath!)
                                          .existsSync())
                              ? 'Source image missing — text is still available.'
                              : null,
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
                          if (_syncingFromProvider || _isSavedMode) return;
                          ref
                              .read(ocrSessionProvider.notifier)
                              .updateDisplayedText(value);
                        },
                        decoration: InputDecoration(
                          hintText: _isSavedMode || session.hasResults
                              ? 'Edit recognized text…'
                              : 'No extracted text yet. Run Extract Text from the preview screen.',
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
                  child: Column(
                    children: [
                      AppButton(
                        expanded: true,
                        icon: saveState.isSaving
                            ? Icons.hourglass_top
                            : Icons.save_outlined,
                        label: saveState.isSaving
                            ? 'Saving…'
                            : (hasSavedId ? 'Save Changes' : 'Save Document'),
                        onPressed: saveState.isSaving ? null : () => _save(),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              expanded: true,
                              variant: AppButtonVariant.outline,
                              icon: Icons.upload_file_outlined,
                              label: 'Export',
                              onPressed:
                                  ref.watch(exportUiProvider).isExporting
                                  ? null
                                  : _showExportSheet,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppButton(
                              expanded: true,
                              variant: AppButtonVariant.secondary,
                              icon: Icons.share_outlined,
                              label: 'Share',
                              onPressed:
                                  ref.watch(exportUiProvider).isExporting
                                  ? null
                                  : _showExportSheet,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        alignment: WrapAlignment.center,
                        children: [
                          AppButton(
                            variant: AppButtonVariant.text,
                            icon: Icons.description_outlined,
                            label: 'Export TXT',
                            onPressed: ref.watch(exportUiProvider).isExporting
                                ? null
                                : () => _runExport(ExportFormat.txt),
                          ),
                          AppButton(
                            variant: AppButtonVariant.text,
                            icon: Icons.picture_as_pdf_outlined,
                            label: 'Text PDF',
                            onPressed: ref.watch(exportUiProvider).isExporting
                                ? null
                                : () => _runExport(ExportFormat.textPdf),
                          ),
                          AppButton(
                            variant: AppButtonVariant.text,
                            icon: Icons.document_scanner_outlined,
                            label: 'Scanned PDF',
                            onPressed: ref.watch(exportUiProvider).isExporting
                                ? null
                                : () => _runExport(ExportFormat.scannedPdf),
                          ),
                          AppButton(
                            variant: AppButtonVariant.text,
                            icon: Icons.find_in_page_outlined,
                            label: 'Searchable PDF',
                            onPressed: ref.watch(exportUiProvider).isExporting
                                ? null
                                : () => _runExport(ExportFormat.searchablePdf),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OcrStatusBanner extends StatelessWidget {
  const _OcrStatusBanner({required this.session});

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

class _OcrResultSwitcher extends StatelessWidget {
  const _OcrResultSwitcher({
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
  const _SourceMeta({
    required this.imagePath,
    required this.scriptLabel,
    required this.timestampLabel,
    this.missingImageNote,
  });

  final String? imagePath;
  final String scriptLabel;
  final String timestampLabel;
  final String? missingImageNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final file = imagePath == null ? null : File(imagePath!);
    final exists = file != null && file.existsSync();
    return AppCard(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.sm),
            child: SizedBox(
              width: 56,
              height: 56,
              child: exists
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
                Text('Script: $scriptLabel', style: theme.textTheme.titleSmall),
                if (timestampLabel.isNotEmpty)
                  Text(timestampLabel, style: theme.textTheme.bodySmall),
                if (missingImageNote != null)
                  Text(
                    missingImageNote!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

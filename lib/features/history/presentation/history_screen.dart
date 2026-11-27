import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../services/documents/models/saved_document.dart';
import '../../../services/documents/providers/document_providers.dart';
import '../../../services/documents/repositories/document_repository.dart';
import '../../../services/ocr/ocr_script.dart';
import '../../../shared/widgets/empty_state.dart';

String _scriptLabel(String raw) {
  for (final script in OcrScript.values) {
    if (script.name == raw) return script.label;
  }
  return raw;
}

/// SQLite-backed scan history.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(documentSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(SavedDocument document) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete document?'),
          content: Text(
            '“${document.title}” will be removed permanently, including its owned images. Original camera/gallery selection files are not deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (ok != true || !mounted) return;
    final success = await ref
        .read(documentSaveProvider.notifier)
        .delete(document.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Document deleted' : 'Could not delete the document.',
        ),
      ),
    );
  }

  Future<void> _rename(SavedDocument document) async {
    final controller = TextEditingController(text: document.title);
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
    final renamed = await ref
        .read(documentSaveProvider.notifier)
        .rename(documentId: document.id, title: next);
    if (!mounted) return;
    if (renamed == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not rename the document.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sort = ref.watch(documentSortProvider);
    final docsAsync = ref.watch(documentListProvider);
    final query = ref.watch(documentSearchQueryProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('History', style: theme.textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Your saved OCR documents, stored only on this device.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        ref
                            .read(documentSearchQueryProvider.notifier)
                            .setQuery(value);
                      },
                      decoration: const InputDecoration(
                        hintText: 'Search title or content',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Icon(
                          Icons.sort_rounded,
                          size: 20,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Sort by',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<DocumentSortOrder>(
                            value: sort,
                            items: const [
                              DropdownMenuItem(
                                value: DocumentSortOrder.newestFirst,
                                child: Text('Newest'),
                              ),
                              DropdownMenuItem(
                                value: DocumentSortOrder.oldestFirst,
                                child: Text('Oldest'),
                              ),
                              DropdownMenuItem(
                                value: DocumentSortOrder.titleAscending,
                                child: Text('Title'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                ref
                                    .read(documentSortProvider.notifier)
                                    .setSort(value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            docsAsync.when(
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: EmptyState(
                    icon: Icons.error_outline,
                    title: 'Could not load history',
                    message: 'Something went wrong reading saved documents.',
                    actionLabel: 'Retry',
                    onAction: () => ref.invalidate(documentListProvider),
                  ),
                ),
              ),
              data: (documents) {
                if (documents.isEmpty) {
                  final searching = query.trim().isNotEmpty;
                  return ArraySliverFill(
                    child: EmptyState(
                      icon: searching
                          ? Icons.search_off_outlined
                          : Icons.inbox_outlined,
                      title: searching ? 'No matches' : 'No history yet',
                      message: searching ? 'Try a different search term.' : 'Extract text and tap Save Document in the editor to build your library.',
                      actionLabel: searching ? null : 'Go to scanner',
                      onAction: searching
                          ? null
                          : () => context.push(AppRoutes.scanner),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < documents.length; i++) ...[
                            if (i > 0)
                              Divider(height: 1, color: theme.dividerColor),
                            _HistoryTile(
                              document: documents[i],
                              onOpen: () => context.push(
                                AppRoutes.documentPath(documents[i].id),
                              ),
                              onRename: () => _rename(documents[i]),
                              onDelete: () => _confirmDelete(documents[i]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiny helper so empty states use the same SliverFillRemaining pattern.
class ArraySliverFill extends StatelessWidget {
  const ArraySliverFill({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(child: child),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.document,
    required this.onOpen,
    required this.onRename,
    required this.onDelete,
  });

  final SavedDocument document;
  final VoidCallback onOpen;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final updated = DateFormat.yMMMd().add_jm().format(document.updatedAt);
    final created = DateFormat.yMMMd().format(document.createdAt);

    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    document.title,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'rename') onRename();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              document.textPreview,
              style: theme.textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${document.pageCount} page${document.pageCount == 1 ? '' : 's'} · ${_scriptLabel(document.script)} · Updated $updated · Created $created',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

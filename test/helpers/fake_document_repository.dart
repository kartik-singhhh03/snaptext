import 'package:snaptext/services/documents/models/document_page.dart';
import 'package:snaptext/services/documents/models/saved_document.dart';
import 'package:snaptext/services/documents/repositories/document_repository.dart';

/// In-memory document repository for widget tests (not SQLite).
class FakeDocumentRepository implements DocumentRepository {
  final Map<String, SavedDocument> documents = {};
  final Map<String, List<DocumentPage>> pages = {};

  @override
  Future<SavedDocument> createDocument({
    required String title,
    required String editedText,
    required String script,
    required List<DocumentPageDraft> pages,
  }) async {
    final id = 'fake-${documents.length + 1}';
    final now = DateTime.now();
    final doc = SavedDocument(
      id: id,
      title: title,
      editedText: editedText,
      script: script,
      pageCount: pages.length,
      createdAt: now,
      updatedAt: now,
    );
    documents[id] = doc;
    this.pages[id] = [
      for (var i = 0; i < pages.length; i++)
        DocumentPage(
          id: '$id-p$i',
          documentId: id,
          pageIndex: pages[i].pageIndex,
          sourceImagePath: pages[i].sourceImagePath,
          recognizedText: pages[i].recognizedText,
          script: pages[i].script,
          processedAt: pages[i].processedAt,
        ),
    ];
    return doc;
  }

  @override
  Future<SavedDocument> saveDocumentWithPages({
    required SavedDocument document,
    required List<DocumentPage> pages,
  }) async {
    documents[document.id] = document;
    this.pages[document.id] = pages;
    return document;
  }

  @override
  Future<SavedDocument?> getDocumentById(String id) async => documents[id];

  @override
  Future<List<SavedDocument>> getAllDocuments({
    DocumentSortOrder sort = DocumentSortOrder.newestFirst,
    int? limit,
    int offset = 0,
  }) async {
    final list = documents.values.toList();
    _sort(list, sort);
    return _page(list, limit, offset);
  }

  @override
  Future<List<SavedDocument>> searchDocuments({
    required String query,
    DocumentSortOrder sort = DocumentSortOrder.newestFirst,
    int? limit,
    int offset = 0,
  }) async {
    final q = query.toLowerCase();
    final list = documents.values
        .where(
          (d) =>
              d.title.toLowerCase().contains(q) ||
              d.editedText.toLowerCase().contains(q),
        )
        .toList();
    _sort(list, sort);
    return _page(list, limit, offset);
  }

  @override
  Future<SavedDocument> updateDocument({
    required String id,
    String? title,
    String? editedText,
  }) async {
    final existing = documents[id];
    if (existing == null) {
      throw const DocumentRepositoryException('Document was not found.');
    }
    final updated = existing.copyWith(
      title: title ?? existing.title,
      editedText: editedText ?? existing.editedText,
      updatedAt: DateTime.now(),
    );
    documents[id] = updated;
    return updated;
  }

  @override
  Future<SavedDocument> renameDocument({
    required String id,
    required String title,
  }) => updateDocument(id: id, title: title);

  @override
  Future<void> deleteDocument(String id) async {
    documents.remove(id);
    pages.remove(id);
  }

  @override
  Future<void> deleteAllDocuments() async {
    documents.clear();
    pages.clear();
  }

  @override
  Future<List<DocumentPage>> getDocumentPages(String documentId) async =>
      List.unmodifiable(pages[documentId] ?? const []);

  void _sort(List<SavedDocument> list, DocumentSortOrder sort) {
    switch (sort) {
      case DocumentSortOrder.newestFirst:
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case DocumentSortOrder.oldestFirst:
        list.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
      case DocumentSortOrder.titleAscending:
        list.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
    }
  }

  List<SavedDocument> _page(List<SavedDocument> list, int? limit, int offset) {
    if (offset >= list.length) return const [];
    final sliced = list.skip(offset);
    if (limit == null) return sliced.toList(growable: false);
    return sliced.take(limit).toList(growable: false);
  }
}

import '../models/document_page.dart';
import '../models/saved_document.dart';

enum DocumentSortOrder { newestFirst, oldestFirst, titleAscending }

/// Persistence contract for OCR documents.
abstract interface class DocumentRepository {
  Future<SavedDocument> createDocument({
    required String title,
    required String editedText,
    required String script,
    required List<DocumentPageDraft> pages,
  });

  Future<SavedDocument> saveDocumentWithPages({
    required SavedDocument document,
    required List<DocumentPage> pages,
  });

  Future<SavedDocument?> getDocumentById(String id);

  Future<List<SavedDocument>> getAllDocuments({
    DocumentSortOrder sort = DocumentSortOrder.newestFirst,
    int? limit,
    int offset = 0,
  });

  Future<List<SavedDocument>> searchDocuments({
    required String query,
    DocumentSortOrder sort = DocumentSortOrder.newestFirst,
    int? limit,
    int offset = 0,
  });

  Future<SavedDocument> updateDocument({
    required String id,
    String? title,
    String? editedText,
  });

  Future<SavedDocument> renameDocument({
    required String id,
    required String title,
  });

  Future<void> deleteDocument(String id);

  Future<void> deleteAllDocuments();

  Future<List<DocumentPage>> getDocumentPages(String documentId);
}

/// Input for creating pages before IDs are assigned.
class DocumentPageDraft {
  const DocumentPageDraft({
    required this.pageIndex,
    required this.sourceImagePath,
    required this.recognizedText,
    required this.script,
    required this.processedAt,
  });

  final int pageIndex;
  final String? sourceImagePath;
  final String recognizedText;
  final String script;
  final DateTime processedAt;
}

class DocumentRepositoryException implements Exception {
  const DocumentRepositoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

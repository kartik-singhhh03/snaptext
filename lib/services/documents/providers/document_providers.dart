import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../ocr/ocr_result.dart';
import '../../ocr/ocr_script.dart';
import '../../ocr/ocr_service_provider.dart';
import '../database/app_database.dart';
import '../models/document_page.dart';
import '../models/saved_document.dart';
import '../repositories/document_repository.dart';
import '../repositories/sqlite_document_repository.dart';
import '../storage/document_file_storage.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() {
    db.close();
  });
  return db;
});

final documentFileStorageProvider = Provider<DocumentFileStorage>((ref) {
  return DocumentFileStorage();
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return SqliteDocumentRepository(
    database: ref.watch(appDatabaseProvider),
    fileStorage: ref.watch(documentFileStorageProvider),
  );
});

final documentSortProvider =
    NotifierProvider<DocumentSortController, DocumentSortOrder>(
      DocumentSortController.new,
    );

class DocumentSortController extends Notifier<DocumentSortOrder> {
  @override
  DocumentSortOrder build() => DocumentSortOrder.newestFirst;

  void setSort(DocumentSortOrder order) => state = order;
}

final documentSearchQueryProvider =
    NotifierProvider<DocumentSearchQueryController, String>(
      DocumentSearchQueryController.new,
    );

class DocumentSearchQueryController extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

/// Lightweight history list — refreshes when invalidated after mutations.
final documentListProvider = FutureProvider.autoDispose<List<SavedDocument>>((
  ref,
) async {
  final repo = ref.watch(documentRepositoryProvider);
  final sort = ref.watch(documentSortProvider);
  final query = ref.watch(documentSearchQueryProvider);
  const pageSize = 100;
  if (query.trim().isEmpty) {
    return repo.getAllDocuments(sort: sort, limit: pageSize);
  }
  return repo.searchDocuments(query: query, sort: sort, limit: pageSize);
});

final documentDetailProvider = FutureProvider.autoDispose
    .family<DocumentDetail?, String>((ref, documentId) async {
      final repo = ref.watch(documentRepositoryProvider);
      final document = await repo.getDocumentById(documentId);
      if (document == null) return null;
      final pages = await repo.getDocumentPages(documentId);
      return DocumentDetail(document: document, pages: pages);
    });

class DocumentDetail {
  const DocumentDetail({required this.document, required this.pages});

  final SavedDocument document;
  final List<DocumentPage> pages;
}

enum DocumentSaveStatus { idle, saving, saved, error }

class DocumentSaveState {
  const DocumentSaveState({
    this.status = DocumentSaveStatus.idle,
    this.savedDocumentId,
    this.errorMessage,
    this.isDirty = false,
  });

  final DocumentSaveStatus status;
  final String? savedDocumentId;
  final String? errorMessage;
  final bool isDirty;

  bool get isSaving => status == DocumentSaveStatus.saving;

  DocumentSaveState copyWith({
    DocumentSaveStatus? status,
    String? savedDocumentId,
    bool clearSavedId = false,
    String? errorMessage,
    bool clearError = false,
    bool? isDirty,
  }) {
    return DocumentSaveState(
      status: status ?? this.status,
      savedDocumentId: clearSavedId
          ? null
          : (savedDocumentId ?? this.savedDocumentId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isDirty: isDirty ?? this.isDirty,
    );
  }
}

final documentSaveProvider =
    NotifierProvider<DocumentSaveController, DocumentSaveState>(
      DocumentSaveController.new,
    );

class DocumentSaveController extends Notifier<DocumentSaveState> {
  @override
  DocumentSaveState build() => const DocumentSaveState();

  DocumentRepository get _repo => ref.read(documentRepositoryProvider);

  void markDirty() {
    if (!state.isDirty) {
      state = state.copyWith(isDirty: true);
    }
  }

  void markClean() {
    if (state.isDirty) {
      state = state.copyWith(isDirty: false);
    }
  }

  void bindExistingDocument(String documentId) {
    state = state.copyWith(
      savedDocumentId: documentId,
      status: DocumentSaveStatus.saved,
      isDirty: false,
      clearError: true,
    );
  }

  void reset() {
    state = const DocumentSaveState();
  }

  /// First-time save from the active OCR session + editor fields.
  Future<SavedDocument?> saveFromOcrSession({
    required String title,
    required String editedText,
  }) async {
    if (state.isSaving) return null;

    final existingId = state.savedDocumentId;
    if (existingId != null) {
      return updateSavedDocument(
        documentId: existingId,
        title: title,
        editedText: editedText,
      );
    }

    final session = ref.read(ocrSessionProvider);
    if (!session.hasResults) {
      state = state.copyWith(
        status: DocumentSaveStatus.error,
        errorMessage: 'There is no recognized text to save yet.',
      );
      return null;
    }

    state = state.copyWith(status: DocumentSaveStatus.saving, clearError: true);

    try {
      final pages = <DocumentPageDraft>[];
      for (var i = 0; i < session.results.length; i++) {
        final OcrResult result = session.results[i];
        pages.add(
          DocumentPageDraft(
            pageIndex: i,
            sourceImagePath: result.sourceImagePath,
            recognizedText: result.fullText,
            script: result.script.name,
            processedAt: result.processedAt,
          ),
        );
      }

      final defaultTitle = title.trim().isEmpty
          ? _defaultTitle(session.script)
          : title.trim();

      final saved = await _repo.createDocument(
        title: defaultTitle,
        editedText: editedText,
        script: session.script.name,
        pages: pages,
      );

      state = state.copyWith(
        status: DocumentSaveStatus.saved,
        savedDocumentId: saved.id,
        isDirty: false,
        clearError: true,
      );
      ref.invalidate(documentListProvider);
      return saved;
    } on DocumentRepositoryException catch (error) {
      state = state.copyWith(
        status: DocumentSaveStatus.error,
        errorMessage: error.message,
      );
      return null;
    } catch (_) {
      state = state.copyWith(
        status: DocumentSaveStatus.error,
        errorMessage: 'Could not save the document. Please try again.',
      );
      return null;
    }
  }

  Future<SavedDocument?> updateSavedDocument({
    required String documentId,
    required String title,
    required String editedText,
  }) async {
    if (state.isSaving) return null;
    state = state.copyWith(status: DocumentSaveStatus.saving, clearError: true);
    try {
      final updated = await _repo.updateDocument(
        id: documentId,
        title: title,
        editedText: editedText,
      );
      state = state.copyWith(
        status: DocumentSaveStatus.saved,
        savedDocumentId: updated.id,
        isDirty: false,
        clearError: true,
      );
      ref.invalidate(documentListProvider);
      ref.invalidate(documentDetailProvider(documentId));
      return updated;
    } on DocumentRepositoryException catch (error) {
      state = state.copyWith(
        status: DocumentSaveStatus.error,
        errorMessage: error.message,
      );
      return null;
    } catch (_) {
      state = state.copyWith(
        status: DocumentSaveStatus.error,
        errorMessage: 'Could not update the document. Please try again.',
      );
      return null;
    }
  }

  Future<SavedDocument?> rename({
    required String documentId,
    required String title,
  }) async {
    try {
      final renamed = await _repo.renameDocument(id: documentId, title: title);
      ref.invalidate(documentListProvider);
      ref.invalidate(documentDetailProvider(documentId));
      return renamed;
    } on DocumentRepositoryException catch (error) {
      state = state.copyWith(
        status: DocumentSaveStatus.error,
        errorMessage: error.message,
      );
      return null;
    }
  }

  Future<bool> delete(String documentId) async {
    try {
      await _repo.deleteDocument(documentId);
      if (state.savedDocumentId == documentId) {
        state = const DocumentSaveState();
      }
      ref.invalidate(documentListProvider);
      ref.invalidate(documentDetailProvider(documentId));
      return true;
    } catch (_) {
      state = state.copyWith(
        status: DocumentSaveStatus.error,
        errorMessage: 'Could not delete the document.',
      );
      return false;
    }
  }

  String _defaultTitle(OcrScript script) {
    final stamp = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
    return 'Scan $stamp (${script.label})';
  }
}

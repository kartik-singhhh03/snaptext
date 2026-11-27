import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../database/database_schema.dart';
import '../models/document_page.dart';
import '../models/saved_document.dart';
import '../storage/document_file_storage.dart';
import 'document_repository.dart';

/// SQLite-backed [DocumentRepository] with transactional writes and file copies.
class SqliteDocumentRepository implements DocumentRepository {
  SqliteDocumentRepository({
    required AppDatabase database,
    required DocumentFileStorage fileStorage,
    Uuid? uuid,
  }) : _db = database,
       _files = fileStorage,
       _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final DocumentFileStorage _files;
  final Uuid _uuid;

  @override
  Future<SavedDocument> createDocument({
    required String title,
    required String editedText,
    required String script,
    required List<DocumentPageDraft> pages,
  }) async {
    if (pages.isEmpty) {
      throw const DocumentRepositoryException(
        'A document needs at least one page.',
      );
    }

    final documentId = _uuid.v4();
    final now = DateTime.now().toUtc();

    try {
      final builtPages = <DocumentPage>[];
      for (final draft in pages) {
        String? ownedPath;
        final source = draft.sourceImagePath;
        if (source != null && source.isNotEmpty) {
          ownedPath = await _files.copyImageForDocument(
            documentId: documentId,
            sourcePath: source,
            pageIndex: draft.pageIndex,
          );
        }
        builtPages.add(
          DocumentPage(
            id: _uuid.v4(),
            documentId: documentId,
            pageIndex: draft.pageIndex,
            sourceImagePath: ownedPath,
            recognizedText: draft.recognizedText,
            script: draft.script,
            processedAt: draft.processedAt,
          ),
        );
      }

      final document = SavedDocument(
        id: documentId,
        title: title.trim().isEmpty ? 'Untitled document' : title.trim(),
        editedText: editedText,
        script: script,
        pageCount: builtPages.length,
        createdAt: now.toLocal(),
        updatedAt: now.toLocal(),
      );

      final db = await _db.database;
      await db.transaction((txn) async {
        await txn.insert(DatabaseSchema.documentsTable, document.toMap());
        for (final page in builtPages) {
          await txn.insert(DatabaseSchema.pagesTable, page.toMap());
        }
      });

      return document;
    } catch (error) {
      try {
        await _files.deleteDocumentFiles(documentId);
      } catch (_) {}
      if (error is DocumentRepositoryException) rethrow;
      throw DocumentRepositoryException(
        'Could not save the document. ${error.toString()}',
      );
    }
  }

  @override
  Future<SavedDocument> saveDocumentWithPages({
    required SavedDocument document,
    required List<DocumentPage> pages,
  }) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.insert(
        DatabaseSchema.documentsTable,
        document.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete(
        DatabaseSchema.pagesTable,
        where: 'document_id = ?',
        whereArgs: [document.id],
      );
      for (final page in pages) {
        await txn.insert(DatabaseSchema.pagesTable, page.toMap());
      }
    });
    return document;
  }

  @override
  Future<SavedDocument?> getDocumentById(String id) async {
    final db = await _db.database;
    final rows = await db.query(
      DatabaseSchema.documentsTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return SavedDocument.fromMap(Map<String, Object?>.from(rows.first));
  }

  @override
  Future<List<SavedDocument>> getAllDocuments({
    DocumentSortOrder sort = DocumentSortOrder.newestFirst,
    int? limit,
    int offset = 0,
  }) async {
    final db = await _db.database;
    final rows = await db.query(
      DatabaseSchema.documentsTable,
      orderBy: _orderBy(sort),
      limit: limit,
      offset: offset,
    );
    return rows
        .map((row) => SavedDocument.fromMap(Map<String, Object?>.from(row)))
        .toList(growable: false);
  }

  @override
  Future<List<SavedDocument>> searchDocuments({
    required String query,
    DocumentSortOrder sort = DocumentSortOrder.newestFirst,
    int? limit,
    int offset = 0,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return getAllDocuments(sort: sort, limit: limit, offset: offset);
    }

    final like = '%${_escapeLike(trimmed)}%';
    final db = await _db.database;
    final rows = await db.query(
      DatabaseSchema.documentsTable,
      where: "title LIKE ? ESCAPE '\\' OR edited_text LIKE ? ESCAPE '\\'",
      whereArgs: [like, like],
      orderBy: _orderBy(sort),
      limit: limit,
      offset: offset,
    );
    return rows
        .map((row) => SavedDocument.fromMap(Map<String, Object?>.from(row)))
        .toList(growable: false);
  }

  @override
  Future<SavedDocument> updateDocument({
    required String id,
    String? title,
    String? editedText,
  }) async {
    final existing = await getDocumentById(id);
    if (existing == null) {
      throw const DocumentRepositoryException('Document was not found.');
    }

    final nextTitle = title == null
        ? existing.title
        : (title.trim().isEmpty ? existing.title : title.trim());

    final updated = existing.copyWith(
      title: nextTitle,
      editedText: editedText ?? existing.editedText,
      updatedAt: DateTime.now(),
    );

    final db = await _db.database;
    final count = await db.update(
      DatabaseSchema.documentsTable,
      {
        'title': updated.title,
        'edited_text': updated.editedText,
        'updated_at': updated.updatedAt.toUtc().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count == 0) {
      throw const DocumentRepositoryException('Document was not found.');
    }
    return updated;
  }

  @override
  Future<SavedDocument> renameDocument({
    required String id,
    required String title,
  }) {
    return updateDocument(id: id, title: title);
  }

  @override
  Future<void> deleteDocument(String id) async {
    final db = await _db.database;
    await db.delete(
      DatabaseSchema.documentsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    try {
      await _files.deleteDocumentFiles(id);
    } catch (_) {}
  }

  @override
  Future<void> deleteAllDocuments() async {
    final all = await getAllDocuments();
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.delete(DatabaseSchema.pagesTable);
      await txn.delete(DatabaseSchema.documentsTable);
    });
    for (final doc in all) {
      try {
        await _files.deleteDocumentFiles(doc.id);
      } catch (_) {}
    }
  }

  @override
  Future<List<DocumentPage>> getDocumentPages(String documentId) async {
    final db = await _db.database;
    final rows = await db.query(
      DatabaseSchema.pagesTable,
      where: 'document_id = ?',
      whereArgs: [documentId],
      orderBy: 'page_index ASC',
    );
    return rows
        .map((row) => DocumentPage.fromMap(Map<String, Object?>.from(row)))
        .toList(growable: false);
  }

  String _orderBy(DocumentSortOrder sort) {
    switch (sort) {
      case DocumentSortOrder.newestFirst:
        return 'updated_at DESC';
      case DocumentSortOrder.oldestFirst:
        return 'updated_at ASC';
      case DocumentSortOrder.titleAscending:
        return 'title COLLATE NOCASE ASC';
    }
  }

  String _escapeLike(String input) {
    return input
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
  }
}

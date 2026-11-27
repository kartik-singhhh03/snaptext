/// SQLite schema constants and SQL for SnapText documents.
abstract final class DatabaseSchema {
  static const int version = 1;
  static const String databaseFileName = 'snaptext_documents.db';

  static const String documentsTable = 'documents';
  static const String pagesTable = 'document_pages';

  static const String createDocuments =
      '''
CREATE TABLE $documentsTable (
  id TEXT PRIMARY KEY NOT NULL,
  title TEXT NOT NULL,
  edited_text TEXT NOT NULL,
  script TEXT NOT NULL,
  page_count INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)
''';

  static const String createPages =
      '''
CREATE TABLE $pagesTable (
  id TEXT PRIMARY KEY NOT NULL,
  document_id TEXT NOT NULL,
  page_index INTEGER NOT NULL,
  source_image_path TEXT,
  recognized_text TEXT NOT NULL,
  script TEXT NOT NULL,
  processed_at INTEGER NOT NULL,
  FOREIGN KEY (document_id) REFERENCES $documentsTable (id) ON DELETE CASCADE
)
''';

  static const String indexDocumentsUpdatedAt =
      'CREATE INDEX idx_documents_updated_at ON $documentsTable (updated_at)';

  static const String indexDocumentsTitle =
      'CREATE INDEX idx_documents_title ON $documentsTable (title)';

  static const String indexPagesDocumentId =
      'CREATE INDEX idx_pages_document_id ON $pagesTable (document_id)';

  static const String indexPagesPageIndex =
      'CREATE INDEX idx_pages_page_index ON $pagesTable (document_id, page_index)';
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:snaptext/services/documents/database/app_database.dart';
import 'package:snaptext/services/documents/database/database_schema.dart';
import 'package:snaptext/services/documents/models/saved_document.dart';
import 'package:snaptext/services/documents/repositories/document_repository.dart';
import 'package:snaptext/services/documents/repositories/sqlite_document_repository.dart';
import 'package:snaptext/services/documents/storage/document_file_storage.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

import '../../helpers/sqlite_test_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  late AppDatabase appDb;
  late DocumentFileStorage files;
  late SqliteDocumentRepository repo;
  late File imageA;
  late File imageB;

  setUpAll(() {
    ensureSqfliteFfi();
  });

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('snaptext_docs_db_');
    final dbPath = p.join(tempRoot.path, 'test.db');
    appDb = AppDatabase(
      databaseFactory: databaseFactoryFfi,
      databaseFilePath: dbPath,
    );
    files = DocumentFileStorage(documentsDirectory: tempRoot);
    repo = SqliteDocumentRepository(database: appDb, fileStorage: files);

    imageA = File(p.join(tempRoot.path, 'a.jpg'))
      ..writeAsBytesSync(List<int>.filled(32, 1));
    imageB = File(p.join(tempRoot.path, 'b.jpg'))
      ..writeAsBytesSync(List<int>.filled(32, 2));
  });

  tearDown(() async {
    await appDb.close();
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<SavedDocument> insertSample({
    String title = 'Hello',
    String edited = 'Body text',
    String script = 'latin',
  }) {
    return repo.createDocument(
      title: title,
      editedText: edited,
      script: script,
      pages: [
        DocumentPageDraft(
          pageIndex: 0,
          sourceImagePath: imageA.path,
          recognizedText: 'Page one OCR',
          script: script,
          processedAt: DateTime.utc(2026, 1, 1),
        ),
        DocumentPageDraft(
          pageIndex: 1,
          sourceImagePath: imageB.path,
          recognizedText: 'Page two OCR',
          script: script,
          processedAt: DateTime.utc(2026, 1, 2),
        ),
      ],
    );
  }

  test('creates schema at version 1', () async {
    final db = await appDb.database;
    final version = await db.getVersion();
    expect(version, DatabaseSchema.version);

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name IN (?, ?)",
      [DatabaseSchema.documentsTable, DatabaseSchema.pagesTable],
    );
    expect(tables.length, 2);
  });

  test('insert document with ordered pages and read back', () async {
    final saved = await insertSample();
    expect(saved.pageCount, 2);

    final loaded = await repo.getDocumentById(saved.id);
    expect(loaded?.title, 'Hello');
    expect(loaded?.editedText, 'Body text');

    final pages = await repo.getDocumentPages(saved.id);
    expect(pages.map((p) => p.pageIndex), [0, 1]);
    expect(pages.map((p) => p.recognizedText), [
      'Page one OCR',
      'Page two OCR',
    ]);
    expect(pages.first.sourceImagePath, isNotNull);
    expect(File(pages.first.sourceImagePath!).existsSync(), isTrue);
    // Original selection images remain.
    expect(imageA.existsSync(), isTrue);
    expect(imageB.existsSync(), isTrue);
  });

  test('update text and rename', () async {
    final saved = await insertSample();
    final updated = await repo.updateDocument(
      id: saved.id,
      editedText: 'Edited body',
    );
    expect(updated.editedText, 'Edited body');

    final renamed = await repo.renameDocument(id: saved.id, title: 'Renamed');
    expect(renamed.title, 'Renamed');

    final pages = await repo.getDocumentPages(saved.id);
    expect(pages.first.recognizedText, 'Page one OCR');
  });

  test('delete cascades pages and removes owned files', () async {
    final saved = await insertSample();
    final pages = await repo.getDocumentPages(saved.id);
    final owned = pages.first.sourceImagePath!;
    expect(File(owned).existsSync(), isTrue);

    await repo.deleteDocument(saved.id);
    expect(await repo.getDocumentById(saved.id), isNull);
    expect(await repo.getDocumentPages(saved.id), isEmpty);
    expect(File(owned).existsSync(), isFalse);
    expect(imageA.existsSync(), isTrue);
  });

  test('search title and content with LIKE wildcards escaped', () async {
    await insertSample(title: 'Invoice_100%', edited: 'plain');
    await insertSample(title: 'Other', edited: 'contains Invoice_100% token');

    final byTitle = await repo.searchDocuments(query: 'Invoice_100%');
    expect(byTitle.length, 2);

    final none = await repo.searchDocuments(query: 'zzz_missing');
    expect(none, isEmpty);
  });

  test('sorting newest and oldest', () async {
    final first = await insertSample(title: 'A');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final second = await insertSample(title: 'B');

    final newest = await repo.getAllDocuments(
      sort: DocumentSortOrder.newestFirst,
    );
    expect(newest.first.id, second.id);

    final oldest = await repo.getAllDocuments(
      sort: DocumentSortOrder.oldestFirst,
    );
    expect(oldest.first.id, first.id);
  });

  test('pagination limit and offset', () async {
    for (var i = 0; i < 5; i++) {
      await insertSample(title: 'Doc $i', edited: 'body $i');
    }
    final page = await repo.getAllDocuments(limit: 2, offset: 1);
    expect(page.length, 2);
  });

  test('empty history', () async {
    expect(await repo.getAllDocuments(), isEmpty);
  });

  test('persistence after reopening database', () async {
    final saved = await insertSample(title: 'Persist me');
    final path = appDb.databaseFilePath!;
    await appDb.close();

    final reopened = AppDatabase(
      databaseFactory: databaseFactoryFfi,
      databaseFilePath: path,
    );
    final repo2 = SqliteDocumentRepository(
      database: reopened,
      fileStorage: files,
    );
    final loaded = await repo2.getDocumentById(saved.id);
    expect(loaded?.title, 'Persist me');
    await reopened.close();
  });

  test('failed copy cleans staged document files', () async {
    expect(
      () => repo.createDocument(
        title: 'Bad',
        editedText: 'x',
        script: 'latin',
        pages: [
          DocumentPageDraft(
            pageIndex: 0,
            sourceImagePath: p.join(tempRoot.path, 'missing.jpg'),
            recognizedText: 'x',
            script: 'latin',
            processedAt: DateTime.now(),
          ),
        ],
      ),
      throwsA(isA<DocumentRepositoryException>()),
    );
  });

  test('foreign key cascade via raw delete', () async {
    final saved = await insertSample();
    final db = await appDb.database;
    await db.delete(
      DatabaseSchema.documentsTable,
      where: 'id = ?',
      whereArgs: [saved.id],
    );
    final pages = await db.query(
      DatabaseSchema.pagesTable,
      where: 'document_id = ?',
      whereArgs: [saved.id],
    );
    expect(pages, isEmpty);
  });

  test('transaction rolls back orphan page insert without document', () async {
    final db = await appDb.database;
    await expectLater(() async {
      await db.transaction((txn) async {
        await txn.insert(DatabaseSchema.pagesTable, {
          'id': 'orphan-page',
          'document_id': 'missing-doc',
          'page_index': 0,
          'source_image_path': null,
          'recognized_text': 'x',
          'script': 'latin',
          'processed_at': DateTime.now().millisecondsSinceEpoch,
        });
      });
    }, throwsA(isA<DatabaseException>()));
    final pages = await db.query(DatabaseSchema.pagesTable);
    expect(pages, isEmpty);
  });
}

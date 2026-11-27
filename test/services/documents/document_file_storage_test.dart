import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:snaptext/services/documents/storage/document_file_storage.dart';

void main() {
  late Directory tempRoot;
  late DocumentFileStorage storage;
  late File source;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('snaptext_doc_files_');
    storage = DocumentFileStorage(documentsDirectory: tempRoot);
    source = File(p.join(tempRoot.path, 'source.jpg'))
      ..writeAsBytesSync(List<int>.filled(16, 9));
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test('copyImageForDocument creates unique owned path', () async {
    final a = await storage.copyImageForDocument(
      documentId: 'doc-1',
      sourcePath: source.path,
      pageIndex: 0,
    );
    final b = await storage.copyImageForDocument(
      documentId: 'doc-1',
      sourcePath: source.path,
      pageIndex: 1,
    );
    expect(a, isNot(b));
    expect(File(a).existsSync(), isTrue);
    expect(File(b).existsSync(), isTrue);
    expect(source.existsSync(), isTrue);
    expect(await storage.documentFilesExist('doc-1'), isTrue);
  });

  test('deleteDocumentFiles removes owned directory only', () async {
    final owned = await storage.copyImageForDocument(
      documentId: 'doc-2',
      sourcePath: source.path,
      pageIndex: 0,
    );
    await storage.deleteDocumentFiles('doc-2');
    expect(File(owned).existsSync(), isFalse);
    expect(source.existsSync(), isTrue);
    expect(await storage.documentFilesExist('doc-2'), isFalse);
  });

  test('missing source throws', () async {
    expect(
      () => storage.copyImageForDocument(
        documentId: 'doc-3',
        sourcePath: p.join(tempRoot.path, 'nope.jpg'),
        pageIndex: 0,
      ),
      throwsA(isA<FileSystemException>()),
    );
  });

  test('rejects unsafe document ids', () {
    expect(
      () => storage.copyImageForDocument(
        documentId: '../escape',
        sourcePath: source.path,
        pageIndex: 0,
      ),
      throwsA(isA<ArgumentError>()),
    );
  });
}

import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Document-owned image files under SnapText/documents/{documentId}/pages/.
class DocumentFileStorage {
  DocumentFileStorage({this.documentsDirectory, Random? random})
    : _random = random ?? Random();

  /// App documents root override for tests.
  Directory? documentsDirectory;
  final Random _random;

  static const String documentsRelativeRoot = 'SnapText/documents';

  Future<Directory> _appDocuments() async {
    final docs = documentsDirectory ?? await getApplicationDocumentsDirectory();
    documentsDirectory = docs;
    return docs;
  }

  Future<Directory> documentPagesDirectory(String documentId) async {
    _assertSafeDocumentId(documentId);
    final root = await _appDocuments();
    final dir = Directory(
      p.join(root.path, documentsRelativeRoot, documentId, 'pages'),
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Copies [sourcePath] into the document pages folder. Returns owned path.
  Future<String> copyImageForDocument({
    required String documentId,
    required String sourcePath,
    required int pageIndex,
  }) async {
    _assertSafeDocumentId(documentId);
    if (pageIndex < 0) {
      throw ArgumentError.value(pageIndex, 'pageIndex');
    }

    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('Source image missing', sourcePath);
    }

    final dir = await documentPagesDirectory(documentId);
    final ext = p.extension(sourcePath).toLowerCase();
    final safeExt = ext.isEmpty ? '.jpg' : ext;
    final name =
        'page_${pageIndex.toString().padLeft(3, '0')}_${DateTime.now().toUtc().microsecondsSinceEpoch}_${_random.nextInt(1 << 32)}$safeExt';
    final destination = p.join(dir.path, name);

    // Prevent path traversal: destination must stay under pages dir.
    final resolvedDest = p.normalize(destination);
    final resolvedDir = p.normalize(dir.path);
    if (!p.isWithin(resolvedDir, resolvedDest) && resolvedDest != resolvedDir) {
      throw StateError('Refusing to write outside document pages directory.');
    }

    await source.copy(resolvedDest);
    return resolvedDest;
  }

  Future<void> deleteDocumentFiles(String documentId) async {
    _assertSafeDocumentId(documentId);
    final root = await _appDocuments();
    final dir = Directory(p.join(root.path, documentsRelativeRoot, documentId));
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  Future<bool> documentFilesExist(String documentId) async {
    _assertSafeDocumentId(documentId);
    final root = await _appDocuments();
    final dir = Directory(p.join(root.path, documentsRelativeRoot, documentId));
    return dir.exists();
  }

  void _assertSafeDocumentId(String documentId) {
    if (documentId.isEmpty ||
        documentId.contains('..') ||
        documentId.contains('/') ||
        documentId.contains(r'\') ||
        documentId.contains('\x00')) {
      throw ArgumentError.value(documentId, 'documentId', 'Unsafe document id');
    }
  }
}

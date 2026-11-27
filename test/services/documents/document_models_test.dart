import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/documents/models/document_page.dart';
import 'package:snaptext/services/documents/models/saved_document.dart';

void main() {
  test('SavedDocument map round-trip', () {
    final doc = SavedDocument(
      id: 'id-1',
      title: 'Title',
      editedText: 'नमस्ते Hello',
      script: 'devanagari',
      pageCount: 2,
      createdAt: DateTime.utc(2026, 2, 1, 10),
      updatedAt: DateTime.utc(2026, 2, 2, 11),
    );
    final restored = SavedDocument.fromMap(doc.toMap());
    expect(restored.id, doc.id);
    expect(restored.editedText, 'नमस्ते Hello');
    expect(restored.pageCount, 2);
    expect(restored.textPreview.contains('नमस्ते'), isTrue);
  });

  test('DocumentPage validates index and maps', () {
    final page = DocumentPage(
      id: 'p1',
      documentId: 'd1',
      pageIndex: 0,
      sourceImagePath: '/tmp/a.jpg',
      recognizedText: 'OCR',
      script: 'latin',
      processedAt: DateTime.utc(2026, 1, 1),
    );
    final restored = DocumentPage.fromMap(page.toMap());
    expect(restored.pageIndex, 0);
    expect(restored.recognizedText, 'OCR');

    expect(
      () => DocumentPage.fromMap({...page.toMap(), 'page_index': -1}),
      throwsA(isA<FormatException>()),
    );
  });
}

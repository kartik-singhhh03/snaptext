/// One OCR page belonging to a [SavedDocument].
class DocumentPage {
  const DocumentPage({
    required this.id,
    required this.documentId,
    required this.pageIndex,
    required this.sourceImagePath,
    required this.recognizedText,
    required this.script,
    required this.processedAt,
  }) : assert(pageIndex >= 0, 'pageIndex must be >= 0');

  final String id;
  final String documentId;
  final int pageIndex;

  /// Document-owned image path; may be null if copy failed or file removed.
  final String? sourceImagePath;
  final String recognizedText;
  final String script;
  final DateTime processedAt;

  DocumentPage copyWith({
    String? id,
    String? documentId,
    int? pageIndex,
    String? sourceImagePath,
    bool clearSourceImagePath = false,
    String? recognizedText,
    String? script,
    DateTime? processedAt,
  }) {
    return DocumentPage(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      pageIndex: pageIndex ?? this.pageIndex,
      sourceImagePath: clearSourceImagePath
          ? null
          : (sourceImagePath ?? this.sourceImagePath),
      recognizedText: recognizedText ?? this.recognizedText,
      script: script ?? this.script,
      processedAt: processedAt ?? this.processedAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'document_id': documentId,
    'page_index': pageIndex,
    'source_image_path': sourceImagePath,
    'recognized_text': recognizedText,
    'script': script,
    'processed_at': processedAt.toUtc().millisecondsSinceEpoch,
  };

  factory DocumentPage.fromMap(Map<String, Object?> map) {
    final index = map['page_index']! as int;
    if (index < 0) {
      throw FormatException('Invalid page_index: $index');
    }
    return DocumentPage(
      id: map['id']! as String,
      documentId: map['document_id']! as String,
      pageIndex: index,
      sourceImagePath: map['source_image_path'] as String?,
      recognizedText: map['recognized_text']! as String,
      script: map['script']! as String,
      processedAt: DateTime.fromMillisecondsSinceEpoch(
        map['processed_at']! as int,
        isUtc: true,
      ).toLocal(),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentPage &&
        other.id == id &&
        other.documentId == documentId &&
        other.pageIndex == pageIndex &&
        other.sourceImagePath == sourceImagePath &&
        other.recognizedText == recognizedText &&
        other.script == script &&
        other.processedAt == processedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    documentId,
    pageIndex,
    sourceImagePath,
    recognizedText,
    script,
    processedAt,
  );
}

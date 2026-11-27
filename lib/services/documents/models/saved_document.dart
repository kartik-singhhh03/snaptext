/// Lightweight immutable document metadata + edited body.
class SavedDocument {
  const SavedDocument({
    required this.id,
    required this.title,
    required this.editedText,
    required this.script,
    required this.pageCount,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String editedText;
  final String script;
  final int pageCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Short preview for history cards (no full body required).
  String get textPreview {
    final trimmed = editedText.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.isEmpty) return 'No text';
    if (trimmed.length <= 120) return trimmed;
    return '${trimmed.substring(0, 117)}…';
  }

  SavedDocument copyWith({
    String? id,
    String? title,
    String? editedText,
    String? script,
    int? pageCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SavedDocument(
      id: id ?? this.id,
      title: title ?? this.title,
      editedText: editedText ?? this.editedText,
      script: script ?? this.script,
      pageCount: pageCount ?? this.pageCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'edited_text': editedText,
    'script': script,
    'page_count': pageCount,
    'created_at': createdAt.toUtc().millisecondsSinceEpoch,
    'updated_at': updatedAt.toUtc().millisecondsSinceEpoch,
  };

  factory SavedDocument.fromMap(Map<String, Object?> map) {
    return SavedDocument(
      id: map['id']! as String,
      title: map['title']! as String,
      editedText: map['edited_text']! as String,
      script: map['script']! as String,
      pageCount: map['page_count']! as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at']! as int,
        isUtc: true,
      ).toLocal(),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        map['updated_at']! as int,
        isUtc: true,
      ).toLocal(),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SavedDocument &&
        other.id == id &&
        other.title == title &&
        other.editedText == editedText &&
        other.script == script &&
        other.pageCount == pageCount &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    editedText,
    script,
    pageCount,
    createdAt,
    updatedAt,
  );
}

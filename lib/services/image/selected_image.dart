/// Lightweight immutable metadata for a permanently stored image.
///
/// Bytes are never held in Riverpod state — only paths and metadata.
class SelectedImage {
  const SelectedImage({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.createdAt,
  });

  final String id;
  final String filePath;
  final String fileName;
  final int fileSizeBytes;
  final DateTime createdAt;

  String get formattedSize {
    if (fileSizeBytes < 1024) {
      return '$fileSizeBytes B';
    }
    final kb = fileSizeBytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(1)} KB';
    }
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(1)} MB';
  }

  SelectedImage copyWith({
    String? id,
    String? filePath,
    String? fileName,
    int? fileSizeBytes,
    DateTime? createdAt,
  }) {
    return SelectedImage(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'filePath': filePath,
    'fileName': fileName,
    'fileSizeBytes': fileSizeBytes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory SelectedImage.fromJson(Map<String, Object?> json) {
    return SelectedImage(
      id: json['id']! as String,
      filePath: json['filePath']! as String,
      fileName: json['fileName']! as String,
      fileSizeBytes: json['fileSizeBytes']! as int,
      createdAt: DateTime.parse(json['createdAt']! as String),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SelectedImage &&
        other.id == id &&
        other.filePath == filePath &&
        other.fileName == fileName &&
        other.fileSizeBytes == fileSizeBytes &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode =>
      Object.hash(id, filePath, fileName, fileSizeBytes, createdAt);

  @override
  String toString() =>
      'SelectedImage(id: $id, fileName: $fileName, size: $fileSizeBytes)';
}

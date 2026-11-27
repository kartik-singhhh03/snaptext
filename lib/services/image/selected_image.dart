/// Lightweight immutable metadata for a permanently stored image.
///
/// Bytes are never held in Riverpod state — only paths and metadata.
class SelectedImage {
  SelectedImage({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.fileSizeBytes,
    required this.createdAt,
    String? originalFilePath,
    this.rotationQuarterTurns = 0,
  }) : originalFilePath = originalFilePath ?? filePath;

  final String id;

  /// Path used for preview + OCR (may be a rotated working copy).
  final String filePath;

  final String fileName;
  final int fileSizeBytes;
  final DateTime createdAt;

  /// Immutable import path.
  final String originalFilePath;

  /// Clockwise quarter turns applied relative to [sourcePath] (0–3).
  final int rotationQuarterTurns;

  String get sourcePath => originalFilePath;

  bool get isRotatedDerivative =>
      rotationQuarterTurns % 4 != 0 && filePath != originalFilePath;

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
    String? originalFilePath,
    int? rotationQuarterTurns,
  }) {
    return SelectedImage(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      createdAt: createdAt ?? this.createdAt,
      originalFilePath: originalFilePath ?? this.originalFilePath,
      rotationQuarterTurns: rotationQuarterTurns ?? this.rotationQuarterTurns,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'filePath': filePath,
    'fileName': fileName,
    'fileSizeBytes': fileSizeBytes,
    'createdAt': createdAt.toIso8601String(),
    'originalFilePath': originalFilePath,
    'rotationQuarterTurns': rotationQuarterTurns,
  };

  factory SelectedImage.fromJson(Map<String, Object?> json) {
    final path = json['filePath']! as String;
    return SelectedImage(
      id: json['id']! as String,
      filePath: path,
      fileName: json['fileName']! as String,
      fileSizeBytes: json['fileSizeBytes']! as int,
      createdAt: DateTime.parse(json['createdAt']! as String),
      originalFilePath: json['originalFilePath'] as String? ?? path,
      rotationQuarterTurns: (json['rotationQuarterTurns'] as int?) ?? 0,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SelectedImage &&
        other.id == id &&
        other.filePath == filePath &&
        other.fileName == fileName &&
        other.fileSizeBytes == fileSizeBytes &&
        other.createdAt == createdAt &&
        other.originalFilePath == originalFilePath &&
        other.rotationQuarterTurns == rotationQuarterTurns;
  }

  @override
  int get hashCode => Object.hash(
    id,
    filePath,
    fileName,
    fileSizeBytes,
    createdAt,
    originalFilePath,
    rotationQuarterTurns,
  );

  @override
  String toString() =>
      'SelectedImage(id: $id, fileName: $fileName, rot: $rotationQuarterTurns)';
}
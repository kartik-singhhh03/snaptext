/// Typed failures from the OCR layer.
sealed class OcrException implements Exception {
  const OcrException(this.message);
  final String message;

  @override
  String toString() => message;
}

class OcrMissingFileException extends OcrException {
  const OcrMissingFileException(String path)
    : super('Image file was not found: $path');
}

class OcrInvalidImageException extends OcrException {
  const OcrInvalidImageException(String path)
    : super('The file is not a readable image: $path');
}

class OcrUnsupportedScriptException extends OcrException {
  const OcrUnsupportedScriptException(String script)
    : super(
        '$script recognition is not available on this platform. '
        'On iOS, only Latin script OCR is supported in this release.',
      );
}

class OcrProcessingException extends OcrException {
  const OcrProcessingException(String details)
    : super('Text recognition failed: $details');
}

class OcrCancelledException extends OcrException {
  const OcrCancelledException() : super('Text recognition was cancelled.');
}

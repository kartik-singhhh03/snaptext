/// Typed failures from the OCR layer.
sealed class OcrException implements Exception {
  const OcrException(this.message);
  final String message;

  @override
  String toString() => message;
}

class OcrMissingFileException extends OcrException {
  const OcrMissingFileException(String path)
    : super('The selected image file is missing or was moved.');
}

class OcrInvalidImageException extends OcrException {
  const OcrInvalidImageException(String path)
    : super('The selected file is empty or not a readable image.');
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
    : super(
        'Text recognition failed. Try another image or script, '
        'or check that the image is clear and readable.',
      );
}

class OcrCancelledException extends OcrException {
  const OcrCancelledException() : super('Text recognition was cancelled.');
}

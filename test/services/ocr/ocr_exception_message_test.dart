import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/ocr/ocr_exception.dart';

void main() {
  test('user-facing OCR exceptions omit raw filesystem paths', () {
    expect(
      const OcrMissingFileException(r'D:\secret\path.jpg').message.contains(r'D:\'),
      isFalse,
    );
    expect(
      const OcrInvalidImageException(r'/tmp/x.jpg').message.contains('/tmp'),
      isFalse,
    );
    expect(
      const OcrProcessingException('Native boom at /data/user/0/x').message
          .contains('/data/user'),
      isFalse,
    );
  });
}
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/ocr/fake_ocr_service.dart';
import 'package:snaptext/services/ocr/ocr_exception.dart';
import 'package:snaptext/services/ocr/ocr_script.dart';

void main() {
  late Directory tempDir;
  late File imageFile;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('snaptext_ocr_');
    imageFile = File('${tempDir.path}${Platform.pathSeparator}sample.jpg');
    await imageFile.writeAsBytes([0xFF, 0xD8, 0xFF, 0xD9]);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('recognize returns mapped text for existing file', () async {
    final service = FakeOcrService(responses: {imageFile.path: 'Hello world'});

    final result = await service.recognize(
      imagePath: imageFile.path,
      script: OcrScript.latin,
    );

    expect(result.fullText, 'Hello world');
    expect(result.script, OcrScript.latin);
    expect(result.blocks, isNotEmpty);
    expect(result.blocks.first.lines.single.text, 'Hello world');
  });

  test('missing file throws OcrMissingFileException', () async {
    final service = FakeOcrService();
    expect(
      () => service.recognize(
        imagePath: '${tempDir.path}${Platform.pathSeparator}missing.jpg',
        script: OcrScript.latin,
      ),
      throwsA(isA<OcrMissingFileException>()),
    );
  });

  test('unsupported script throws OcrUnsupportedScriptException', () async {
    final service = FakeOcrService(supported: const [OcrScript.latin]);
    expect(
      () => service.recognize(
        imagePath: imageFile.path,
        script: OcrScript.devanagari,
      ),
      throwsA(isA<OcrUnsupportedScriptException>()),
    );
  });

  test('emptyPaths yields empty fullText', () async {
    final service = FakeOcrService(emptyPaths: {imageFile.path});
    final result = await service.recognize(
      imagePath: imageFile.path,
      script: OcrScript.latin,
    );
    expect(result.isEmpty, isTrue);
    expect(result.blocks, isEmpty);
  });

  test(
    'corrupt/processing failures surface as OcrProcessingException',
    () async {
      final service = FakeOcrService(
        throwOnPath: (path, script) =>
            const OcrProcessingException('decode failed'),
      );
      expect(
        () => service.recognize(
          imagePath: imageFile.path,
          script: OcrScript.latin,
        ),
        throwsA(isA<OcrProcessingException>()),
      );
    },
  );
}

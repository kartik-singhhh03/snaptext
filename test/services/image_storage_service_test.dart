import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:snaptext/services/image/image_storage_service.dart';

void main() {
  late Directory tempRoot;
  late ImageStorageService storage;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('snaptext_storage_');
    storage = ImageStorageService(documentsDirectory: tempRoot);
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test('generateUniqueFileName preserves extension', () {
    final name = ImageStorageService.generateUniqueFileName(
      originalName: 'scan.PNG',
      timestampMicros: 123,
      randomSuffix: 99,
    );
    expect(name, '123_99.png');
  });

  test('generateUniqueFileName defaults missing extension to jpg', () {
    final name = ImageStorageService.generateUniqueFileName(
      originalName: 'noext',
      timestampMicros: 1,
      randomSuffix: 2,
    );
    expect(name, '1_2.jpg');
  });

  test('saveImagePermanently copies into SnapText/selected_images', () async {
    final source = File(p.join(tempRoot.path, 'source.jpg'));
    await source.writeAsBytes(List<int>.filled(64, 7));

    final path = await storage.saveImagePermanently(XFile(source.path));
    expect(await File(path).exists(), isTrue);
    expect(path.contains('SnapText'), isTrue);
    expect(path.contains('selected_images'), isTrue);
    expect(await storage.fileSizeBytes(path), 64);
  });

  test('deleteImage removes existing files and ignores missing ones', () async {
    final source = File(p.join(tempRoot.path, 'to_delete.jpg'));
    await source.writeAsBytes(const [1, 2, 3]);
    final path = await storage.saveImagePermanently(XFile(source.path));

    await storage.deleteImage(path);
    expect(await File(path).exists(), isFalse);

    await storage.deleteImage(path); // missing — should not throw
  });

  test('deleteAllTemporarySelections clears directory contents', () async {
    final source = File(p.join(tempRoot.path, 'batch.jpg'));
    await source.writeAsBytes(const [9, 9, 9]);
    final path = await storage.saveImagePermanently(XFile(source.path));
    expect(await File(path).exists(), isTrue);

    await storage.deleteAllTemporarySelections();
    expect(await File(path).exists(), isFalse);
  });
}

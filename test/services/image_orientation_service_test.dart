import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:snaptext/services/image/image_orientation_service.dart';

void main() {
  const service = ImageOrientationService();

  test('normalizeQuarterTurns wraps values', () {
    expect(ImageOrientationService.normalizeQuarterTurns(4), 0);
    expect(ImageOrientationService.normalizeQuarterTurns(5), 1);
    expect(ImageOrientationService.normalizeQuarterTurns(-1), 3);
  });

  test('writeRotatedWorkingCopy preserves original and writes derivative',
      () async {
    final dir = await Directory.systemTemp.createTemp('snaptext_rot_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    final original = File(p.join(dir.path, 'doc.jpg'));
    final seed = img.Image(width: 40, height: 20);
    img.fill(seed, color: img.ColorRgb8(255, 0, 0));
    img.fillRect(
      seed,
      x1: 0,
      y1: 0,
      x2: 10,
      y2: 20,
      color: img.ColorRgb8(0, 255, 0),
    );
    await original.writeAsBytes(img.encodeJpg(seed, quality: 95));
    final originalBytes = await original.readAsBytes();

    final rotated = await service.writeRotatedWorkingCopy(
      originalPath: original.path,
      quarterTurns: 1,
    );
    expect(rotated.path, isNot(original.path));
    expect(await original.exists(), isTrue);
    expect(await rotated.exists(), isTrue);
    expect(await original.readAsBytes(), originalBytes);

    final decoded = img.decodeImage(await rotated.readAsBytes())!;
    expect(decoded.width, 20);
    expect(decoded.height, 40);

    final restored = await service.writeRotatedWorkingCopy(
      originalPath: original.path,
      quarterTurns: 0,
      existingWorkingPath: rotated.path,
    );
    expect(restored.path, original.path);
    expect(await File(rotated.path).exists(), isFalse);
  });

  test('transformPixels returns null for garbage bytes', () {
    expect(
      service.transformPixels(Uint8List.fromList([1, 2, 3]), quarterTurns: 1),
      isNull,
    );
  });
}
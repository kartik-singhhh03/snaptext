import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/image/selected_image.dart';

void main() {
  group('SelectedImage', () {
    test('serializes and deserializes safely', () {
      final image = SelectedImage(
        id: 'abc',
        filePath: '/tmp/abc.jpg',
        fileName: 'abc.jpg',
        fileSizeBytes: 2048,
        createdAt: DateTime.utc(2026, 1, 2, 3, 4, 5),
      );

      final restored = SelectedImage.fromJson(image.toJson());
      expect(restored, image);
      expect(restored.formattedSize, '2.0 KB');
    });

    test('formats megabyte sizes', () {
      final image = SelectedImage(
        id: 'big',
        filePath: '/tmp/big.jpg',
        fileName: 'big.jpg',
        fileSizeBytes: 2 * 1024 * 1024,
        createdAt: DateTime.utc(2026, 1, 1),
      );
      expect(image.formattedSize, '2.0 MB');
    });

    test('copyWith preserves untouched fields', () {
      final image = SelectedImage(
        id: '1',
        filePath: '/a.jpg',
        fileName: 'a.jpg',
        fileSizeBytes: 10,
        createdAt: DateTime.utc(2026, 1, 1),
      );
      final copy = image.copyWith(fileName: 'b.jpg');
      expect(copy.fileName, 'b.jpg');
      expect(copy.id, '1');
      expect(copy.filePath, '/a.jpg');
    });
  });
}

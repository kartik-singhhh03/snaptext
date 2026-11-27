import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/export/pdf_coordinate_mapper.dart';

void main() {
  group('PdfCoordinateMapper.fittedImageRect', () {
    test('letterboxes portrait image in landscape viewport', () {
      final placed = PdfCoordinateMapper.fittedImageRect(
        imageSize: const Size(100, 200),
        viewport: const Rect.fromLTWH(0, 0, 400, 200),
      );
      expect(placed.height, 200);
      expect(placed.width, 100);
      expect(placed.left, 150);
      expect(placed.top, 0);
    });

    test('letterboxes landscape image in portrait viewport', () {
      final placed = PdfCoordinateMapper.fittedImageRect(
        imageSize: const Size(200, 100),
        viewport: const Rect.fromLTWH(18, 18, 200, 400),
      );
      expect(placed.width, 200);
      expect(placed.height, 100);
      expect(placed.left, 18);
      expect(placed.top, 18 + 150);
    });
  });

  group('PdfCoordinateMapper.imageBoxToPdf', () {
    test('maps pixel box linearly into placed image rect', () {
      const imageSize = Size(1000, 2000);
      const placed = Rect.fromLTWH(10, 20, 100, 200);
      final pdf = PdfCoordinateMapper.imageBoxToPdf(
        imageBox: const Rect.fromLTWH(100, 400, 50, 40),
        imageSize: imageSize,
        placedImageRect: placed,
      );
      expect(pdf.left, closeTo(10 + 10, 0.001));
      expect(pdf.top, closeTo(20 + 40, 0.001));
      expect(pdf.width, closeTo(5, 0.001));
      expect(pdf.height, closeTo(4, 0.001));
    });

    test('handles multi-column boxes independently', () {
      const imageSize = Size(800, 1000);
      const placed = Rect.fromLTWH(0, 0, 400, 500);
      final qNo = PdfCoordinateMapper.imageBoxToPdf(
        imageBox: const Rect.fromLTWH(40, 100, 60, 30),
        imageSize: imageSize,
        placedImageRect: placed,
      );
      final co = PdfCoordinateMapper.imageBoxToPdf(
        imageBox: const Rect.fromLTWH(620, 100, 80, 30),
        imageSize: imageSize,
        placedImageRect: placed,
      );
      expect(qNo.left, lessThan(co.left));
      expect(qNo.top, closeTo(co.top, 0.001));
      expect(co.left, greaterThan(300));
    });
  });

  group('PdfCoordinateMapper.croppedImageBoxToPdf', () {
    test('applies crop origin before mapping', () {
      const placed = Rect.fromLTWH(0, 0, 200, 200);
      final pdf = PdfCoordinateMapper.croppedImageBoxToPdf(
        imageBox: const Rect.fromLTWH(150, 250, 40, 20),
        cropOrigin: const Offset(100, 200),
        croppedImageSize: const Size(400, 400),
        placedImageRect: placed,
      );
      expect(pdf.left, closeTo(25, 0.001));
      expect(pdf.top, closeTo(25, 0.001));
      expect(pdf.width, closeTo(20, 0.001));
      expect(pdf.height, closeTo(10, 0.001));
    });
  });

  group('PdfCoordinateMapper.scaleBoxForPreparedImage', () {
    test('scales boxes when image is downscaled', () {
      final scaled = PdfCoordinateMapper.scaleBoxForPreparedImage(
        sourceBox: const Rect.fromLTWH(100, 200, 50, 40),
        sourceSize: const Size(4000, 4000),
        preparedSize: const Size(2000, 2000),
      );
      expect(scaled.left, 50);
      expect(scaled.top, 100);
      expect(scaled.width, 25);
      expect(scaled.height, 20);
    });
  });

  test('fontSizeForBox uses box height with minimum', () {
    expect(
      PdfCoordinateMapper.fontSizeForBox(const Rect.fromLTWH(0, 0, 100, 20)),
      closeTo(18, 0.001),
    );
    expect(
      PdfCoordinateMapper.fontSizeForBox(const Rect.fromLTWH(0, 0, 10, 2)),
      4,
    );
  });
}

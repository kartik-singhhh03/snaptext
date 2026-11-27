import 'dart:math';
import 'dart:ui';

/// Maps OCR image-pixel boxes into PDF page widget coordinates (top-left origin).
///
/// Assumes [imageBox] is in the same upright pixel space as the image that will
/// be embedded (after EXIF bake / working-copy rotation).
abstract final class PdfCoordinateMapper {
  /// Letterboxed destination for [imageSize] inside [viewport].
  static Rect fittedImageRect({
    required Size imageSize,
    required Rect viewport,
  }) {
    if (imageSize.width <= 0 || imageSize.height <= 0) return viewport;
    final scale = min(
      viewport.width / imageSize.width,
      viewport.height / imageSize.height,
    );
    final w = imageSize.width * scale;
    final h = imageSize.height * scale;
    final left = viewport.left + (viewport.width - w) / 2;
    final top = viewport.top + (viewport.height - h) / 2;
    return Rect.fromLTWH(left, top, w, h);
  }

  /// Maps one OCR box from image pixels into [placedImageRect] PDF points.
  static Rect imageBoxToPdf({
    required Rect imageBox,
    required Size imageSize,
    required Rect placedImageRect,
  }) {
    if (imageSize.width <= 0 || imageSize.height <= 0) {
      return Rect.fromLTWH(placedImageRect.left, placedImageRect.top, 0, 0);
    }
    final sx = placedImageRect.width / imageSize.width;
    final sy = placedImageRect.height / imageSize.height;
    return Rect.fromLTWH(
      placedImageRect.left + imageBox.left * sx,
      placedImageRect.top + imageBox.top * sy,
      max(0.0, imageBox.width * sx),
      max(0.0, imageBox.height * sy),
    );
  }

  /// Applies crop offset then maps into the placed image rect.
  ///
  /// [cropOrigin] is the top-left of the cropped region in the pre-crop image.
  static Rect croppedImageBoxToPdf({
    required Rect imageBox,
    required Offset cropOrigin,
    required Size croppedImageSize,
    required Rect placedImageRect,
  }) {
    final shifted = imageBox.shift(-cropOrigin);
    return imageBoxToPdf(
      imageBox: shifted,
      imageSize: croppedImageSize,
      placedImageRect: placedImageRect,
    );
  }

  /// Scales boxes when the embedded image was downscaled from [sourceSize]
  /// to [preparedSize] (uniform edge clamp).
  static Rect scaleBoxForPreparedImage({
    required Rect sourceBox,
    required Size sourceSize,
    required Size preparedSize,
  }) {
    if (sourceSize.width <= 0 || sourceSize.height <= 0) return sourceBox;
    final sx = preparedSize.width / sourceSize.width;
    final sy = preparedSize.height / sourceSize.height;
    return Rect.fromLTWH(
      sourceBox.left * sx,
      sourceBox.top * sy,
      sourceBox.width * sx,
      sourceBox.height * sy,
    );
  }

  /// Suggested invisible-text font size from a mapped PDF box height.
  static double fontSizeForBox(Rect pdfBox) {
    return max(4.0, pdfBox.height * 0.9);
  }
}

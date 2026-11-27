import 'dart:math';
import 'dart:ui';

/// Maps OCR boxes from source image space into a fitted display rect.
///
/// Supports quarter-turn rotation applied to the *display* of the source
/// (0/90/180/270). Does not invent word boxes when only line boxes exist.
abstract final class GeometryMapping {
  /// Maps [sourceBox] (image coordinates) into [displayRect] after rotation.
  static Rect mapBoxToDisplay({
    required Rect sourceBox,
    required Size sourceSize,
    required Rect displayRect,
    int quarterTurns = 0,
  }) {
    final turns = ((quarterTurns % 4) + 4) % 4;
    final rotatedBox = rotateRectInImage(
      sourceBox,
      sourceSize,
      turns,
    );
    final rotatedSize = turns.isOdd
        ? Size(sourceSize.height, sourceSize.width)
        : sourceSize;

    final fitted = fittedContentRect(rotatedSize, displayRect);
    final sx = fitted.width / rotatedSize.width;
    final sy = fitted.height / rotatedSize.height;
    return Rect.fromLTWH(
      fitted.left + rotatedBox.left * sx,
      fitted.top + rotatedBox.top * sy,
      rotatedBox.width * sx,
      rotatedBox.height * sy,
    );
  }

  static Rect rotateRectInImage(Rect box, Size size, int quarterTurns) {
    final turns = ((quarterTurns % 4) + 4) % 4;
    if (turns == 0) return box;
    final points = <Offset>[
      box.topLeft,
      box.topRight,
      box.bottomRight,
      box.bottomLeft,
    ].map((p) => rotatePoint(p, size, turns)).toList(growable: false);
    var minX = points.first.dx;
    var maxX = points.first.dx;
    var minY = points.first.dy;
    var maxY = points.first.dy;
    for (final p in points.skip(1)) {
      minX = min(minX, p.dx);
      maxX = max(maxX, p.dx);
      minY = min(minY, p.dy);
      maxY = max(maxY, p.dy);
    }
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  static Offset rotatePoint(Offset p, Size size, int quarterTurns) {
    final turns = ((quarterTurns % 4) + 4) % 4;
    switch (turns) {
      case 1:
        return Offset(size.height - p.dy, p.dx);
      case 2:
        return Offset(size.width - p.dx, size.height - p.dy);
      case 3:
        return Offset(p.dy, size.width - p.dx);
      default:
        return p;
    }
  }

  /// Letterboxed content area inside [viewport] for [contentSize].
  static Rect fittedContentRect(Size contentSize, Rect viewport) {
    if (contentSize.width <= 0 || contentSize.height <= 0) return viewport;
    final scale = min(
      viewport.width / contentSize.width,
      viewport.height / contentSize.height,
    );
    final w = contentSize.width * scale;
    final h = contentSize.height * scale;
    final left = viewport.left + (viewport.width - w) / 2;
    final top = viewport.top + (viewport.height - h) / 2;
    return Rect.fromLTWH(left, top, w, h);
  }
}

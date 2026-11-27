import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/verify/geometry_mapping.dart';

void main() {
  test('identity mapping scales into display', () {
    final mapped = GeometryMapping.mapBoxToDisplay(
      sourceBox: const Rect.fromLTWH(10, 20, 100, 40),
      sourceSize: const Size(200, 400),
      displayRect: const Rect.fromLTWH(0, 0, 100, 200),
      quarterTurns: 0,
    );
    expect(mapped.left, closeTo(5, 0.01));
    expect(mapped.top, closeTo(10, 0.01));
    expect(mapped.width, closeTo(50, 0.01));
    expect(mapped.height, closeTo(20, 0.01));
  });

  test('90° rotation maps corners', () {
    final p = GeometryMapping.rotatePoint(
      const Offset(10, 0),
      const Size(100, 50),
      1,
    );
    expect(p.dx, closeTo(50, 0.01));
    expect(p.dy, closeTo(10, 0.01));
  });
}

import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

/// Generates SnapText launcher / splash / in-app brand PNGs.
///
/// Mark: folded page + negative-space text bars + coral fold tip.
void main() {
  final root = Directory.current.path;
  final androidRes = p.join(root, 'android', 'app', 'src', 'main', 'res');
  final assetsBrand = p.join(root, 'assets', 'brand');
  Directory(assetsBrand).createSync(recursive: true);

  const fgSizes = <String, int>{
    'mipmap-mdpi': 108,
    'mipmap-hdpi': 162,
    'mipmap-xhdpi': 216,
    'mipmap-xxhdpi': 324,
    'mipmap-xxxhdpi': 432,
  };

  const legacySizes = <String, int>{
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
  };

  const paper = 0xFFF7F6F2;
  const accent = 0xFF315FA8;
  const coral = 0xFFE98273;
  const white = 0xFFFFFFFF;
  const barLight = 0xFFF7F6F2;

  for (final entry in fgSizes.entries) {
    final dir = Directory(p.join(androidRes, entry.key))
      ..createSync(recursive: true);
    final fg = _drawMark(
      entry.value,
      page: accent,
      bars: barLight,
      fold: paper,
      tip: coral,
      background: 0x00000000,
    );
    File(p.join(dir.path, 'ic_launcher_foreground.png'))
        .writeAsBytesSync(img.encodePng(fg));

    final mono = _drawMark(
      entry.value,
      page: white,
      bars: 0xFF000000,
      fold: white,
      tip: white,
      background: 0x00000000,
      monoFoldDim: true,
    );
    File(p.join(dir.path, 'ic_launcher_monochrome.png'))
        .writeAsBytesSync(img.encodePng(mono));
  }

  for (final entry in legacySizes.entries) {
    final dir = Directory(p.join(androidRes, entry.key))
      ..createSync(recursive: true);
    final legacy = _drawLegacyIcon(
      entry.value,
      page: accent,
      bars: barLight,
      fold: paper,
      tip: coral,
      background: paper,
    );
    File(p.join(dir.path, 'ic_launcher.png'))
        .writeAsBytesSync(img.encodePng(legacy));
  }

  final splash = _drawMark(
    288,
    page: accent,
    bars: barLight,
    fold: paper,
    tip: coral,
    background: 0x00000000,
  );
  File(p.join(androidRes, 'drawable', 'splash_logo.png'))
      .writeAsBytesSync(img.encodePng(splash));

  final inApp = _drawLegacyIcon(
    192,
    page: accent,
    bars: barLight,
    fold: paper,
    tip: coral,
    background: paper,
  );
  File(p.join(assetsBrand, 'snaptext_mark.png'))
      .writeAsBytesSync(img.encodePng(inApp));

  final markOnly = _drawMark(
    192,
    page: accent,
    bars: barLight,
    fold: paper,
    tip: coral,
    background: 0x00000000,
  );
  File(p.join(assetsBrand, 'snaptext_mark_transparent.png'))
      .writeAsBytesSync(img.encodePng(markOnly));

  stdout.writeln('Generated SnapText Phase 5E brand PNGs.');
}

img.Image _drawLegacyIcon(
  int size, {
  required int page,
  required int bars,
  required int fold,
  required int tip,
  required int background,
}) {
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  img.fill(
    canvas,
    color: img.ColorRgba8(
      (background >> 16) & 0xFF,
      (background >> 8) & 0xFF,
      background & 0xFF,
      (background >> 24) & 0xFF,
    ),
  );
  final mark = _drawMark(
    size,
    page: page,
    bars: bars,
    fold: fold,
    tip: tip,
    background: 0x00000000,
  );
  img.compositeImage(canvas, mark);
  return canvas;
}

img.Image _drawMark(
  int size, {
  required int page,
  required int bars,
  required int fold,
  required int tip,
  required int background,
  bool monoFoldDim = false,
}) {
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  final bgA = (background >> 24) & 0xFF;
  if (bgA == 0) {
    img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  } else {
    img.fill(
      canvas,
      color: img.ColorRgba8(
        (background >> 16) & 0xFF,
        (background >> 8) & 0xFF,
        background & 0xFF,
        bgA,
      ),
    );
  }

  img.Color rgba(int c, [int a = 255]) => img.ColorRgba8(
        (c >> 16) & 0xFF,
        (c >> 8) & 0xFF,
        c & 0xFF,
        a,
      );

  double s(double v) => v / 108.0 * size;

  // Page polygon approximated with filled rect + triangle fold cut.
  final pageColor = rgba(page);
  img.fillPolygon(
    canvas,
    vertices: [
      img.Point(s(24).round(), s(22).round()),
      img.Point(s(70).round(), s(22).round()),
      img.Point(s(84).round(), s(36).round()),
      img.Point(s(84).round(), s(86).round()),
      img.Point(s(78).round(), s(92).round()),
      img.Point(s(30).round(), s(92).round()),
      img.Point(s(24).round(), s(86).round()),
    ],
    color: pageColor,
  );

  // Fold flap.
  img.fillPolygon(
    canvas,
    vertices: [
      img.Point(s(70).round(), s(22).round()),
      img.Point(s(70).round(), s(36).round()),
      img.Point(s(84).round(), s(36).round()),
    ],
    color: rgba(fold, monoFoldDim ? 220 : 255),
  );

  // Coral tip.
  img.fillPolygon(
    canvas,
    vertices: [
      img.Point(s(78).round(), s(28).round()),
      img.Point(s(84).round(), s(36).round()),
      img.Point(s(78).round(), s(36).round()),
    ],
    color: rgba(tip, monoFoldDim ? 180 : 255),
  );

  if (monoFoldDim) {
    _punchRect(canvas, s(34), s(42), s(40), s(6));
    _punchRect(canvas, s(34), s(54), s(32), s(6));
    _punchRect(canvas, s(34), s(66), s(24), s(6));
  } else {
    final bar = rgba(bars);
    _fillRoundRect(canvas, s(34), s(42), s(40), s(6), bar);
    _fillRoundRect(canvas, s(34), s(54), s(32), s(6), bar);
    _fillRoundRect(canvas, s(34), s(66), s(24), s(6), bar);
  }

  return canvas;
}

void _punchRect(img.Image canvas, double x, double y, double w, double h) {
  final left = x.round().clamp(0, canvas.width - 1);
  final top = y.round().clamp(0, canvas.height - 1);
  final right = (x + w).round().clamp(0, canvas.width);
  final bottom = (y + h).round().clamp(0, canvas.height);
  for (var py = top; py < bottom; py++) {
    for (var px = left; px < right; px++) {
      canvas.setPixelRgba(px, py, 0, 0, 0, 0);
    }
  }
}

void _fillRoundRect(
  img.Image canvas,
  double x,
  double y,
  double w,
  double h,
  img.Color color,
) {
  final left = x.round();
  final top = y.round();
  final right = (x + w).round();
  final bottom = (y + h).round();
  final radius = (h / 2).round().clamp(1, 8);
  img.fillRect(
    canvas,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    color: color,
    radius: radius,
  );
}

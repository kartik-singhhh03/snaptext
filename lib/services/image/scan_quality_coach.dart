import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Pre-OCR capture advice from measured heuristics — not a quality score.
class ScanQualityCoach {
  const ScanQualityCoach();

  Future<List<ScanQualityAdvice>> assessFile(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      return const [
        ScanQualityAdvice(
          code: 'missing',
          message: 'Image file is missing. Capture or import again.',
        ),
      ];
    }

    final length = await file.length();
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    final advice = <ScanQualityAdvice>[];

    if (decoded == null) {
      advice.add(
        const ScanQualityAdvice(
          code: 'undecodable',
          message: 'Could not decode image. Try another capture.',
        ),
      );
      return advice;
    }

    final w = decoded.width;
    final h = decoded.height;
    final minSide = math.min(w, h);
    if (minSide < 700) {
      advice.add(
        const ScanQualityAdvice(
          code: 'low_resolution',
          message: 'Text may be too small. Move closer and recapture.',
        ),
      );
    }

    if (length < 40 * 1024) {
      advice.add(
        const ScanQualityAdvice(
          code: 'tiny_file',
          message: 'Image file is very small. Prefer a clearer capture.',
        ),
      );
    }

    // Sample brightness.
    var sum = 0;
    final step = math.max(1, (w * h) ~/ 2000);
    var count = 0;
    for (var i = 0; i < w * h; i += step) {
      final x = i % w;
      final y = i ~/ w;
      final p = decoded.getPixel(x, y);
      sum += ((p.r + p.g + p.b) / 3).round();
      count++;
    }
    final mean = count == 0 ? 128 : sum / count;
    if (mean < 55) {
      advice.add(
        const ScanQualityAdvice(
          code: 'low_light',
          message: 'Page looks dark. Improve lighting and avoid shadows.',
        ),
      );
    } else if (mean > 230) {
      advice.add(
        const ScanQualityAdvice(
          code: 'overexposed',
          message: 'Page looks washed out. Reduce glare and re-angle the phone.',
        ),
      );
    }

    // Simple local-contrast proxy for blur.
    var edge = 0.0;
    final samples = math.min(800, w * h);
    final rng = math.Random(w ^ h);
    for (var i = 0; i < samples; i++) {
      final x = rng.nextInt(math.max(1, w - 2)) + 1;
      final y = rng.nextInt(math.max(1, h - 2)) + 1;
      final c = _luma(decoded.getPixel(x, y));
      final r = _luma(decoded.getPixel(x + 1, y));
      final d = _luma(decoded.getPixel(x, y + 1));
      edge += (c - r).abs() + (c - d).abs();
    }
    final avgEdge = edge / samples;
    if (avgEdge < 8) {
      advice.add(
        const ScanQualityAdvice(
          code: 'blur',
          message: 'Image may be blurry. Hold steady and tap to focus.',
        ),
      );
    }

    final aspect = w / h;
    if (aspect > 2.4 || aspect < 0.35) {
      advice.add(
        const ScanQualityAdvice(
          code: 'perspective',
          message: 'Unusual aspect ratio. Capture the full page flatter to the camera.',
        ),
      );
    }

    return advice;
  }

  static double _luma(img.Pixel p) => (p.r + p.g + p.b) / 3.0;
}

class ScanQualityAdvice {
  const ScanQualityAdvice({required this.code, required this.message});
  final String code;
  final String message;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/ocr/eval/ocr_error_metrics.dart';

void main() {
  test('CER is zero for identical strings', () {
    expect(OcrErrorMetrics.characterErrorRate('राम', 'राम'), 0);
  });

  test('CER counts substitutions', () {
    final cer = OcrErrorMetrics.characterErrorRate('cat', 'car');
    expect(cer, closeTo(1 / 3, 1e-9));
  });

  test('WER counts word substitutions', () {
    final wer = OcrErrorMetrics.wordErrorRate('one two three', 'one too three');
    expect(wer, closeTo(1 / 3, 1e-9));
  });

  test('exact match uses normalization', () {
    expect(
      OcrErrorMetrics.exactMatch('  hello\nworld  ', 'hello world'),
      isFalse,
    );
    expect(OcrErrorMetrics.exactMatch('hello', 'hello'), isTrue);
  });

  test('edit distance reports ops', () {
    final d = OcrErrorMetrics.editDistance('kitten', 'sitting');
    expect(d.distance, 3);
    expect(d.insertions + d.deletions + d.substitutions, 3);
  });

  test('critical field exact match helper', () {
    expect(OcrErrorMetrics.exactMatch('9876543210', '9876543210'), isTrue);
    expect(OcrErrorMetrics.exactMatch('9876543210', '987654321O'), isFalse);
  });
}

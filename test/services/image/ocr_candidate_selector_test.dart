import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/image/preprocess/image_preprocess_service.dart';

void main() {
  test('does not prefer longer text without confidence gain', () {
    final scores = [
      const CandidateOcrScore(
        candidateId: 'original',
        nonEmptyLineCount: 2,
        charCount: 20,
        meanConfidence: 0.80,
      ),
      const CandidateOcrScore(
        candidateId: 'long',
        nonEmptyLineCount: 3,
        charCount: 200,
        meanConfidence: 0.81,
      ),
    ];
    // 0.01 gain < 0.03 threshold → keep original
    expect(
      OcrCandidateSelector.selectBestIndex(scores: scores, originalIndex: 0),
      0,
    );
  });

  test('selects clear confidence improvement', () {
    final scores = [
      const CandidateOcrScore(
        candidateId: 'original',
        nonEmptyLineCount: 2,
        charCount: 20,
        meanConfidence: 0.50,
      ),
      const CandidateOcrScore(
        candidateId: 'contrast',
        nonEmptyLineCount: 2,
        charCount: 22,
        meanConfidence: 0.70,
      ),
    ];
    expect(
      OcrCandidateSelector.selectBestIndex(scores: scores, originalIndex: 0),
      1,
    );
  });
}

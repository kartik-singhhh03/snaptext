// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:snaptext/services/ocr/eval/ocr_error_metrics.dart';

/// Offline CER/WER between hypothesis and ground-truth text files.
///
/// Usage:
///   dart run tools/ocr_eval/run_text_metrics.dart \
///     --truth path/to/truth.txt --hyp path/to/hyp.txt --category printed_english
void main(List<String> args) {
  String? truthPath;
  String? hypPath;
  var category = 'unspecified';
  for (var i = 0; i < args.length; i++) {
    final a = args[i];
    if (a == '--truth' && i + 1 < args.length) truthPath = args[++i];
    if (a == '--hyp' && i + 1 < args.length) hypPath = args[++i];
    if (a == '--category' && i + 1 < args.length) category = args[++i];
  }
  if (truthPath == null || hypPath == null) {
    stderr.writeln('Required: --truth <file> --hyp <file> [--category name]');
    exitCode = 64;
    return;
  }

  final truth = File(truthPath).readAsStringSync();
  final hyp = File(hypPath).readAsStringSync();
  final edits = OcrErrorMetrics.editDistance(
    OcrErrorMetrics.normalizeForCer(truth),
    OcrErrorMetrics.normalizeForCer(hyp),
  );
  final report = {
    'category': category,
    'truth': p.basename(truthPath),
    'hypothesis': p.basename(hypPath),
    'cer': OcrErrorMetrics.characterErrorRate(truth, hyp),
    'wer': OcrErrorMetrics.wordErrorRate(truth, hyp),
    'exact_match': OcrErrorMetrics.exactMatch(truth, hyp),
    'insertions': edits.insertions,
    'deletions': edits.deletions,
    'substitutions': edits.substitutions,
    'distance': edits.distance,
  };
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(report));
}

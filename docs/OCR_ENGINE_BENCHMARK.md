# OCR Engine Benchmark

**Status:** Framework ready. Category CER/WER tables below are only filled with
**measured** runs. Empty cells mean “not yet measured on this machine/dataset.”

## Dataset composition

| Category | Synthetic (Git) | Private (local) |
|----------|-----------------|-----------------|
| Printed English | `fixtures_synthetic/synth_en_print_01` text fixture | TBD |
| Printed Hindi | `fixtures_synthetic/synth_hi_print_01` text fixture | TBD |
| Mixed | — | TBD |
| Handwritten English | — | TBD |
| Handwritten Hindi | — | TBD |
| Forms / tables / numbers | Fields in synthetic truths | TBD |
| Low-light / blur / perspective | — | TBD |

Private samples live in `tools/ocr_eval/private_samples/` (gitignored).

## Metrics

- CER / WER via `lib/services/ocr/eval/ocr_error_metrics.dart`
- Exact-match for critical fields from `meta.json`
- Latency: wall clock around `OcrService.recognize`
- Peak memory / APK: device tools (not invented here)

## ML Kit baseline

| Category | CER | WER | Notes |
|----------|-----|-----|-------|
| Printed English | *unmeasured on device set* | | Requires private/consented images |
| Printed Hindi | *unmeasured on device set* | | |
| Mixed | *unmeasured* | | |
| Handwriting EN | *unmeasured* | | Do not extrapolate from print |
| Handwriting HI | *unmeasured* | | Do not extrapolate from EN HW |
| Forms | *unmeasured* | | |

Unit tests verify metric math on synthetic strings (not camera OCR).

## PaddleOCR PP-OCRv5 PoC

| Topic | Finding |
|-------|---------|
| Devanagari mobile rec | Official `devanagari_PP-OCRv5_mobile_rec` ~7.5MB ONNX; published printed accuracy ~84.96% (Paddle docs) |
| Handwriting | **Not** treated as solved; EN HW results must not be extrapolated to Hindi HW |
| Flutter binding | Community `flutter_paddle_ocr_v5` / ONNX Runtime — not official; ABI/minSdk/native size risk |
| Decision | **Not added to production.** Requires side-by-side CER/WER on SnapText private set + size/latency budget |

## Document Scanner

| Topic | Finding |
|-------|---------|
| Package | `google_mlkit_document_scanner` 0.7.2 (Android, Play services models) |
| APK impact | Low binary (models via Play services) |
| Fallback | System camera / gallery always available |
| Privacy | Pages returned as local JPEG paths; SnapText does not upload |

## Next measured runs

1. Collect consented private samples per category.
2. Run ML Kit recognize per image; log CER/WER by category.
3. Optionally run Paddle offline PoC on the same images.
4. Fill tables only with those logs.

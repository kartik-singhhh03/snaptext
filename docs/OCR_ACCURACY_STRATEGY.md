# OCR Accuracy Strategy

SnapText prioritizes **correct text** over extracting more text. No OCR output
is silently presented as perfectly accurate.

## Baseline (measured in-repo)

| Item | Value |
|------|-------|
| Engine | Google ML Kit Text Recognition v2 via `google_mlkit_text_recognition: 1.0.3` |
| Scripts | Latin, Devanagari, Auto (merge) |
| Geometry | Block/line boxes + corner points preserved |
| Confidence | Line (+ element) confidence mapped when Android provides it; **never fabricated** |
| Capture | System camera/gallery + optional Android Document Scanner (`google_mlkit_document_scanner`) with fallback |
| Tests at phase start | 138 passed, analyzer clean |

## Error modes observed / expected

1. **Mixed script:** Latin recognizer misses Devanagari; Devanagari misses Latin — Auto merge must suppress duplicates without dropping valid lines.
2. **Handwriting:** ML Kit Latin is weak on casual handwriting; Devanagari handwriting is **not** claimed solved.
3. **Forms:** Label/value adjacency fails under skew; field crops help only when geometry is stable.
4. **Numbers:** O/0 and I/1 confusions — warn, never auto-replace.
5. **Capture:** Blur, low light, glare, and perspective dominate real-world CER.

## Evaluation protocol

1. Store samples under `tools/ocr_eval/private_samples/` (gitignored) or synthetic fixtures.
2. Provide `truth.txt` + `meta.json` per sample.
3. Run CER/WER with `OcrErrorMetrics` (deterministic).
4. Report **by category** — never one misleading overall %.
5. Record latency and note APK/model size separately.

## Candidate improvements (evidence-gated)

| Change | Status |
|--------|--------|
| Document Scanner (Android) | Integrated with camera fallback |
| Mild preprocess candidates | Implemented; select only on confidence gain |
| Element confidence mapping | Implemented from ML Kit |
| Quality labels | Looks clear / Review recommended / Unavailable |
| SnapText Verify | Line-level review UI |
| Form heuristics | Label/value candidates + field warnings |
| PaddleOCR PP-OCRv5 | **Not in production** — PoC docs only |

## Honesty rules

- No “98% accurate” UI claims.
- No longest-text candidate wins.
- Original scans preserved.
- User corrections distinct from original OCR.
- Hindi must not be rewritten by English spellcheckers.

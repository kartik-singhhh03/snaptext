# SnapText — Manual Phase 5A OCR Quality & Orientation

Device target: Samsung M53 (Android 16) and similar.

## Changes covered

- Manual 90° rotate left/right on Preview (original import preserved).
- Auto mixed Latin + Devanagari OCR on Android with geometry merge.
- Improved reading-order reconstruction from line boxes.
- Editor character/word counter sync with visible text.
- Preview page labels (Page 1…) instead of raw filenames.

## Checklist

| # | Test | Expected | Pass? |
|---|------|----------|-------|
| 1 | Upside-down page → Rotate until upright → Extract | OCR matches upright reading | ☐ |
| 2 | English-only page (Latin or Auto) | Readable English; counter > 0 | ☐ |
| 3 | Hindi-only page (Devanagari or Auto) | Devanagari preserved; counter > 0 | ☐ |
| 4 | Mixed Hindi–English page with **Auto** | Both scripts present; minimal duplicates | ☐ |
| 5 | Multiple pages | Page strip labels; order preserved | ☐ |
| 6 | Blurry image | No crash; partial/empty OK | ☐ |
| 7 | Low-light image | No crash | ☐ |
| 8 | Large ~10–20 MB image | Completes or fails gracefully; UI not stuck | ☐ |
| 9 | Airplane mode OCR | Works offline | ☐ |
| 10 | Save and reopen | Text + counter correct | ☐ |
| 11 | Export TXT and PDF after OCR | Files share; Hindi TXT intact | ☐ |
| 12 | Editor Clear / type | Counter updates live | ☐ |
| 13 | Single-page preview | No duplicate filename card | ☐ |

## Hindi sample

```
नमस्ते भारत।
मेरा नाम राहुल है।
यह एक हिंदी OCR परीक्षण है।
```

## Sign-off

| Item | Value |
|------|-------|
| Device | Samsung M53 / other |
| Build | |
| Tester | |
| Date | |
| Result | ☐ Phase 5A verified |
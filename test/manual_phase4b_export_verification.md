# SnapText — Manual Phase 4B Export Verification

Offline-only TXT/PDF export and Android system sharing.

Mark each item only after performing it on a real Android device.

## Hindi PDF shaping note

TXT export preserves Devanagari Unicode correctly.

PDF export embeds Noto Sans / Noto Sans Devanagari via `package:pdf`. That engine does **not** apply OpenType complex-script shaping (HarfBuzz). Expect possible incorrect matras/conjuncts in Hindi PDFs. Prefer TXT for authoritative Hindi archival until a HarfBuzz-backed PDF path is available.

A HarfBuzz approach (`pdf_text_shaper`) was evaluated but blocked on this Windows toolchain (no MSVC C++ build tools for `harfbuzz_ffi` native hooks).

## Checklist

| # | Test | Expected | Pass? | Notes |
|---|------|----------|-------|-------|
| 1 | Export English document to TXT | UTF-8 file opens; line breaks preserved | ☐ | |
| 2 | Export Hindi document to TXT | Characters intact (no `????`) | ☐ | |
| 3 | Export mixed Hindi+English text | Both scripts preserved in TXT | ☐ | |
| 4 | Export short PDF | Opens in PDF viewer; title + text visible | ☐ | |
| 5 | Export long PDF | Multiple pages; page numbers present | ☐ | |
| 6 | Export multi-page OCR document | Content order matches pages | ☐ | |
| 7 | Open exports in other apps | TXT/PDF open correctly | ☐ | |
| 8 | Share via Android sheet | Receiving app gets the file | ☐ | |
| 9 | Export unsaved editor edits | Shared content includes unsaved text | ☐ | |
| 10 | Airplane mode export | Works fully offline | ☐ | |
| 11 | Hindi PDF shaping on device | Matras, conjuncts, ligatures correct | ☐ | Critical |

## Hindi sample content

```
नमस्ते भारत।
मेरा नाम राहुल है।
यह एक हिंदी OCR परीक्षण है।
कृपया विद्यालय में प्रवेश करें।
क्षत्रिय, प्रज्ञा और हिन्दी भाषा।
```

## Sign-off

| Item | Value |
|------|-------|
| Device / OS | |
| Build | |
| Tester | |
| Date | |
| Hindi PDF shaping | ☐ Pass / ☐ Fail / ☐ Partial |
| Result | ☐ Phase 4B export verified |

# Phase 5B — Manual PDF Export Verification

Offline Text PDF and Scanned PDF export for SnapText.

## Prerequisites

- SnapText build installed on an Android device (Samsung preferred).
- Airplane mode available for offline checks.
- Sample English, Hindi, and mixed pages (camera or gallery).
- At least one multi-page document and one landscape page.

## Honest Hindi Text PDF note

`package:pdf` embeds Noto fonts but does **not** apply OpenType GSUB/GPOS
shaping. Hindi Text PDF may show incorrect matras/conjuncts. Prefer
**Scanned PDF** for visual fidelity and **TXT** for editable Unicode.

## Checklist

| # | Scenario | Expected | Pass | Notes |
|---|----------|----------|------|-------|
| 1 | English Text PDF | Clean title, body ~11–12pt, page numbers, comfortable margins | ☐ | |
| 2 | Hindi Text PDF | File opens; shaping may be imperfect; footer caveat present | ☐ | Visual QA required |
| 3 | Mixed Hindi–English Text PDF | Both scripts present; no crash | ☐ | |
| 4 | Scanned PDF | One image per page; appearance preserved | ☐ | Not selectable OCR text |
| 5 | Upside-down page rotated before export | Scanned PDF uses corrected orientation | ☐ | Phase 5A rotate then export |
| 6 | Multiple portrait pages | Order matches editor/history pages | ☐ | |
| 7 | Mixed portrait/landscape | Correct page orientation, no stretch | ☐ | |
| 8 | High-resolution page images | Readable; file size reasonable | ☐ | JPEG quality ~88, max edge 2400 |
| 9 | Multi-page long text (Text PDF) | Pagination without clipping/orphan headers | ☐ | |
| 10 | Open in Android PDF readers | Google Drive PDF, Samsung Notes, etc. | ☐ | |
| 11 | Selectable text (Text PDF only) | English selectable; Hindi selection may be imperfect | ☐ | |
| 12 | Searchability | Do not claim Scanned PDF searchable; Text PDF best-effort | ☐ | |
| 13 | Share via Android share sheet | MIME `application/pdf` / `text/plain` | ☐ | |
| 14 | Airplane-mode export | Works fully offline | ☐ | |
| 15 | File size & quality | Scanned PDF readable; originals unchanged | ☐ | |

## Device notes

- Device:
- Build:
- Date:
- Result: ☐ Phase 5B PDF export verified
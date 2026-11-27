# Phase 5B — Professional PDF Export

## Two export modes

| Mode | Format enum | Purpose |
|------|-------------|---------|
| Plain Text | `ExportFormat.txt` | Editable UTF-8 Unicode |
| Text PDF | `ExportFormat.textPdf` | Reflowed, selectable text document |
| Scanned PDF | `ExportFormat.scannedPdf` | Image-per-page visual fidelity |

Modes are separate UI options. SnapText never silently substitutes Text PDF
for Scanned PDF (or the reverse).

## Rendering architecture

```
Editor (unsaved text + page image paths)
        |
DocumentExportService (busy lock + temp cleanup)
   |            |              |
TXT        Text PDF       Scanned PDF
service    PdfExportService  ScannedPdfExportService
   |            |              |
   +-------- DocumentShareService (share_plus)
```

- **Text PDF:** `package:pdf` + bundled Noto Sans / Noto Sans Devanagari.
- **Scanned PDF:** page-by-page JPEG encode into `package:pdf` pages with
  `BoxFit.contain` (no stretch). Uses Phase 5A rotated working paths when
  present.

## Hindi support status

**Not fully shaped in Text PDF.**

`package:pdf` does not implement OpenType GSUB/GPOS / HarfBuzz shaping.
Embedded Devanagari glyphs may render with incorrect matras, ligatures, and
conjuncts. This is a known engine limitation, not a missing font file.

Mitigations shipped in 5B:
- Honest Hindi warning before Text PDF export.
- Recommend Scanned PDF (visual) or TXT (editable Unicode).
- Footer caveat on Hindi Text PDFs.

Android-native / WebView HTML-to-PDF paths were considered; they were not
adopted as a default in this phase to avoid unverified native dependencies
that cannot be validated in the current Windows build environment without
device visual proof.

## Font licensing

Bundled locally (never downloaded at runtime):

- `assets/fonts/NotoSans-Regular.ttf`
- `assets/fonts/NotoSansDevanagari-Regular.ttf`
- `assets/licenses/OFL-NotoSans.txt`
- `assets/licenses/OFL-NotoSansDevanagari.txt`

## Image quality (Scanned PDF)

- JPEG quality **88**
- Max long-edge **2400 px** (downscale only when larger)
- EXIF orientation baked in-memory (`bakeOrientation`)
- Original import files are never overwritten
- One page processed at a time to limit peak memory

## Page orientation

- Prefers `SelectedImage.filePath` (rotated working copy) in OCR sessions.
- Saved documents use ordered `DocumentPage.sourceImagePath` (copied from the
  path used at save time, which is the OCR/rotated path).
- PDF page format is A4 portrait or landscape based on image aspect ratio.
- Images are contained, never stretched or cropped for fit.

## Known limitations

1. Hindi Text PDF shaping is imperfect (see above).
2. Scanned PDF is image-based — not advertised as searchable/selectable OCR.
3. Optional invisible OCR text layer was not implemented (bounding-box mapping
   deferred; must not delay reliable Scanned PDF).
4. Text PDF does not reconstruct original printed tables/layouts.
5. Export writes temporary files under app temp `SnapText/exports` and cleans
   files older than ~1 day before new exports.

## Dependencies

Unchanged for 5B core:

- `pdf: 3.13.1`
- `share_plus: 13.3.1`
- `image: 4.13.1`
- Bundled Noto fonts + OFL licenses

No paid/cloud PDF APIs.

## Manual verification

See `test/manual_phase5b_pdf_verification.md`.
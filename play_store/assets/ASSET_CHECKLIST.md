# Play Store asset checklist

Validate against current Play Console Help before upload.

## Required

| Asset | Spec | Local path | Status |
|-------|------|------------|--------|
| High-res icon | 512×512 PNG, 32-bit | `icon/ic_launcher_512.png` | Prepared — verify visual quality |
| Feature graphic | 1024×500 PNG/JPG | `feature_graphic/feature_graphic_1024x500.png` | Prepared |
| Phone screenshots | ≥2; commonly 1080×1920 | `screenshots/compositions/*.png` | 6 compositions from QA captures |

## Screenshot set

1. `01_scan_editable_text.png` — Scan a page. Get editable text.
2. `02_verify_review.png` — Review text against the page.
3. `03_rotate_organise.png` — Rotate and organise pages.
4. `04_edit_save_local.png` — Edit and save locally.
5. `05_export_pdf.png` — Export Text PDF or Scanned PDF.
6. `06_share_android.png` — Share from Android.

## Before production upload

- [ ] Re-capture from final release/internal-test build on Samsung M53
- [ ] Prefer real Verify / Export / Editor frames (current set reuses Home/Settings QA)
- [ ] No private personal documents in screenshots
- [ ] No fake ratings, downloads, or awards overlaid
- [ ] Confirm file sizes under Play Console limits
- [ ] Optional: tablet / 7-inch / 10-inch screenshots if targeting those form factors

## Editable sources

- `screenshots/templates/composition_template.html` — HTML composition template
- Raw captures: `screenshots/raw/`

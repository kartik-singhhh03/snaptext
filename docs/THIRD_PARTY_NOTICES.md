# Third-Party Notices — SnapText

This document lists **direct** dependencies and bundled assets as of Phase 6A.
License texts for fonts live under `assets/licenses/`. Do not invent licenses;
verify on pub.dev / upstream when updating packages.

## Direct Dart / Flutter packages

| Package | Role | License (pub.dev / upstream) |
|---------|------|------------------------------|
| flutter / material_ui / cupertino_icons | UI | Flutter / BSD-style (see SDK) |
| flutter_riverpod | State | MIT |
| go_router | Navigation | BSD-3-Clause |
| shared_preferences | Settings | BSD-3-Clause |
| intl | Formatting | BSD-3-Clause |
| image_picker | Camera / gallery | Apache-2.0 / BSD (plugin) |
| path_provider / path | Paths | BSD-3-Clause |
| google_mlkit_text_recognition | On-device OCR | MIT (plugin); Google ML Kit native terms apply |
| google_mlkit_document_scanner | Document capture UI | MIT (plugin); Google ML Kit / Play services terms apply |
| sqflite | SQLite | MIT / BSD |
| uuid | IDs | MIT |
| pdf | Text PDF generation | MIT / Apache (package) |
| share_plus | System share | BSD-3-Clause |
| image | Image processing | Apache-2.0 / MIT (package) |

**Native Google components:** ML Kit Text Recognition (incl. Devanagari model
dependency in Gradle), Google Play services Document Scanner resources.

## Bundled fonts (SIL Open Font License)

| Family | Notice file |
|--------|-------------|
| Noto Sans | `assets/licenses/OFL-NotoSans.txt` |
| Noto Sans Devanagari | `assets/licenses/OFL-NotoSansDevanagari.txt` |
| Manrope | `assets/licenses/OFL-Manrope.txt` |
| Instrument Serif | `assets/licenses/OFL-InstrumentSerif.txt` |

## Brand artwork

SnapText logo mark and wordmark are **original SnapText assets** (folded-page
concept). Do not reuse third-party logos (e.g. Photsy). See
`docs/PHASE5D_BRAND_IDENTITY.md` / `docs/PHASE5E_EDITORIAL_DESIGN.md`.

## Redistribution notes

- Preserve OFL notices when redistributing font files.
- Google ML Kit / Play services are subject to Google’s terms and Play policies.
- No Firebase Analytics, AdMob, or Crashlytics in this build.

## Review cadence

Re-run `flutter pub deps` and update this file when adding SDKs (especially ads
or analytics in a later phase).

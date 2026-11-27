# Phase 5D — Manual Android Brand Verification

Device target: Samsung Galaxy M53 5G (SM-M536B), previously RFCT425R6FZ.

## Prerequisites

1. Authorize USB debugging when the phone prompts (“Allow USB debugging”).
2. Confirm: `adb devices` shows `device` (not `unauthorized`).
3. Free space: C: and D: ideally > 8 GB each.

## Launcher

| # | Check | Pass |
|---|-------|------|
| 1 | SnapText label under icon | ☐ |
| 2 | Adaptive icon not cropped | ☐ |
| 3 | Mark readable at launcher size | ☐ |
| 4 | Looks OK on light & dark wallpapers | ☐ |
| 5 | Long-press app menu not broken | ☐ |
| 6 | Monochrome/themed icon acceptable (Android 13+) | ☐ |

## Splash / cold start

| # | Check | Pass |
|---|-------|------|
| 1 | Paper/dark splash with SnapText mark | ☐ |
| 2 | No white/black flash into Flutter | ☐ |
| 3 | No prolonged branding delay | ☐ |
| 4 | Home opens correctly | ☐ |

## UI regression (light + dark)

Home · Scanner · Preview · Editor · History · Settings · Export sheet ☐

## Functional regression

Import · OCR · Rotate · Save · History reopen · TXT/PDF export · Share ☐

## Result

☐ Phase 5D brand verified on Samsung M53
Device auth status during automation: unauthorized (see final report)

# Phase 5E — Manual visual QA

Device target: Samsung SM-M536B (M53) and smaller phones. Check light **and** dark.

## Brand / system chrome

| # | Check | Light | Dark |
|---|-------|-------|------|
| 1 | Cold start splash: warm paper / dark navy, folded-page mark | ☐ | ☐ |
| 2 | Launcher icon recognizable at home-screen size | ☐ | ☐ |
| 3 | Themed / monochrome adaptive icon (Android 13+) | ☐ | ☐ |
| 4 | Status bar contrast vs scaffold | ☐ | ☐ |

## Home

| # | Check | Pass |
|---|-------|------|
| 5 | Compact logo + SnapText wordmark (Snap + italic Text) | ☐ |
| 6 | Documents heading + “Pages *ready to edit.*” accent | ☐ |
| 7 | Primary Scan + secondary Import; truthful camera wording | ☐ |
| 8 | Empty recent list has **no** duplicate Scan button | ☐ |
| 9 | Recent docs from SQLite when present | ☐ |
| 10 | Bottom nav not covering content | ☐ |

## Scanner / Preview

| # | Check | Pass |
|---|-------|------|
| 11 | Scanner copy mentions system camera/gallery (no fake live preview) | ☐ |
| 12 | Preview Page 1 / Page N labels | ☐ |
| 13 | Rotation controls; dimensions readable | ☐ |
| 14 | Extract Text primary action clear | ☐ |

## Editor / export

| # | Check | Pass |
|---|-------|------|
| 15 | Title, reading width, counters, save status | ☐ |
| 16 | Save primary; Export / Share secondary | ☐ |
| 17 | Hindi Text PDF sheet: short heading, Scanned PDF primary, TXT secondary, Text PDF tertiary, Cancel | ☐ |
| 18 | Hindi renders via Noto Devanagari (not Instrument Serif) | ☐ |
| 19 | Existing TXT / Text PDF / Scanned PDF still work | ☐ |

## History / Settings

| # | Check | Pass |
|---|-------|------|
| 20 | History list spacing and empty state | ☐ |
| 21 | Settings OCR helper fully readable (wraps, no “…” cut) | ☐ |
| 22 | App language helper fully readable; does not imply UI translation | ☐ |
| 23 | Theme / privacy / wipe / about intact | ☐ |
| 24 | Settings bottom content above nav | ☐ |

## Motion / a11y

| # | Check | Pass |
|---|-------|------|
| 25 | Short transitions (~150–220ms); no decorative noise | ☐ |
| 26 | Large text / TalkBack labels / 48dp targets | ☐ |
| 27 | Keyboard open does not permanently clip editor actions | ☐ |

## Sign-off

| Item | Result |
|------|--------|
| Date | |
| Device / build | |
| Automated tests | Separate from this sheet |
| Notes | |

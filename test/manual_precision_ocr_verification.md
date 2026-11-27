# Manual — Precision OCR & Verify

Device: Samsung SM-M536B preferred. Light + dark.

## Capture

| # | Check | Pass |
|---|-------|------|
| 1 | Scan Document opens ML Kit scanner **or** falls back to camera | ☐ |
| 2 | First-use Play services notice understood | ☐ |
| 3 | Gallery import still works | ☐ |
| 4 | System Camera path still works | ☐ |
| 5 | Original files remain after preprocess/OCR | ☐ |

## Quality coach / preview

| # | Check | Pass |
|---|-------|------|
| 6 | Blurry/dark sample shows specific advice (not a fake %) | ☐ |
| 7 | User can continue despite warnings | ☐ |
| 8 | Extract Text still reaches Editor | ☐ |

## Verify

| # | Check | Pass |
|---|-------|------|
| 9 | Editor → Verify opens | ☐ |
| 10 | Tap line highlights source region | ☐ |
| 11 | Next uncertain walks review lines | ☐ |
| 12 | Edit line keeps original OCR available | ☐ |
| 13 | Apply & Editor updates session text | ☐ |
| 14 | Multi-page page switch works | ☐ |

## Forms / fields

| # | Check | Pass |
|---|-------|------|
| 15 | Phone/date/amount O/0 warnings appear without auto-fix | ☐ |
| 16 | Hindi text not rewritten by English dictionary | ☐ |

## Performance

| # | Check | Pass |
|---|-------|------|
| 17 | Single-page OCR latency noted (ms) | ☐ |
| 18 | 5-page batch does not OOM | ☐ |
| 19 | Debug APK installs on M53 | ☐ |

## Sign-off

Date / build / notes:

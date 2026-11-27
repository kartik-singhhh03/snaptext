# SnapText — Manual Phase 5 Android QA

Physical-device checklist for production hardening. Mark items only after performing them on a real Android device.

## Environment

| Item | Value |
|------|-------|
| Device / OS | |
| APK build | debug / release |
| Network | Online / Airplane mode |
| Tester | |
| Date | |

## A. Application launch

| # | Test | Expected | Pass? |
|---|------|----------|-------|
| A1 | Install and launch | Home renders; no crash | ☐ |
| A2 | Navigate Home / Scanner / History / Settings / Premium | Routes work | ☐ |
| A3 | Theme System / Light / Dark | UI updates and persists | ☐ |

## B. Camera / gallery

| # | Test | Expected | Pass? |
|---|------|----------|-------|
| B1 | Gallery single image | Preview opens | ☐ |
| B2 | Camera capture | Preview opens | ☐ |
| B3 | Multiple gallery images | All appear; remove works | ☐ |
| B4 | Retake / replace selection | Old temp images do not accumulate endlessly | ☐ |

## C. OCR

| # | Test | Expected | Pass? |
|---|------|----------|-------|
| C1 | English (Latin) OCR | Text reaches Editor | ☐ |
| C2 | Hindi (Devanagari) OCR on Android | Hindi text extracted | ☐ |
| C3 | Mixed content | Usable extraction | ☐ |
| C4 | Airplane mode OCR | Works offline | ☐ |
| C5 | Blurry / empty page | Error or no-text state; UI not stuck | ☐ |
| C6 | Cancel during multi-image OCR | Finishes current image, then stops | ☐ |
| C7 | Rapid Extract taps | Only one run | ☐ |

## D. Documents

| # | Test | Expected | Pass? |
|---|------|----------|-------|
| D1 | Save new OCR result | Appears in History and Home recent | ☐ |
| D2 | Open from History, edit, save | Updates same document | ☐ |
| D3 | New scan after opening History doc | Save creates a **new** document (does not overwrite) | ☐ |
| D4 | Rename / delete | Works; files cleaned | ☐ |
| D5 | Dirty back navigation | Save / Discard / Cancel | ☐ |
| D6 | Force-stop and relaunch | Saved docs persist | ☐ |

## E. Export / share

| # | Test | Expected | Pass? |
|---|------|----------|-------|
| E1 | English TXT | UTF-8 opens correctly | ☐ |
| E2 | Hindi TXT | Devanagari intact | ☐ |
| E3 | English PDF | Opens; selectable text | ☐ |
| E4 | Hindi PDF warning | Dialog warns before PDF; TXT recommended | ☐ |
| E5 | Android share sheet | Receiving app gets file | ☐ |
| E6 | Export unsaved edits | Shared content includes editor text | ☐ |

## F. Privacy / wipe

| # | Test | Expected | Pass? |
|---|------|----------|-------|
| F1 | Privacy summary | Accurate offline / on-device description | ☐ |
| F2 | Delete local data | Documents and selections removed; theme kept | ☐ |

## G. Permissions

| # | Test | Expected | Pass? |
|---|------|----------|-------|
| G1 | No MANAGE_EXTERNAL_STORAGE | Confirmed in app settings / APK | ☐ |
| G2 | Camera / photos only when needed | System prompts only for capture/pick | ☐ |

## Sign-off

| Result | ☐ Phase 5 device QA passed · ☐ Partial · ☐ Blocked |
|--------|------------------------------------------------------|
| Notes | |
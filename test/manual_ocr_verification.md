# SnapText — Manual OCR Verification (Phase 3)

All OCR runs **on-device** via ML Kit. No cloud, no uploads, no first-use model download for Latin or bundled Devanagari on Android.

Mark each row only after performing the test on a physical device (or emulator where noted).

| Test | Steps | Expected | Pass? | Notes |
|------|-------|----------|-------|-------|
| **English (Latin)** | Photograph a printed English page → Preview → Script **Latin** → Extract Text | Words recognized; line breaks roughly preserved in Editor | ☐ | |
| **Hindi (Devanagari)** | Photograph printed Hindi → Script **Devanagari** → Extract Text | Devanagari characters and matras preserved in Editor (Unicode) | ☐ | Android only |
| **Mixed Hindi + English** | Photograph a mixed page → mode **Auto** (Android) | Both scripts present with minimal duplicates; conservative reading order | ☐ | Phase 5A |
| **Offline** | Enable airplane mode → launch SnapText → OCR a locally stored photo | Recognition succeeds with no network | ☐ | |
| **Blurry image** | Capture soft-focus page → Extract Text | May be partial/empty; app must not crash | ☐ | |
| **Low light** | Dim lighting capture → Extract Text | May be partial; no crash | ☐ | |
| **Rotated page** | Photograph upside-down → Preview **Rotate** until upright → Extract Text | OCR matches upright orientation; original file preserved | ☐ | Phase 5A |
| **Batch order** | Select 3+ images → Extract Text | Sequential progress; Editor order matches selection | ☐ | |
| **Batch partial failure** | Include one corrupt/missing path if possible | Other images still produce results (`partialSuccess`) | ☐ | |
| **Cancel mid-batch** | Start batch → Cancel between images | Stops further images; keeps completed results | ☐ | |
| **Clipboard** | After success → Editor → Copy all | System clipboard contains edited text | ☐ | |
| **iOS Latin** | On iOS device: Latin script OCR | Latin works | ☐ | |
| **iOS Devanagari reject** | On iOS: select Devanagari → Extract Text | Explicit error; **no** silent Latin fallback | ☐ | |

## iOS verification notes

- Current Flutter ML Kit plugin: non-Latin scripts fall back to Latin internally — SnapText **rejects** Devanagari on iOS before calling the plugin.
- Do not claim Hindi OCR on iOS in this phase.
- Xcode project settings were not modified from Windows; verify on a Mac when available.
- A native Apple Vision path may be added later for better non-Latin iOS support.

## Privacy checks

- [ ] Airplane-mode OCR succeeds (proves no required network).
- [ ] No analytics payloads contain image bytes or document text (none added in Phase 3).

## Sign-off

| Item | Value |
|------|-------|
| Device / OS | |
| App build | debug APK / other |
| Tester | |
| Date | |
| Result | ☐ All critical tests passed |

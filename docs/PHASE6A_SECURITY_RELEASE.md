# Phase 6A — Security & Release Hardening Notes

## Secrets scan

- No hardcoded API keys, tokens, or passwords found in app source.
- No committed keystores or `key.properties`.
- `android/local.properties` is machine-local (now gitignored).
- OCR exception messages do not echo filesystem paths to users.

## Permissions (merged debug observation)

| Permission | Source / purpose |
|------------|------------------|
| `INTERNET` | Debug/profile Flutter tooling; also pulled transitively with Google components |
| `ACCESS_NETWORK_STATE` | Observed via Google/ML Kit related merges |
| Camera / photos | Via system Photo Picker / Play services Document Scanner; `image_picker` does not declare classic `CAMERA` in its manifest (modern picker flow) |

No `MANAGE_EXTERNAL_STORAGE`, contacts, microphone, or location requested by SnapText manifests.

## Local document protection

- Images: app documents dir `SnapText/selected_images`
- SQLite: app documents database path
- Share: `share_plus` FileProvider (non-exported, grant URI)
- Wipe: Delete local data removes DB/images/selections as implemented

## Backup

**Before Phase 6A:** Android default `allowBackup` (effectively enabled) could
include app data in Auto Backup / transfer.

**After Phase 6A:** `android:allowBackup="false"` plus exclude rules in
`backup_rules.xml` / `data_extraction_rules.xml` for privacy-preserving offline
documents.

## Release signing

- Debug signing **removed** from release build type.
- Release requires `android/key.properties` + upload keystore.
- Missing credentials → Gradle fails early (verified: `flutter build appbundle --release` exits with clear message).
- Debug APK still builds for local QA.

## R8

- Release minify uses Flutter/AGP defaults.
- Minimal `proguard-rules.pro` added: `-dontwarn` for unused ML Kit CJK option classes referenced by the Flutter plugin but not packaged; keep rules for text recognition entry points.
- No aggressive custom shrinking beyond that.

## Obfuscation

Use Flutter flags on release AAB (after keystore is configured):

`--obfuscate --split-debug-info=<private dir>`

## Intentionally skipped (Phase 6A)

Pinning, HMAC, freeRASP, root detection, decoy/anti-LLM measures, backend
migration, Analytics — out of scope for this offline app phase.

## Phase 6B follow-up (AdMob)

AdMob + UMP were added in Phase 6B. See:

- `docs/PHASE6B_ADMOB_INTEGRATION.md`
- `docs/PHASE6B_ADMOB_SETUP.md`
- Updated `docs/PRIVACY_POLICY_DRAFT.md`
- Updated `docs/PLAY_CONSOLE_DATA_SAFETY_WORKSHEET.md`

Permissions note after AdMob: `INTERNET` and `ACCESS_NETWORK_STATE` remain
required by Google Mobile Ads / Play services merges for ad and consent
requests. Do not remove them blindly. Document images and OCR text are still
not uploaded by SnapText to AdMob.

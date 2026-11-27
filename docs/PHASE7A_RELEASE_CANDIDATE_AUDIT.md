# Phase 7A — Release candidate audit

Audited: 2026-11-27 against `D:\Projects\snaptext`
Flutter: 3.50.1 / Dart 3.14.0
Validation: `flutter analyze` clean · `flutter test` **190 passed** · website `npm run build` OK (Next.js **15.1.11**) · `scripts/release_preflight.ps1` → **20 PASS / 5 WARN / 1 FAIL** (not Play-ready)

## Identity

| Item | Value | Status |
|------|-------|--------|
| Application ID | `com.snaptext.snaptext` | OK — do not change |
| Label | SnapText | OK |
| Version | `1.0.0+1` | OK — unchanged |
| compile/target/min SDK | Flutter defaults (`flutter.*SdkVersion`) | OK for current Flutter |

## Security / secrets

| Check | Result |
|-------|--------|
| Upload keystore in Git | Not present (gitignored) |
| `key.properties` | Gitignored; release fails without it |
| Debug signing for release | Blocked by Gradle gate |
| AdMob sample IDs in debug | Yes (intentional) |
| AdMob sample IDs as live release ads | Dart disables ads without real dart-defines |
| RevenueCat public key only | `REVENUECAT_ANDROID_API_KEY` dart-define |
| RC secret / Play service account in repo | Not found; gitignored patterns present |
| Private OCR samples | Gitignored under `tools/ocr_eval/private_samples/` |
| Privacy/Terms/Play/Support URLs | Empty until dart-define / env configured |

## Monetization

- AdMob Home native + UMP (Phase 6B)
- RevenueCat Pro monthly/annual (Phase 6C)
- Pricing policy Phase 7A: USD default + INR India only

## Git

- Branch: `main`
- Remote: `https://github.com/kartik-singhhh03/snaptext.git`
- Commits: **none yet** (all files untracked)
- Action: developer must review, commit, then push — not automated here

## Disk (audit machine)

C: ~14.5 GB free · D: ~24 GB free — Gradle builds possible; monitor C: before large releases.

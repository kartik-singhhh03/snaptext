# SnapText — Phase 5 Play Store Readiness Audit

Date: 2026-11-26
Project: `D:\Projects\snaptext`
Package / applicationId: `com.snaptext.snaptext`

## Existing configuration

| Item | Status |
|------|--------|
| Display name (`android:label`) | SnapText |
| applicationId | `com.snaptext.snaptext` |
| Version name / code | `1.0.0` / `1` (`pubspec.yaml`) |
| minSdk / targetSdk / compileSdk | Flutter defaults (`flutter.minSdkVersion` etc.) |
| App icon | Default Flutter `@mipmap/ic_launcher` |
| Splash / launch theme | Default Flutter `LaunchTheme` / `launch_background` |
| Main manifest INTERNET | **Absent** (offline-friendly) |
| Debug/profile INTERNET | Present for Flutter tooling only |
| MANAGE_EXTERNAL_STORAGE | **Absent** |
| Devanagari ML Kit model | Bundled via `text-recognition-devanagari:16.0.1` |
| Release signing | **Uses debug signing** (`signingConfig = debug`) |
| Hosted privacy policy URL | **Missing** (in-app privacy summary only) |
| Store listing assets | Not prepared |
| Monetization / ads / auth | Not in V1 scope |

## Missing configuration / future actions

1. Create a Play App Signing / upload keystore (do **not** commit secrets). Wire `signingConfigs.release` in `android/app/build.gradle.kts`.
2. Publish a hosted privacy policy URL covering on-device OCR, local storage, camera/photos, and sharing.
3. Replace default launcher icon and splash with final brand assets.
4. Confirm final `applicationId` / package naming before first Play upload (changing later is painful).
5. Prepare store listing: short/full description, screenshots, feature graphic, content rating questionnaire.
6. Complete Data safety form: on-device processing; no SnapText-operated cloud collection for OCR.
7. Run `flutter build appbundle` with release signing and test the AAB on an internal testing track.
8. Decide whether Premium UI remains informational or is gated until monetization ships.

## Known release blockers

| Blocker | Severity |
|---------|----------|
| Release builds signed with debug keys | **Critical** for Play production |
| No hosted privacy policy URL | **High** for Play Console |
| Default Flutter icon / splash | Medium (brand / review quality) |
| Hindi PDF complex shaping incomplete | Medium product limitation (documented; TXT recommended) |
| Physical device QA not fully signed off | High before production launch |

## Release build requirements

```powershell
$env:PUB_CACHE='D:\FlutterPubCache'
$env:GRADLE_USER_HOME='D:\GradleCache'
$env:TEMP='D:\Temp'; $env:TMP='D:\Temp'
$env:ANDROID_SDK_ROOT='D:\Android\Sdk'
$env:JAVA_HOME='D:\Apps\AndroidStudio\jbr'
cd D:\Projects\snaptext
C:\src\flutter\bin\flutter.bat build appbundle --release
```

Requires a configured release keystore. Until then, use debug APK only for local QA:

```powershell
C:\src\flutter\bin\flutter.bat build apk --debug
```

## Signing status

**Not production-ready.** `android/app/build.gradle.kts` currently assigns the debug signing config to the release build type so `flutter run --release` works locally. No keystore was generated in Phase 5 (requires explicit authorization).

## Privacy / permissions summary for listing drafts

- OCR: on-device ML Kit (Latin + Devanagari on Android; Latin on iOS).
- Storage: app-private documents, images, SQLite; exports via system share sheet.
- No SnapText backend login, analytics SDK, or mandatory network for core flows.
- Camera / photo library accessed through system pickers / capture intents.

Do not claim certifications, third-party audits, or “zero data collection” beyond what the Data safety form accurately describes.

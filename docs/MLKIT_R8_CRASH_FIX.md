# ML Kit startup crash fix (Play Internal Testing)

## Symptom

Release / Play Internal Testing builds crash on launch (Samsung Galaxy M53, Android 16):

```text
FATAL EXCEPTION: main
Unable to get provider com.google.mlkit.common.internal.MlKitInitProvider
Caused by: Unsatisfied dependency for component
  com.google.mlkit.vision.text.internal.zzo
  class p80
```

Crash happens in `ContentProvider` attach, before Flutter `MainActivity`.

## Evidence

| Item | Finding |
|------|---------|
| Flutter release | `isMinifyEnabled = true`, `isShrinkResources = true` (Flutter Gradle plugin default) |
| AGP | `9.3.1` (R8 full mode) |
| Mapping | `com.google.mlkit.common.sdkinternal.ExecutorSelector -> p80` |
| Component | `zzo` requires `ExecutorSelector` via ML Kit DI |
| Prior rules | Only kept `vision.text.**` + `mlkit_vision_text_common.**` — not enough for common DI / reflective registrars |

Dependencies (consistent; not a version clash):

- Plugin `google_mlkit_text_recognition` 1.0.3 → `com.google.mlkit:text-recognition:16.0.1`
- App also ships `com.google.mlkit:text-recognition-devanagari:16.0.1`
- Document scanner: `play-services-mlkit-document-scanner:16.0.0`
- Shared `com.google.mlkit:common:18.11.0`

## Root cause

R8 full-mode optimization broke ML Kit’s reflective Firebase `ComponentRegistrar` graph that provides `ExecutorSelector` to text-recognition internals during `MlKitInitProvider` init.

## Fix

Expand `android/app/proguard-rules.pro` to:

1. Keep `ComponentRegistrar` implementations and their no-arg constructors.
2. Keep `com.google.mlkit.**` and related GMS internal ML Kit packages.
3. Keep Room database no-arg constructors (`WorkDatabase_Impl`) required by WorkManager under AGP 9 `strictFullModeForKeepRules`.
4. Keep runtime annotation attributes used by the component runtime.
5. Retain existing `-dontwarn` for unused CJK option classes.

Device validation after (1)+(2) alone eliminated the MlKitInitProvider crash; the next failure was WorkDatabase reflection. Adding (3) addresses that.

Minify/shrink remain enabled (no permanent disable). Version bumped to `1.0.0+2` for the next Play upload.

## Not changed

- OCR algorithms / scripts
- App ID `com.snaptext.snaptext`
- AdMob / RevenueCat product IDs
- No OCR engine replacement

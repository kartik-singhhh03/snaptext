# Phase 6B — AdMob Setup Guide

AdMob App ID and ad unit IDs are **public configuration**, not secrets. Still
never ship Google’s sample IDs in a Play Store build that serves ads.

## 1. Create an AdMob account

1. Open [https://admob.google.com/](https://admob.google.com/) with the publisher Google account.
2. Accept AdMob terms.
3. Complete payment / country details as required by Google.

## 2. Register the Android app

1. Apps → Add app → Android.
2. Package name: `com.snaptext.snaptext`.
3. Copy the **AdMob App ID** (`ca-app-pub-xxxxxxxx~yyyyyyyyyy`).

## 3. Create a Native ad unit

1. In the app → Ad units → Add ad unit → **Native**.
2. Name it e.g. `home_native`.
3. Copy the **Ad unit ID** (`ca-app-pub-xxxxxxxx/zzzzzzzzzz`).

## 4. Configure UMP privacy messaging

1. In AdMob → Privacy & messaging.
2. Create / publish the GDPR (and other required) messages for this app.
3. Without a published message, production consent behavior is incomplete even
   if the Flutter UMP API is integrated.

## 5. Test IDs (debug only)

| Purpose | Value |
|---------|-------|
| Android test App ID | `ca-app-pub-3940256099942544~3347511713` |
| Android test Native unit | `ca-app-pub-3940256099942544/2247696110` |

Debug builds always use these in Dart (`AdConfig`) and in the debug
`APPLICATION_ID` manifest placeholder.

## 6. Production IDs

### Android manifest App ID

1. Copy `android/ads.properties.example` → `android/ads.properties` (gitignored).
2. Set:

```
admobAppId=ca-app-pub-xxxxxxxx~yyyyyyyyyy
```

### Flutter dart-defines (required for release ads)

```bash
flutter build appbundle --release ^
  --dart-define=ADMOB_APP_ID=ca-app-pub-xxxxxxxx~yyyyyyyyyy ^
  --dart-define=ADMOB_NATIVE_UNIT_ID=ca-app-pub-xxxxxxxx/zzzzzzzzzz
```

If either define is missing or still contains Google’s sample ID, **release ads
stay disabled** in Dart (`AdConfig.hasProductionIds == false`).

## 7. Test-device registration

1. Run a debug build; check logcat for the hashed device ID AdMob prints.
2. AdMob → Settings → Test devices → add the ID.
3. Or rely on Google sample units in debug (already configured).

## 8. Debug verification

1. `flutter run --debug` on a device with network.
2. Complete UMP form if shown (use debug geography only when intentionally testing EEA).
3. Confirm Home shows a **Sponsored** native test ad after recent documents.
4. Confirm Scanner / Editor / Preview / Export / History have **no** ads.
5. Airplane mode: app works; ad placement hides.

## 9. Production checklist

- [ ] Real AdMob App ID in `ads.properties` (not sample)
- [ ] Matching `ADMOB_APP_ID` + `ADMOB_NATIVE_UNIT_ID` dart-defines
- [ ] UMP privacy message published
- [ ] Privacy policy URL updated for ads
- [ ] Play Data Safety ads answers updated
- [ ] Age / Families policy decided (do not guess)
- [ ] Upload keystore configured (Phase 6A)
- [ ] No sample IDs in the release AAB (inspect merged manifest)
- [ ] Manual QA on Samsung M53 with test devices first, then limited live traffic

## 10. Disable advertising safely

- Omit production dart-defines → Dart disables ad requests in release.
- Or set future Pro entitlement (Phase 6C) to hide Home placement.
- Do not leave sample IDs in a Play-bound AAB that claims live ads.

## 11. Troubleshooting

| Symptom | Check |
|---------|--------|
| No ad in debug | Network, consent (`canRequestAds`), logcat AdMob errors |
| Crash on launch | `APPLICATION_ID` meta-data missing / invalid |
| Release has no ads | Missing dart-defines or sample IDs rejected by `AdConfig` |
| Consent every screen | Should not happen — bootstrap once via `adBootstrapProvider` |
| Blank hole on Home | Should not happen — failed loads hide the widget |
| Policy form missing | Publish UMP message in AdMob console |

## 12. Paths used by this project

- Project: `D:\Projects\snaptext`
- Flutter: `C:\src\flutter`
- Pub cache: `D:\FlutterPubCache`

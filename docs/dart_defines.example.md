# Example build defines (no secrets)

Public client keys only. Replace placeholders with real values from AdMob /
RevenueCat dashboards — never invent production IDs.

Website (policy / app-ads.txt): `https://snaptext-xi.vercel.app`

```bash
flutter run --dart-define=REVENUECAT_ANDROID_API_KEY=goog_YOUR_PUBLIC_SDK_KEY

flutter build appbundle --release ^
  --dart-define=REVENUECAT_ANDROID_API_KEY=goog_YOUR_PUBLIC_SDK_KEY ^
  --dart-define=ADMOB_APP_ID=ca-app-pub-xxxx~yyyy ^
  --dart-define=ADMOB_NATIVE_UNIT_ID=ca-app-pub-xxxx/zzzz ^
  --dart-define=PRIVACY_POLICY_URL=https://snaptext-xi.vercel.app/privacy ^
  --dart-define=TERMS_OF_USE_URL=https://snaptext-xi.vercel.app/terms ^
  --dart-define=SUPPORT_EMAIL=kartiksingh37193@gmail.com ^
  --dart-define=PLAY_STORE_URL=https://play.google.com/store/apps/details?id=com.snaptext.snaptext
```

Also create gitignored `android/ads.properties` with the **same** AdMob App ID
used in `ADMOB_APP_ID` (manifest `APPLICATION_ID`). The native unit ID is Dart-only.

Never put RevenueCat secret API keys or Play service-account JSON in dart-defines.

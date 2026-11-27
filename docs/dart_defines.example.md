# Example build defines (no secrets)

Public client keys only:

```bash
flutter run --dart-define=REVENUECAT_ANDROID_API_KEY=goog_YOUR_PUBLIC_SDK_KEY

flutter build appbundle --release ^
  --dart-define=REVENUECAT_ANDROID_API_KEY=goog_YOUR_PUBLIC_SDK_KEY ^
  --dart-define=ADMOB_APP_ID=ca-app-pub-xxxx~yyyy ^
  --dart-define=ADMOB_NATIVE_UNIT_ID=ca-app-pub-xxxx/zzzz ^
  --dart-define=PRIVACY_POLICY_URL=https://YOUR_DOMAIN/privacy ^
  --dart-define=TERMS_OF_USE_URL=https://YOUR_DOMAIN/terms ^
  --dart-define=SUPPORT_EMAIL=support@YOUR_DOMAIN ^
  --dart-define=PLAY_STORE_URL=https://play.google.com/store/apps/details?id=com.snaptext.snaptext
```

Never put RevenueCat secret API keys or Play service-account JSON in dart-defines.

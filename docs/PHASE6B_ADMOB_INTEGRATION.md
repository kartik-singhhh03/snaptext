# Phase 6B — AdMob Integration Summary

## Scope

- Package: `google_mobile_ads` **9.2.0** (resolved).
- One **Home** compact native ad (official small native template).
- Google **UMP** consent before ad requests when required.
- Debug: Google sample App ID + native unit ID.
- Release: ads stay **disabled** unless real IDs are supplied via dart-define
  (and matching `android/ads.properties` for the manifest App ID).
- No interstitial, app-open, rewarded, or workflow-interrupting ads.
- No RevenueCat / Play Billing / Pro purchase UI in this phase (Pro hook only).

## Architecture

```
lib/services/ads/
  ad_config.dart
  ad_consent_service.dart
  ad_initialization_service.dart
  native_ad_service.dart
  ad_providers.dart
  widgets/home_native_ad_widget.dart
```

Startup (`SnapTextApp`): non-blocking `adBootstrapProvider` after first frame.
Home: `HomeNativeAdWidget` after recent documents / empty state, before Pro link.
Settings: **Advertising privacy options** only when UMP requires it.

## Placement rules

Shown: Home feed only, clearly labelled **Sponsored**.
Not shown: Scanner, Preview, OCR, Verify, Editor, Export, History, Settings body.

## Offline / failure

Consent or ad load failure → hide placement; no blank hole; no crash; no tight retry loop.
Core OCR and documents remain usable offline.

## Pro entitlement (Phase 6C+)

Home ads hide via `homeAdPlacementEnabledProvider` when SnapText Pro is
`active`, and while entitlement is `loading` / `unknown`. See
`docs/PHASE6C_SUBSCRIPTIONS.md` and `docs/PHASE9_MONETIZATION_READINESS.md`.

## Direct sponsorships

Not implemented. Future manual sponsorships must stay separate from AdMob
inventory and remain clearly labelled.

## Merged Android permissions (debug observation)

In addition to prior ML Kit / Flutter merges, AdMob pulls (observed):

- `INTERNET` — ad/consent requests and Flutter tooling
- `ACCESS_NETWORK_STATE` — connectivity checks for ads SDK
- `com.google.android.gms.permission.AD_ID`
- `ACCESS_ADSERVICES_AD_ID` / `ATTRIBUTION` / `TOPICS`
- `WAKE_LOCK` (and related Play services support permissions)

Do not strip these blindly; they are required by the linked Google ads stack.
Declare Advertising ID use in Play Console when shipping ads.

## Production monetization status

**Not active** until the developer configures AdMob account, UMP privacy message,
production App ID, native unit ID, and verifies on device. Linking the SDK and
rendering Google **test** ads does not mean revenue is being earned.

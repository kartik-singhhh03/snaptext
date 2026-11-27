# Play Console — Data Safety Worksheet (draft)

Fill in Play Console only after confirming against the **final** release APK/AAB
and dependency list. Mark `[CONFIRM]` items yourself.

App: **SnapText** (`com.snaptext.snaptext`)
Build reviewed: Phase 6C (AdMob + UMP + RevenueCat / Play Billing subscriptions)

## Does your app collect or share user data?

**Working answer for SnapText core features:**
The app creates and stores user content (images, OCR text, settings) **on device**.
SnapText does not send documents to a SnapText backend.

However, **Google Play services / ML Kit / Document Scanner / AdMob / UMP /
Play Billing / RevenueCat** may involve Google or RevenueCat infrastructure
(model delivery, advertising, consent, purchase validation). Treat SDK behavior
carefully — do not answer “No data collected” if Play’s questionnaire considers
SDK collection.

Recommended approach:

1. Declare **on-device** processing of Photos and User-generated content for app
   functionality.
2. Declare **ads** and review Google’s current Mobile Ads / AdMob Data Safety
   disclosures for shared data types.
3. Declare **in-app purchases / subscriptions** and review RevenueCat + Play
   Billing disclosures (`[CONFIRM]`).
4. `[CONFIRM]` final answers with Play’s latest Data Safety definitions.

## Data types (app-controlled)

| Data type | Collected by SnapText app? | Shared by SnapText to other companies? | Purpose |
|-----------|----------------------------|----------------------------------------|---------|
| Photos and videos | Yes (user-selected / captured), on-device | No (unless user shares via system share sheet). **Not sent to AdMob or RevenueCat.** | App functionality |
| Files and docs / user content | Yes (OCR text, titles), on-device | No (unless user exports/shares). **Not sent to AdMob or RevenueCat.** | App functionality |
| Purchases / subscription status | Via Google Play + RevenueCat when Pro is configured | Shared with Google Play / RevenueCat for validation — `[CONFIRM]` categories | App functionality (Pro) |
| App activity / diagnostics | No first-party analytics in Phase 6B | N/A for SnapText | — |
| Personal info (name, email account) | Not collected by SnapText | N/A | — |
| Location | Not used by SnapText | N/A | — |
| Contacts / microphone | Not used | N/A | — |

## Advertising SDK (Google Mobile Ads / UMP)

| Topic | Phase 6B guidance |
|-------|-------------------|
| Ads declared? | **Yes** when shipping a build with production AdMob IDs and live requests |
| Ad format | One Home-screen **native** ad only |
| Personalization | Depends on UMP consent / region; `[CONFIRM]` Play “ads” answers |
| Device / advertising ID | Merged manifest includes `AD_ID` / Ad Services permissions from Google Mobile Ads — `[CONFIRM]` Play Advertising ID declaration + Google disclosure |
| Diagnostics for ads | May be processed by Google — `[CONFIRM]` |
| Document content to ads | **No** — SnapText does not pass images or OCR text to AdMob |

Until production AdMob IDs are configured, Dart-side ads remain **disabled** in
release builds even though the SDK is linked. Do not declare “ads are active”
for a store listing that never requests ads — but still audit the linked SDK
if the binary includes it.

## Ephemeral processing

OCR runs on-device. Temporary preprocess/export files may exist briefly.

## Security practices

- Data encrypted in transit: N/A for SnapText backend (none). AdMob/UMP use
  Google’s transport. System share uses the destination app’s transport.
- Users can request deletion: in-app Delete local data / uninstall; advertising
  privacy options when required by UMP.
- `[CONFIRM]` whether you commit to a deletion request email process.

## Independent security review

No — not claimed.

## Ads

**Yes (optional Home native ad via AdMob)** when production AdMob IDs and UMP
privacy messaging are configured. Active **SnapText Pro** subscribers must not
receive ads. Until IDs are live, treat answers as “SDK present; live ads not
configured” and do not claim ad revenue is active.

## Subscriptions

**Yes (SnapText Pro monthly / annual via Google Play Billing + RevenueCat)** when
products and RevenueCat are configured. Until testing-track purchases succeed,
do not claim subscription revenue is live.

## Privacy policy URL

`[PLACEHOLDER — must be public HTTPS]`

## Notes for developer

- Camera / gallery access is for features the user initiates.
- Document Scanner first-use may download models via Play services.
- Android backup disabled for app data (`allowBackup=false`).
- Re-audit this sheet if you add Firebase, crash reporting, accounts, or more ad formats.
- See `docs/PHASE6B_ADMOB_SETUP.md` for account and ID configuration.

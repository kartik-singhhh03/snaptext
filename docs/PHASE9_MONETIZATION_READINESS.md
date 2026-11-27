# Phase 9 — AdMob + RevenueCat Monetization Readiness

**App version documented:** `1.0.0+3`
**Package:** `com.snaptext.snaptext`
**Website:** `https://snaptext-xi.vercel.app`
**Status:** Flutter-side integration is implemented and gated. Live monetization is **not** complete until external dashboards, credentials, sandbox purchases, and a production-configured AAB are verified.

This phase audits and documents the existing Phase 6B / 6C work. It does **not** invent AdMob IDs, RevenueCat secret keys, or Play service-account JSON.

---

## 1. Existing implementation summary

### Audit matrix

| Component | Status | Notes |
|-----------|--------|-------|
| `google_mobile_ads` + Home native ad | **Implemented** | Home only; labelled Sponsored |
| Placement name `Home_Native_Ad` | **Documented** | Console label in `AdConfig.homeNativePlacementName` — create unit with this name |
| UMP consent before ad requests | **Implemented** | `AdConsentService` → then Mobile Ads init |
| Debug Google sample IDs | **Implemented** | App ID `~3347511713`, native `/2247696110` |
| Release ads without real IDs | **Implemented** | `AdConfig.adsEnabled == false` |
| Reject sample IDs in release | **Implemented** | `hasProductionIds` rejects `3940256099942544` |
| Android `APPLICATION_ID` vs Dart unit ID | **Implemented** | Distinct: `ads.properties` / gradle vs `ADMOB_NATIVE_UNIT_ID` |
| Pro hides Home ads | **Implemented** | `homeAdPlacementEnabledProvider` |
| Ads withheld while loading/unknown | **Implemented** | Conservative gating |
| Failed ad load hides placement | **Implemented** | No crash / no blank hole |
| OCR / scan content not sent to ads | **Implemented** | Empty `AdRequest()` only |
| `app-ads.txt` example + generator | **Implemented** | Example only in Git; generate with real `pub-…` |
| Live `app-ads.txt` with real publisher | **Missing (external)** | Need AdMob publisher ID + deploy |
| RevenueCat `purchases_flutter` | **Implemented** | Anonymous SDK configure |
| Entitlement `pro` | **Implemented** | `CustomerInfo.entitlements.active['pro']` |
| Offering `default` + `$rc_monthly` / `$rc_annual` | **Implemented** | Identifiers in `SubscriptionConfig` |
| Localized Play prices in UI | **Implemented** | `StoreProduct.priceString` |
| Purchase / restore / manage | **Implemented** | Cancel / pending / already-owned handled |
| Free tier usable offline | **Implemented** | Missing RC key → `notConfigured` |
| Play products active | **Missing (external)** | Create `snaptext_pro` + base plans |
| RevenueCat project + Play link | **Missing (external)** | Public `goog_…` key + service account upload |
| Sandbox purchase verified | **Missing (external)** | Needs signed AAB on testing track |
| Production ads live | **Missing (external)** | Real App ID + native unit + UMP message + app-ads.txt |

### Architecture (unchanged)

```
lib/services/ads/          — AdConfig, UMP, bootstrap, NativeAdService, HomeNativeAdWidget
lib/services/subscription/ — SubscriptionConfig, RevenueCat service, paywall models/providers
android/ads.properties     — gitignored release App ID for manifest
website/public/            — app-ads.txt.example (+ generated app-ads.txt locally)
```

Startup order: subscription initialize → entitlement known → ads bootstrap (consent → Mobile Ads) → Home may load native ad.

---

## 2. AdMob dashboard setup

1. Open [AdMob](https://admob.google.com/) with the Google account that owns the app.
2. Add / select Android app package **`com.snaptext.snaptext`**.
3. Create **App ID** (format `ca-app-pub-################~##########`).
4. Create a **Native** ad unit named exactly **`Home_Native_Ad`**.
5. Copy the native **unit ID** (`ca-app-pub-################/##########`) — this is **not** the App ID.
6. Configure a **UMP / Privacy & messaging** GDPR (and other) message for the app.
7. Do **not** use Google sample IDs (`3940256099942544…`) in Play store builds.

### Where each ID goes

| Value | Where |
|-------|--------|
| AdMob App ID | `android/ads.properties` → `admobAppId=…` **and** `--dart-define=ADMOB_APP_ID=…` |
| Native unit ID | `--dart-define=ADMOB_NATIVE_UNIT_ID=…` only (Dart) |
| Publisher ID (`pub-` + 16 digits) | `app-ads.txt` only (website) — **not** the App ID |

---

## 3. UMP configuration

1. In AdMob → **Privacy & messaging**, create/publish the consent message for the SnapText Android app.
2. App calls `requestConsentInfoUpdate` then `loadAndShowConsentFormIfRequired` before Mobile Ads init.
3. If consent does not allow ads → no init / no requests; Home placement stays hidden.
4. Settings exposes **Advertising privacy options** when UMP reports it is required.
5. Debug EEA geography can be forced in debug builds for form testing (`debugGeographyEea`).

---

## 4. Publisher ID and app-ads.txt

### Find Publisher ID in AdMob

1. AdMob → **Settings** (account / app settings depending on Console layout).
2. Copy **Publisher ID**: `pub-` + **exactly 16 digits**.

### Generate (local, no secrets)

```powershell
cd D:\Projects\snaptext
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\generate_app_ads_txt.ps1 -PublisherId pub-YOUR16DIGITS
```

### Host

Production URL must return HTTP 200:

```text
https://snaptext-xi.vercel.app/app-ads.txt
```

Preserve `website/public/app-ads.txt.example`. Do not commit a fake publisher ID. After generating a real file, deploy the website, then verify in AdMob / Play that the developer site matches.

---

## 5. RevenueCat dashboard setup

Follow in order (never paste secret keys or service-account JSON into Git or chat):

1. Create or open the **SnapText** RevenueCat project.
2. Add **Google Play Android** app with package `com.snaptext.snaptext`.
3. Copy the **Android public SDK key** (`goog_…`) for dart-defines only.
4. Connect Play Console / Google Cloud **service account** by uploading JSON **inside RevenueCat** (not the repo).
5. Import / create store products:
   - `snaptext_pro:monthly`
   - `snaptext_pro:annual`
6. Create entitlement **`pro`** and attach **both** products.
7. Create offering **`default`** (set as current).
8. Map packages:
   - `$rc_monthly` → `snaptext_pro:monthly`
   - `$rc_annual` → `snaptext_pro:annual`
9. Configure Play RTDN as RevenueCat documents; wait for credential propagation.
10. Sandbox: signed AAB on Play testing track → purchase monthly/annual → confirm `pro` → restore → cancel → entitlement expires.

Identifiers must match `SubscriptionConfig` — do not rename working IDs.

---

## 6. Google Play subscription configuration

**Play Console → Monetize with Play → Products → Subscriptions**

| Field | Value |
|-------|--------|
| Subscription product ID | `snaptext_pro` (immutable once created) |
| Base plan | `monthly` — period **P1M**, auto-renewing |
| Base plan | `annual` — period **P1Y**, auto-renewing |

### Pricing (Console only — never hardcode in Flutter)

| Market | Monthly | Annual |
|--------|---------|--------|
| International / default template | **USD 1.99** | **USD 14.99** |
| India override | **INR 99** | **INR 699** |

Workflow (exact labels vary by Console revision):

1. Create subscription `snaptext_pro`.
2. Add base plan `monthly` → set USD default → set India INR override → allow automatic conversion for other countries → activate.
3. Add base plan `annual` similarly → activate.
4. Do **not** enable free trials / intro offers unless explicitly approved later.
5. Complete payments / tax profile before testers can purchase.
6. Upload a **signed** AAB to internal testing; add license / internal testers; install via Play (not sideloaded debug) for real billing.

Source of truth: `docs/INTERNATIONAL_PRICING_MATRIX.md`.

---

## 7. Production key configuration

| Define / file | Origin | Entered where | Safe if missing |
|---------------|--------|---------------|-----------------|
| `ADMOB_APP_ID` | AdMob App settings | Flutter `--dart-define` | Ads disabled in release |
| `ADMOB_NATIVE_UNIT_ID` | AdMob Native unit `Home_Native_Ad` | Flutter `--dart-define` | Ads disabled in release |
| `android/ads.properties` → `admobAppId` | Same App ID | Gitignored file for Gradle manifest | Sample placeholder App ID; Dart still disables ads |
| `REVENUECAT_ANDROID_API_KEY` | RevenueCat Android public SDK key | Flutter `--dart-define` | `notConfigured`; free app works |
| `PRIVACY_POLICY_URL` | Hosted site | dart-define | Store / paywall links incomplete |
| `TERMS_OF_USE_URL` | Hosted site | dart-define | Store / paywall links incomplete |
| `SUPPORT_EMAIL` | Your support inbox | dart-define | Contact incomplete |
| `PLAY_STORE_URL` | Play listing | dart-define | Optional convenience |
| RevenueCat **secret** API key | RevenueCat | Dashboard / CI only — **never Flutter** | N/A |
| Play service-account JSON | Google Cloud | RevenueCat upload only — **never Git** | N/A |

Example command shape: `docs/dart_defines.example.md`.

---

## 8. Sandbox testing procedure

1. Build signed AAB with real (or test-track) dart-defines as needed.
2. Upload to Play **internal testing**; install from the testing link.
3. **RevenueCat / Play**
   - Monthly purchase → `pro` active → Home ad gone without restart.
   - Annual purchase path.
   - Restore on same Google account.
   - Cancel in Play → after expiry, entitlement inactive → ads may return (subject to consent).
   - Cancel mid-sheet → no charge; status unchanged.
4. **AdMob**
   - Non-Pro + consent allows → Home Sponsored native loads or fails closed.
   - Pro → no Home ad.
   - Decline consent → no ad requests.
5. Confirm scanner / editor / export never show ads.
6. Confirm OCR text is never attached to ad requests.

---

## 9. Final production build procedure

1. Fill `android/ads.properties` (gitignored) with real App ID.
2. Generate and deploy real `app-ads.txt` to `https://snaptext-xi.vercel.app/app-ads.txt`.
3. Build with production dart-defines (AdMob + RevenueCat public key + policy URLs).
4. Run `scripts/release_preflight.ps1`.
5. `flutter analyze` + `flutter test`.
6. `flutter build appbundle --release` with the same dart-defines.
7. Upload to internal testing; complete sandbox checklist above.
8. Only then promote when AdMob / RevenueCat / Play all show healthy serving and purchases.

Do **not** ship live ads using Google sample IDs.

---

## 10. Remaining blockers

1. Real AdMob App ID + `Home_Native_Ad` native unit ID.
2. AdMob UMP privacy message published for the app.
3. Real AdMob publisher ID → generate/deploy `app-ads.txt`.
4. Play subscription `snaptext_pro` with active `monthly` / `annual` base plans and prices.
5. RevenueCat project: public `goog_…` key, products, `pro` entitlement, `default` offering, Play credentials.
6. Signed testing-track purchase + restore + expiry verification.
7. Hosted Privacy / Terms URLs wired via dart-defines (site already on Vercel).

**Monetization is not fully configured** until those external steps and purchase verification succeed.

---

## Related docs

- `docs/PHASE6B_ADMOB_SETUP.md` / `PHASE6B_ADMOB_INTEGRATION.md`
- `docs/PHASE6C_SUBSCRIPTIONS.md` / `PHASE6C_REVENUECAT_SETUP.md`
- `docs/ADMOB_APP_ADS_TXT_SETUP.md`
- `docs/INTERNATIONAL_PRICING_MATRIX.md`
- `docs/dart_defines.example.md`
- `docs/EXTERNAL_LAUNCH_ACTIONS.md`

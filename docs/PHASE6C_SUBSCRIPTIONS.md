# Phase 6C — SnapText Pro Subscriptions

## Product design

| Item | Value |
|------|-------|
| Google Play subscription ID | `snaptext_pro` |
| Monthly base plan ID | `monthly` (P1M) |
| Annual base plan ID | `annual` (P1Y) |
| Proposed India prices | ₹99/month, ₹699/year (Play Console only) |
| RevenueCat entitlement | `pro` |
| Offering | `default` |
| Packages | `$rc_monthly`, `$rc_annual` |
| Store product IDs (RC / SDK) | `snaptext_pro:monthly`, `snaptext_pro:annual` |

Both plans grant the same ongoing benefit: **ad-free SnapText** (Home native ad suppressed).

Basic scanning, OCR (English/Hindi/Auto), editing, history, TXT export, and
standard PDF export remain free.

## SDK

- `purchases_flutter` **12.0.0** (verified stable for Flutter 3.50 / Dart 3.14).
- `url_launcher` for Manage Subscription / policy links.
- No `purchases_ui_flutter` (custom Quiet Paper paywall).

## Public API key

```bash
flutter run --dart-define=REVENUECAT_ANDROID_API_KEY=goog_xxxxxxxx
```

Missing key → `ProEntitlementStatus.notConfigured`. Free features remain.
Purchase CTA is not offered as a working flow.

Never embed RevenueCat **secret** keys or Play service-account JSON in the app.

## Entitlement

Authoritative check:

`CustomerInfo.entitlements.active['pro']`

States: `loading` | `active` | `inactive` | `notConfigured` | `unknown`.

## AdMob interaction

1. Subscription initializes first (non-blocking for first paint).
2. Ads bootstrap waits until entitlement is not `loading`.
3. `active` / `loading` / `unknown` → no ad requests.
4. `inactive` / `notConfigured` → existing UMP + AdMob path.
5. On upgrade → dispose native ad + invalidate ad bootstrap immediately.

## Compliance notes

- Prices always from `StoreProduct.priceString` (never hardcoded UI prices).
- Auto-renewal and Google Play cancellation disclosed on the paywall.
- App usable without subscribing.
- OCR/documents stay on-device; purchase validation needs network (Play + RevenueCat).
- No document images/OCR text sent to RevenueCat.

## Launch Pro benefits (actual)

- Ad-free Home experience for the active subscription period.

## Recommended future Pro value (not implemented in 6C)

- Higher batch productivity tooling beyond free multi-page flows.
- Advanced Verify / Form Mode packs.
- Prefer ongoing features over one-time unlocks for subscription compliance.

## Verification status

App-side integration + fake tests: yes.
Live Play testing-track purchase: **not verified** until Console + RevenueCat are configured.

# Phase 6C — RevenueCat & Google Play Setup

Do **not** paste secret API keys or service-account JSON into Cursor chat or Git.

## A. Google Play Console

1. Open the `com.snaptext.snaptext` app in Play Console.
2. Monetize → Products → Subscriptions → Create subscription.
3. Product ID: **`snaptext_pro`** (immutable — choose carefully).
4. Add base plan **`monthly`**
   - Billing period: 1 month (`P1M`)
   - Auto-renewing
   - Price: proposed India **₹99** (set regional prices as needed)
   - Activate the base plan
5. Add base plan **`annual`**
   - Billing period: 1 year (`P1Y`)
   - Auto-renewing
   - Price: proposed India **₹699**
   - Activate the base plan
6. Complete tax / payments profile requirements before testers can purchase.

### License / internal testing

1. Upload a **signed** AAB to an internal testing track (requires upload keystore).
2. Add license testers / internal testers.
3. Install via the Play testing link (not a sideloaded debug APK for real billing).
4. Use test card / license tester flows — avoid real paid charges during validation.

## B. RevenueCat project

1. Create a RevenueCat project for SnapText.
2. Add an **Android** app with package `com.snaptext.snaptext`.
3. Copy the **Android public SDK key** (`goog_…`).
4. Configure builds with:

```bash
--dart-define=REVENUECAT_ANDROID_API_KEY=goog_YOUR_PUBLIC_KEY
```

5. Entitlement → create **`pro`**.
6. Products → import / add Google Play products:
   - RevenueCat product identifiers for new base plans:
     - `snaptext_pro:monthly`
     - `snaptext_pro:annual`
7. Attach **both** products to entitlement **`pro`**.
8. Offerings → create / set current offering identifier **`default`**.
9. Add packages:
   - Monthly → identifier `$rc_monthly` → product `snaptext_pro:monthly`
   - Annual → identifier `$rc_annual` → product `snaptext_pro:annual`
10. Connect Google Play credentials (service account) **inside the RevenueCat dashboard only**.
11. Configure Play real-time developer notifications (RTDN) as RevenueCat documents.
12. Wait for Google credentials to propagate (can take hours).

### Product mapping (dashboard → SDK)

| Play subscription | Base plan | RevenueCat / StoreProduct.identifier | RC package |
|-------------------|-----------|--------------------------------------|------------|
| `snaptext_pro` | `monthly` | `snaptext_pro:monthly` | `$rc_monthly` |
| `snaptext_pro` | `annual` | `snaptext_pro:annual` | `$rc_annual` |

Purchases in the app use **offering packages** (`Purchases.purchasePackage`), not raw product-id guesses.

## C. Google Play service account (safe handling)

1. In Google Cloud linked to Play Console, create a service account with Play Android Developer access as RevenueCat’s current docs require.
2. Download the JSON **once** to a private machine path outside the repo.
3. Upload that JSON **directly in RevenueCat** (Project settings → Google Play credentials).
4. Delete local copies you do not need.
5. Never commit the JSON under `D:\Projects\snaptext`, Android assets, or Dart code.

## D. App-side checklist

- [ ] Public SDK key via dart-define
- [ ] Offerings return monthly + annual with localized `priceString`
- [ ] Purchase → `entitlements.active['pro']` true
- [ ] Home ad removed without restart
- [ ] Restore on same Google account
- [ ] Manage subscription opens Play subscriptions URL
- [ ] Privacy / Terms public URLs filled in `AppConstants` when hosted

## E. Testing-track purchase checklist

1. Signed AAB on internal track
2. Base plans active
3. Tester account
4. Monthly purchase
5. Annual purchase
6. RevenueCat CustomerInfo shows `pro`
7. Ads suppressed
8. Restore
9. Cancel in Play → entitlement eventually inactive
10. No production rollout until validated

## F. Blockers until configured

- RevenueCat public Android SDK key
- Play subscription + base plans active
- RevenueCat products / entitlement / offering
- Play service-account linked in RevenueCat
- Signed AAB + testing track for real purchases
- Hosted Privacy / Terms URLs for store disclosure links

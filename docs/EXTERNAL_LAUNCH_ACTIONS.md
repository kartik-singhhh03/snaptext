# External launch actions

Nothing below was completed by the Phase 7A automation. Secrets stay out of git/chat.

## A. GitHub

1. Review `git status`
2. Commit locally (see safe commands in final report)
3. Push to `origin` (`kartik-singhhh03/snaptext`)
Payment: no

## B. Domain + Vercel Hobby (experimental)

1. Confirm Hobby **personal/non-commercial** eligibility for the intended use (reassess before monetization)
2. Optionally register a domain (not required for `*.vercel.app` prototype)
3. Import GitHub repo → Root Directory `website/` on **Hobby**
4. Set `NEXT_PUBLIC_SITE_URL`, support email, Play URL when real
5. DNS + SSL if using a custom domain
6. After AdMob publisher ID exists: generate and verify `/app-ads.txt`
Local files: `docs/WEBSITE_VERCEL_DEPLOYMENT.md`, `docs/ADMOB_APP_ADS_TXT_SETUP.md`, `docs/NEXTJS_SECURITY_AND_SUPPORT.md`
Payment: domain optional; **do not assume paid Vercel Pro** for this prototype; commercial stage may require a different plan
Hobby eligibility is **not** approved by Phase 7A.1 automation

## C–D. Play Console + App Signing

1. Create/select app `com.snaptext.snaptext`
2. Enroll Play App Signing
3. Create upload keystore; keep offline; fill `android/key.properties` (gitignored)
Local: `docs/RELEASE_SIGNING_GUIDE.md`
Payment: Play developer fee (if not already)

## E–F. Subscriptions + RevenueCat

1. Play product `snaptext_pro` + base plans; **USD 1.99 / 14.99** default; **INR 99 / 699** India
2. RevenueCat products, entitlement `pro`, offering `default`
3. Public SDK key via dart-define
4. Service account JSON uploaded **only** in RevenueCat
Local: `docs/PHASE9_MONETIZATION_READINESS.md`, `docs/PHASE6C_REVENUECAT_SETUP.md`, `docs/INTERNATIONAL_PRICING_MATRIX.md`

## G–H. AdMob + UMP

1. Real App ID + native unit named **`Home_Native_Ad`**
2. `ads.properties` + dart-defines
3. Publish UMP privacy message
4. Generate/deploy `https://snaptext-xi.vercel.app/app-ads.txt`
Local: `docs/PHASE9_MONETIZATION_READINESS.md`, `docs/PHASE6B_ADMOB_SETUP.md`, `docs/ADMOB_APP_ADS_TXT_SETUP.md`

## I–K. Privacy, Terms, audience, Data Safety

1. Host policy/terms HTTPS pages
2. Fill `PRIVACY_POLICY_URL` / `TERMS_OF_USE_URL` / support
3. Complete age worksheet
4. Submit Data Safety using `SDK_DATA_INVENTORY.md`
Local drafts under `docs/`

## L. Store listing graphics

Upload from `play_store/` after final screenshot refresh.

## M–N. Closed testing → production

1. Signed AAB → internal/closed track
2. License testers: ads + subscriptions
3. Production rollout when evidence complete

## Evidence to keep

- Screenshots of Console prices (USD + INR)
- RevenueCat offering screenshot
- Policy URLs
- Test purchase CustomerInfo with `pro`
- Ad suppression on Pro

# SnapText marketing website

Static Next.js (App Router) site for launch marketing, pricing reference, guides, and draft policy pages.

**Hosting target (experimental / non-commercial prototype):** Vercel Hobby (Free).
See `../docs/WEBSITE_VERCEL_DEPLOYMENT.md` for Hobby eligibility caveats. Reassess before commercial operation.

## Stack

- Next.js **16.4.6** (Active LTS pin) — see `../docs/NEXTJS_SECURITY_AND_SUPPORT.md`
- React **19.0.0**
- `output: 'export'` → `out/`
- No backend, auth, database, website OCR, or checkout

## Local development

```bash
cd website
npm ci
npm run dev
```

## Production build (static export)

```bash
cd website
npm ci
npm audit
npm run build
```

Output: `website/out/`

## Environment

Copy `.env.example` to `.env.local`:

- `NEXT_PUBLIC_SITE_URL` — `https://snaptext-xi.vercel.app` for production canonicals/sitemap
- `NEXT_PUBLIC_GA_MEASUREMENT_ID` — consent-first GA4 (`G-632YPPEZLC`)
- `NEXT_PUBLIC_SUPPORT_EMAIL` — optional mailto
- `NEXT_PUBLIC_PLAY_STORE_URL` — only when public production install is confirmed
- `NEXT_PUBLIC_CLOSED_TESTING_URL` — real tester opt-in URL only (never the public listing URL)

If `NEXT_PUBLIC_SITE_URL` is empty (and not a Vercel production build), robots disallow indexing and the sitemap stays empty.

## Growth docs

Executable SEO / ASO / community / measurement docs live in `docs/growth/`:

- `GROWTH_STRATEGY.md`
- `KEYWORD_RESEARCH.md`
- `SEO_CONTENT_PLAN.md`
- `30_DAY_CONTENT_CALENDAR.md`
- `REDDIT_COMMUNITY_PLAYBOOK.md`
- `ASO_LISTING_DRAFT.md`
- `ASO_ASSET_BRIEF.md`
- `PLAY_STORE_ACQUISITION_GUIDE.md`
- `SEARCH_CONSOLE_SETUP.md`
- `GA4_GROWTH_REPORTING.md`
- `INTERNATIONAL_SEO_PLAN.md`

## AdMob `app-ads.txt`

- Example only: `public/app-ads.txt.example`
- Production file: generate with `../scripts/generate_app_ads_txt.ps1` after you have a real publisher ID
- Docs: `../docs/ADMOB_APP_ADS_TXT_SETUP.md`

Do not deploy placeholder publisher IDs.

## Deploy

Manual Vercel Hobby import only — see `../docs/WEBSITE_VERCEL_DEPLOYMENT.md`.
Do not deploy automatically from agent tasks. No Netlify configuration in this phase.

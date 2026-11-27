# Vercel Hobby deployment (manual)

**Hosting target for this experimental phase: Vercel Hobby (Free).**
Do **not** configure Netlify for this phase. Do **not** add paid Vercel Pro solely for this prototype. Do **not** deploy from this documentation automatically.

Nothing below creates a Vercel account, connects GitHub, buys a domain, or deploys the site. Those steps are developer-executed.

## 0. Hobby plan eligibility checkpoint (read first)

Official Hobby terms (see [Vercel Terms — Hobby Plan](https://vercel.com/legal/terms) and [Hobby plan docs](https://vercel.com/docs/plans/hobby)):

- Hobby is for **personal or non-commercial** use.
- Vercel may change Hobby features/limits or remove Hobby projects at its discretion.
- This documentation is **not** legal approval from Vercel.

### SnapText-specific guidance

| Stage | Hobby stance |
|-------|----------------|
| Local build / private preview / genuinely non-commercial experimental prototype | Hobby may be appropriate for testing |
| Public site that markets paid Pro subscriptions, live ads revenue, or other commercial operation | **Reassess before treating Hobby as eligible** |

**Pricing / marketing content concern (inspect, do not silently delete):**
The site includes a `/pricing/` page with USD/INR **reference** Pro prices and Google Play purchase messaging. That content is accurate for the Android product but may raise a **Hobby commercial-use concern** once the site is a public commercial offering, subscriptions are charged, or advertising revenue is activated.

Do **not** assume that low traffic, a small project, or “no revenue yet” automatically makes every public deployment non-commercial under Hobby terms.

Before operating SnapText for financial gain, charging users, or activating monetization that makes the project commercial:

1. Re-read current Vercel Hobby terms.
2. Do **not** continue claiming Hobby eligibility by default.
3. Move to an eligible plan/hosting arrangement **before** that commercial stage.
4. Do not add website checkout, Vercel Billing, or paid add-ons on Hobby “to get around” eligibility.

This checkpoint is **never** marked PASS by release preflight merely because the site is static.

## 1. Prerequisites

1. Review and commit the repo locally (developer approval) — see `docs/GITHUB_SETUP.md`.
2. Push to GitHub: `https://github.com/kartik-singhhh03/snaptext.git` (developer-executed; not automated here).
3. Confirm `website/` is **self-contained** (no imports of repo files outside `website/` for the Next build). Current architecture is self-contained → Vercel **Root Directory = `website`** is correct.

## 2. Import into Vercel (Hobby)

1. Sign in at [vercel.com](https://vercel.com/) on a **Hobby** account/team.
2. **Add New… → Project** and import `kartik-singhhh03/snaptext`.
3. Set **Root Directory** to `website` (Edit → select `website`).
4. Confirm **Framework Preset**: Next.js (auto-detected).
5. Confirm **Build Command**: detected `npm run build` / Next.js build (do not invent overrides).
6. Confirm **Install Command**: detected npm install that respects `package-lock.json` (typically `npm install` or `npm ci` as Vercel detects).
7. **Do not** set a custom Output Directory unless Vercel’s Next.js integration fails. With `output: 'export'` in `next.config.ts`, Next produces `out/`; Vercel’s Next.js builder handles this without a decorative `vercel.json`.
8. **Do not** enable Vercel Functions, Blob, databases, forms backends, Analytics, Speed Insights, or other paid/optional products for this phase.

No `vercel.json` is required for the current static export site. Prefer automatic detection.

## 3. Environment variables

Set when values are real (Project → Settings → Environment Variables):

| Name | When |
|------|------|
| `NEXT_PUBLIC_SITE_URL` | `https://your.domain` or the `*.vercel.app` URL you want as canonical **only if** you intend that host to be indexed |
| `NEXT_PUBLIC_SUPPORT_EMAIL` | Optional; only a real mailbox |
| `NEXT_PUBLIC_PLAY_STORE_URL` | Optional until the Play listing is public |

If `NEXT_PUBLIC_SITE_URL` is empty/non-HTTPS:

- Robots disallow indexing
- Sitemap stays empty
- Canonicals are omitted

Do not invent a production domain.

## 4. Free `vercel.app` URL vs custom domain

- After deploy, Vercel provides a `*.vercel.app` project URL over HTTPS.
- Custom domains are optional: add in Project → Domains, then configure DNS at your registrar as Vercel instructs. **Do not buy a domain from this automation.**
- Verify HTTPS (padlock) on the chosen host.

## 5. Post-deploy verification checklist

1. HTTPS loads for the deployment URL.
2. Canonical URLs match `NEXT_PUBLIC_SITE_URL` when set.
3. `/robots.txt` and `/sitemap.xml` behave as expected for the env.
4. Every static route loads (home, features/*, guides/*, how-it-works, pricing, privacy, terms, support).
5. When a real publisher ID is configured: `https://YOUR-DOMAIN/app-ads.txt` returns the Google authorization line (see `docs/ADMOB_APP_ADS_TXT_SETUP.md`).
6. Privacy and Terms still read as **drafts** until legal review + real identity.
7. CTA shows “Coming soon” until a real Play URL is configured.

## 6. Hobby usage limits (where to check)

Official references (verify live docs; numbers can change):

- Plan overview: [Vercel Hobby Plan](https://vercel.com/docs/plans/hobby)
- Limits: [Vercel Limits](https://vercel.com/docs/limits)
- Fair use: [Fair Use Guidelines](https://vercel.com/docs/limits/fair-use-guidelines)

In the dashboard, review **Usage** for the Hobby team/account. Exceeding included Hobby usage typically pauses features until the next usage window — see current Hobby docs. Do not add paid on-demand products for this experimental phase.

## 7. Local verification before any deploy

```bash
cd D:\Projects\snaptext\website
npm ci
npm audit
npm run build
```

Inspect `out/` (static HTML), `out/robots.txt`, `out/sitemap.xml`, and (when generated) `out/app-ads.txt`.

## 8. Explicit non-goals

- No Netlify (`netlify.toml` must not be introduced).
- No automatic deploy from agents.
- No Pro plan configuration in this phase.
- No claim that future monetized SnapText operation remains Hobby-eligible.

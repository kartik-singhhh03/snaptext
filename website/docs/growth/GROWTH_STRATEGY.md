# SnapText Growth Strategy

**Priority:** P0  
**Owner action:** Review weekly; execute only P0/P1 items while closed testing  
**Last updated:** 2026-11-29  
**Release limitation:** Closed testing – Alpha published; public production install not confirmed

## Objective

Attract people who already need document tools, help them with accurate pages and guides, convert interest into waitlist or eligible closed-test installs, then measure which countries, pages and campaigns produce real engagement.

Do not treat page count, impressions or Play listing clicks as revenue.

## Positioning

- Brand: SnapText
- Tagline: Your documents, handled.
- Product: Offline-first Android app with connected PDF, Text and Image workspaces
- Package: `com.snaptext.snaptext`
- Website canonical: `https://snaptext-xi.vercel.app`
- Official listing URL: `https://play.google.com/store/apps/details?id=com.snaptext.snaptext`
- Public listing URL is not a closed-test opt-in URL

Privacy language to reuse:

> Core document processing happens locally on your device. Advertising, purchases and certain technical services may process their own information as described in our Privacy Policy.

## Funnel stages

| Stage | Metric source | Success signal |
| --- | --- | --- |
| Discovery | Search Console / social / Reddit | Useful page visits from problem queries |
| Engagement | GA4 | Guide scroll depth, workspace views |
| Intent | GA4 | Waitlist CTA / Play CTA clicks |
| Signup / opt-in | Tally / Play Console | Waitlist signup or tester join |
| App use | Play Console / app analytics | Active users among testers |
| Revenue | RevenueCat / AdMob | Pro / ad impressions after real use |

Do not invent a user-level join between website visitors and app subscribers.

## Priority roadmap

### P0 — foundations (now)

- Technical SEO: sitemap, robots, canonicals, unique metadata
- Workspace landing pages: `/pdf-tools/`, `/text-tools/`, `/image-tools/`, `/student-tools/`
- High-intent guides with honest limitations
- Release-state CTAs: waitlist unless opt-in or public install is confirmed
- GA4 consent + event preservation
- ASO drafts ready for Play Console when owner updates listing
- Search Console sitemap submission by owner

### P1 — distribution (next 30 days)

- 30-day content calendar execution
- Reddit helpful participation with disclosure
- Short-form video from the strongest guides
- Press/media kit outreach to genuine reviewers
- India-focused English content expansion

### P2 — scale later

- Hindi pages after human review
- Custom store listings after enough traffic data
- Additional EU/SEA locales only with real translation support
- Custom domain + commercial hosting decision

## Audience map

1. Students / university applicants — assignment PDFs, compress, certificates, photos
2. Job applicants — photo/signature size limits, attachment packs
3. Freelancers / professionals — merge, compress, extract, offline privacy
4. Everyday Android users — OCR, resize, convert, protect PDFs

## Channel rules

- Organic-first
- No link farms, fake reviews, purchased Reddit posts, or fabricated testimonials
- Disclose “I built SnapText” when promoting
- Helpful content must remain useful without installing the app
- Never claim the app is publicly downloadable to everyone while only closed testing is live

## Dependencies

- Vercel production env: `NEXT_PUBLIC_SITE_URL`, `NEXT_PUBLIC_GA_MEASUREMENT_ID`
- Owner-confirmed closed-testing opt-in URL if available
- Play Console access for ASO and acquisition reports
- Search Console and Bing Webmaster owner access

## Success metrics (no guarantees)

- Indexed priority URLs in Search Console
- Guide engagement (50%/90% scroll)
- Waitlist signups and outbound Play clicks (intent only)
- Country mix among engaged visitors
- Later: store listing CTR and tester retention

## Commercial hosting note

Vercel Hobby has personal/non-commercial-use restrictions. Before scaling paid or commercial acquisition traffic, the owner should confirm current Vercel terms or move to a commercial-appropriate plan/host. Do not treat custom domain purchase as required for initial SEO.

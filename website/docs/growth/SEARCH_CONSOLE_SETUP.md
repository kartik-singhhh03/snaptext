# Search Console & Indexing Setup

**Priority:** P0 owner action  
**Property:** `https://snaptext-xi.vercel.app/`  
**Sitemap URL:** `https://snaptext-xi.vercel.app/sitemap.xml`  
**Robots URL:** `https://snaptext-xi.vercel.app/robots.txt`  
**Last updated:** 2026-11-29

## What the website implements

- `app/sitemap.ts` — production-only sitemap of real public routes
- `app/robots.ts` — allow crawl on production; disallow when site URL not production
- `lib/seo.ts` — production host helpers and stable static dates
- `lib/sitemapEntries.ts` — single source of truth for indexable sitemap paths
- Unique titles/descriptions and canonicals on public pages
- Stable `lastModified` values (not rebuilt as “now” for every URL)
- Structured data: Organization, WebSite, SoftwareApplication (no fake ratings), Article + BreadcrumbList on guides
- No fabricated `hreflang` locales until real localized pages exist

### Current indexable URL set

Expected production sitemap size: **30 URLs**

- 12 static pages (`/`, pricing, how-it-works, guides index, privacy, terms, support, advertise, four workspace hubs)
- 5 feature pages under `/features/`
- 13 published guides under `/guides/`

Exact sitemap URL: `https://snaptext-xi.vercel.app/sitemap.xml`

## Owner steps — Google Search Console

1. Open the existing verified property for `https://snaptext-xi.vercel.app/`
2. Go to **Indexing → Sitemaps**
3. Enter: `sitemap.xml`
4. Click **Submit**
5. Wait for processing; check discovered pages
6. Use **URL Inspection** on priority URLs:
   - `/`
   - `/pdf-tools/`
   - `/text-tools/`
   - `/image-tools/`
   - `/student-tools/`
   - `/guides/`
   - top guides such as compress PDF and assignment PDF
7. Request indexing sparingly for new priority pages only
8. Do not repeatedly request the same URL

Cursor / this agent did **not** submit the sitemap unless an authorized Google account action was separately verified.

## Owner steps — Bing Webmaster Tools

1. Add/verify `https://snaptext-xi.vercel.app/`
2. Submit the same sitemap URL
3. Confirm crawl stats later
4. Do not claim Bing indexing until the dashboard shows it

## Quality gate checklist

After deploy:

- [ ] `https://snaptext-xi.vercel.app/sitemap.xml` returns 200 and valid XML
- [ ] All sitemap URLs use `https://snaptext-xi.vercel.app`
- [ ] `robots.txt` allows crawling and references the sitemap
- [ ] No important public page accidentally `noindex`
- [ ] Canonicals do not point to preview deployments
- [ ] Priority routes return 200
- [ ] Mobile rendering looks correct
- [ ] Structured data validates in Rich Results Test / schema validator where practical

## Indexing expectations

A working route is not the same as an indexed page. Google may take time. Do not promise indexing timelines.

## Future custom domain migration

If a custom domain is purchased later:

1. Set primary host
2. 301 redirect old Vercel host → new host
3. Update `NEXT_PUBLIC_SITE_URL`
4. Update canonicals/sitemap
5. Add domain property in Search Console
6. Resubmit sitemap
7. Use Change of Address if applicable

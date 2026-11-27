# Website SEO strategy

## Principles

- Helpful, accurate pages about the Android app
- No doorway pages per country
- No fake ratings / review schema
- No hreflang until true localized page sets exist
- No analytics/pixels without explicit approval

## Technical

| Item | Implementation |
|------|----------------|
| Unique titles | Next.js `metadata` per route |
| Meta descriptions | Per page |
| Canonicals | Only when `NEXT_PUBLIC_SITE_URL` is https |
| Sitemap | Generated when production URL set; empty otherwise |
| robots.txt | Disallow all without production URL; allow + sitemap when set |
| SoftwareApplication JSON-LD | Home only, production URL required |
| Images | Unoptimized static export; add real OG image before launch |

## Content clusters

1. Scanner / capture
2. Image-to-text / OCR review
3. Hindi + English
4. PDF export modes
5. Pricing (USD/INR reference only)

## Search Console

After custom domain + SSL:

1. Verify domain or URL-prefix property
2. Submit `https://DOMAIN/sitemap.xml`
3. Inspect key URLs
4. Monitor enhancements carefully — do not fabricate rich results

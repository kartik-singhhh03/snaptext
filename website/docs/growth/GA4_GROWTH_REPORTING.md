# GA4 Growth Reporting

**Priority:** P0  
**Measurement ID:** `G-632YPPEZLC`  
**Env var:** `NEXT_PUBLIC_GA_MEASUREMENT_ID`  
**Last updated:** 2026-11-29

## Implementation status

The website already has consent-first GA4:

- Consent Mode v2 gating
- No analytics before consent
- App Router pageviews
- Typed custom events
- Tally completion handled without collecting email answers as Analytics parameters

Do **not** create a second GA property/tag or hardcode a second measurement ID.

## Owner verification

1. In Vercel → Project → Settings → Environment Variables → Production:
   - `NEXT_PUBLIC_GA_MEASUREMENT_ID=G-632YPPEZLC`
   - `NEXT_PUBLIC_SITE_URL=https://snaptext-xi.vercel.app`
2. Redeploy Production after setting/changing variables
3. Open the live site, accept analytics consent
4. Confirm hits in GA4 **Realtime**
5. Do not claim production Analytics works until Realtime verifies it

## Preserved events

- `waitlist_cta_click`
- `waitlist_form_start`
- `waitlist_signup`
- `play_store_cta_click`
- `pricing_cta_click`
- `advertise_cta_click`
- `contact_click`
- `feature_guide_click`
- `workspace_section_view`

## Added growth events

- `guide_scroll_depth` (50 / 90)
- `workspace_cta_click`
- `feature_page_cta_click`

`play_store_cta_click` is the outbound Play Store click signal. Do not also fire a duplicate `outbound_play_store_click` for the same action.

## Privacy rules

Never send as event parameters:

- Email addresses
- Tally answer text
- Document names
- OCR text
- PDF/image content
- Signature content
- Personal application details

## UTM naming standard

```
utm_source=reddit|youtube|instagram|linkedin|x|newsletter|partner_blog
utm_medium=organic_social|community|email|referral|website
utm_campaign=snake_case_topic
utm_content=optional_variant
```

All lowercase. No PII.

## Recommended GA4 explorations / reports

| Report | Why |
| --- | --- |
| Active users / new users | Top-of-funnel |
| Sessions / engagement time | Content quality |
| Landing page | Which SEO pages work |
| Traffic acquisition | Channel mix |
| Country | International demand |
| Device category | Mobile-first confirmation |
| Events: waitlist_* | Interest conversion |
| Events: play_store_cta_click | Store intent (not installs) |
| Events: guide_scroll_depth | Guide usefulness |
| Events: workspace_section_view / *_cta_click | Feature interest |

## Interpretation rules

- A Play CTA click is **not** an install
- A waitlist signup is **not** revenue
- Country interest on the website may differ from Play tester geography
- Compare content cohorts over weeks, not hours

## Monthly growth template

```text
Month:
Active users:
New users:
Top landing pages:
Top countries:
Waitlist CTA clicks:
Waitlist signups:
Play CTA clicks:
Top guides by scroll 90:
Notes:
Owner actions next month:
```

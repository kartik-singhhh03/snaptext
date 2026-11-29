# International SEO Plan

**Priority:** P0 global English now; localized pages later  
**Last updated:** 2026-11-29  
**Current site language:** `en` (HTML `lang="en"`)  
**Hreflang status:** Not implemented yet — no fake locale URLs

## Phase 1 — Global English (now)

Target:

- United States
- United Kingdom
- Canada
- Australia
- English-speaking international users including India (English)

Actions completed / in progress on the website:

- One strong English information architecture
- Problem-led guides for universal document intents
- Neutral terminology with internationally understandable examples
- Canonical host: `https://snaptext-xi.vercel.app`

Do **not** create dozens of near-identical country pages.

## Phase 2 — India focus (P1)

Develop India-relevant English content first:

- University assignments
- Examination / application form file limits
- Certificate packs
- Photograph and signature requirements
- Hindi/English OCR
- PDF size problems

Then evaluate Hindi (`hi-IN`) pages only with human-reviewed translation.

Suggested future patterns (only if genuinely implemented):

- `/en-in/` for India-English variants if content truly differs
- `/hi-in/` for Hindi

Until then, keep a single English URL and use India examples inside relevant guides.

## Phase 3 — Additional markets (P2)

Evaluate later:

- Germany (`de-de`)
- France (`fr-fr`)
- Spain (`es-es`)
- Philippines (English-first)
- Indonesia (`id-id`)

Prioritize by:

1. GA4/Search Console country demand
2. Play Console country demand
3. Available support/translation quality
4. Ability to maintain updates

## Localization rules (when real locales ship)

- Distinct URL per language version
- Reciprocal `hreflang`
- Correct `lang` attributes
- Self-referencing canonical per locale
- Include only real available languages
- Manual language selector
- Do not force language by IP alone
- No machine-translated thin duplicates
- Human review required

## Regional relevance without fake compliance

### India

- College assignments
- Hindi OCR
- Online application photo/signature sizing

### USA / UK / CA / AU

- Document merging and compression
- Passport-style photo preparation with “check official requirements” wording
- Privacy-conscious on-device processing

### Europe

- Privacy-conscious messaging
- PDF productivity
- Local language only after real translation

Never claim official government approval or universal passport compliance.

## Generative engine considerations

International discoverability in AI answers still depends on:

- Clear brand identity
- Accurate direct answers
- Evidence (screenshots, limitations, dates)
- Crawlable original content

No special ranking file replaces this.

## Deferred work checklist

- [ ] Confirm top countries from GA4 after 30–60 days
- [ ] Decide whether India-English needs separate URLs or in-page examples only
- [ ] Commission Hindi translation for 2–3 highest-intent pages
- [ ] Add hreflang only when those pages exist
- [ ] Revisit DE/FR/ES/ID based on demand

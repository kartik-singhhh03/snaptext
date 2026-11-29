# SEO Content Plan

**Priority:** P0  
**Owner action:** Publish only substantial pages; update reviewed dates when content changes  
**Last updated:** 2026-11-29

## Information architecture

```
Home
├── /pdf-tools/
├── /text-tools/
├── /image-tools/
├── /student-tools/
├── /features/* (capability pages)
├── /guides/ + guide articles
├── /pricing/
├── /how-it-works/
├── /advertise/
├── /support/
├── /privacy/
└── /terms/
```

Internal linking rule: Home → workspace hubs → feature pages → guides → waitlist/Play CTA.

## Published now (substance over volume)

### Workspace hubs

| URL | Intent | Status |
| --- | --- | --- |
| `/pdf-tools/` | PDF tool discovery | Live |
| `/text-tools/` | OCR/text discovery | Live |
| `/image-tools/` | Image tool discovery | Live |
| `/student-tools/` | Student/application workflows | Live |

### Priority guides published

1. Compress PDF under 500 KB
2. Combine photos into A4 assignment PDF
3. Add cover pages and page numbers
4. Prepare photo and signature for online application
5. Resize signature to custom pixels/file size
6. Extract and clean text from scanned PDF
7. Create passport-size photograph
8. Organize certificates into one PDF
9. Existing scanning/OCR/PDF export guides retained

Each guide includes: direct answer, audience, steps, limitations/FAQs where needed, related links, accurate CTA.

## Planned next (do not thin-page)

| Topic | Priority | Effort | Dependency | Success metric |
| --- | --- | --- | --- | --- |
| Compress PDF without losing searchable text | P1 | Medium | Real before/after screenshots | Guide engagement + related PDF clicks |
| Batch resize assignment photos | P1 | Medium | Batch studio screenshots | Student-tools assisted conversions |
| Offline vs online PDF converters comparison (honest) | P1 | Medium | Legal/privacy review | Time on page; no competitor copying |
| Hindi OCR tips for mixed scripts | P1 | Medium | Hindi sample screenshots | India traffic engagement |
| WebP/JPG/PNG conversion checklist | P2 | Low | Format examples | Image-tools assisted clicks |

## Content quality gate

Publish only if all are true:

- [ ] Solves one specific problem
- [ ] Steps tested against current app behavior
- [ ] Limitations stated
- [ ] Real screenshots or explicit “record next” note for owner
- [ ] No public-install claim while closed testing only
- [ ] Unique title/description
- [ ] Links to relevant workspace/feature page
- [ ] Useful without installing SnapText

## Screenshot backlog (owner)

Capture in-app for:

1. Compress PDF settings + size report
2. Images to PDF A4 preview
3. Certificate merge/order screen
4. Signature resize with pixel inputs
5. Passport studio preview
6. PDF to Text / Clean Text sequence
7. Background remover people example (disclose people/selfie model)

Do not publish private documents or notification shade content.

## GEO / answer-engine readiness

For each P0 guide, keep a clear answer block for questions such as:

- Can I compress a PDF on Android without uploading it?
- How do I turn assignment photos into one A4 PDF?
- Can I extract text from a scanned PDF offline?

No `llms.txt` ranking tricks. No fake author credentials. No FAQ schema spam for guaranteed rich results.

## Deferred localization

Do not create `/hi-in/`, `/de-de/`, etc. until translation quality and support are real. See `INTERNATIONAL_SEO_PLAN.md`.

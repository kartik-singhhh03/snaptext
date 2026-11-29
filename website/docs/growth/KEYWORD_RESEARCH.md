# Keyword Research

**Priority:** P0  
**Owner action:** Validate clusters in Search Console and Play Console after traffic starts  
**Last updated:** 2026-11-29  
**Research confidence legend:** High = observed public SERP/app patterns + product fit; Medium = strong intent hypothesis; Low = exploratory

## Methodology

Sources used for this pass:

- Public Google autocomplete / SERP observation for document-tool queries (2026-11-29)
- Public Google Play search suggestion patterns for PDF/OCR/passport apps
- Competitor listing language on Play and major PDF tool sites
- Reddit/community pain points around assignment uploads, form photo/signature limits, offline converters
- SnapText actual product capabilities from the Android project and website release state

Not used (no access / not invented):

- Exact Keyword Planner volumes
- Exact keyword difficulty scores
- Proprietary Search Console click data for new pages (not yet available for these URLs)
- Fabricated competition labels such as “low competition”

Separate **Measured / Observed** from **Hypothesis**.

## Cluster summary

| Cluster | Primary intent | Priority | Target pages |
| --- | --- | --- | --- |
| PDF compression & merge | Transactional / how-to | P0 | `/pdf-tools/`, compress & merge guides |
| Assignment / certificate packs | How-to / student | P0 | `/student-tools/`, assignment guides |
| OCR / PDF to text | How-to / informational | P0 | `/text-tools/`, OCR guides |
| Photo & signature prep | Transactional / how-to | P0 | `/image-tools/`, application guides |
| Passport / ID photo | Transactional | P1 | passport guide + image tools |
| Offline / privacy document tools | Commercial investigation | P1 | homepage, privacy, growth messaging |
| Hindi OCR | Local informational | P1 | Hindi OCR feature + scan guide |

## Keyword groups

### PDF

| Phrase | Intent | Audience | Country/lang | Relevant page | User problem | Feature | CTA | Evidence / source | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| compress PDF Android | Transactional | Students, applicants | EN global | `/pdf-tools/`, compress guide | Upload size limits | Compress PDF | Waitlist / Play when eligible | Observed SERP + Play apps for PDF compress | High |
| compress PDF to 500 KB | How-to | Students | IN, EN global | compress guide | Portal max size | Compress + size report | Guide CTA | Common portal requirement language; community complaints | High |
| compress PDF to 200 KB | How-to | Applicants | IN, PH | compress guide | Stricter portals | Compress best-effort | Guide CTA | Observed form requirements in application discussions | Medium |
| merge PDF files Android | Transactional | Students, freelancers | EN global | `/pdf-tools/` | Multiple files → one | Merge PDFs | Workspace CTA | Play autocomplete / competitor listings | High |
| split PDF pages Android | Transactional | Professionals | EN global | `/pdf-tools/` | Extract ranges | Split & Extract | Workspace CTA | Competitor feature language | Medium |
| organize PDF pages | How-to | Students | EN global | organize certificates guide | Wrong page order | Organize Pages | Guide CTA | Assignment/certificate workflows | Medium |
| images to PDF Android | Transactional | Students | EN global | images-to-PDF guide | Photo stack → PDF | Images to PDF | Guide CTA | Student community pain | High |
| JPG to PDF / PDF to JPG | Transactional | Everyday users | EN global | `/pdf-tools/` | Format conversion | PDF↔Images | Workspace CTA | Broad converter demand | High |
| password protect PDF Android | Transactional | Professionals | EN global | `/pdf-tools/` | Sensitive docs | AES-256 protect | Workspace CTA | Competitor listings | Medium |
| combine certificates into one PDF | How-to | Students, job seekers | IN, EN | certificates guide | Application packs | Merge + Organize | Guide CTA | India application workflows | High |
| compress PDF for online form | How-to | Applicants | IN, US, UK | compress guide | Form rejection | Compress | Guide CTA | Form-upload failure discussions | High |

### Text / OCR

| Phrase | Intent | Audience | Country/lang | Relevant page | Problem | Feature | CTA | Evidence | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| offline OCR Android | Commercial | Privacy-conscious | EN global | `/text-tools/` | Avoid upload converters | On-device OCR | Waitlist | Privacy discussions + product fit | High |
| image to text Android | Transactional | Everyday | EN global | `/features/image-to-text/` | Photo → editable text | OCR | Feature CTA | Broad OCR category | High |
| extract text from scanned PDF | How-to | Students, pros | EN global | extract/clean guide | Scanned PDF not selectable | PDF to Text + OCR fallback | Guide CTA | Common OCR need | High |
| Hindi OCR Android | Transactional | India users | IN / hi-en | Hindi OCR feature | Devanagari docs | Hindi OCR | Feature CTA | India language demand + product support | High |
| clean OCR text | How-to | Students | EN global | extract/clean guide | Broken line breaks | Clean Text | Guide CTA | OCR cleanup product fit | Medium |
| text to PDF Android | Transactional | Students | EN global | `/text-tools/` | Rebuild clean PDF | Text to PDF | Workspace CTA | Workspace capability | Medium |
| table to CSV | Transactional | Pros / students | EN global | `/text-tools/` | Structured export | Table to CSV | Workspace CTA | Product feature; niche demand | Medium |
| find and replace text Android | Transactional | Pros | EN global | `/text-tools/` | Bulk corrections | Find & Replace | Workspace CTA | Product feature | Medium |

### Image

| Phrase | Intent | Audience | Country/lang | Relevant page | Problem | Feature | CTA | Evidence | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| image compressor Android | Transactional | Everyday | EN global | `/image-tools/` | KB limits | Image Compressor | Workspace CTA | Broad Play category | High |
| resize photo to custom pixels | How-to | Applicants | IN, EN | photo/signature guide | Form pixel rules | Resizer | Guide CTA | Online form requirements | High |
| passport photo maker Android | Transactional | Applicants | IN, US, UK | passport guide | ID photo prep | Passport & ID Studio | Guide CTA | Strong Play category | High |
| signature resize for online application | How-to | Applicants | IN | signature guide | Signature KB/px limits | Photo & Signature Maker | Guide CTA | India form workflows | High |
| remove image background offline | Transactional | Everyday | EN global | `/image-tools/` | Privacy / no upload | BG remover (people) | Workspace CTA | Offline interest; product limit: people/selfies | Medium |
| JPG to PNG / WebP convert | Transactional | Everyday | EN global | `/image-tools/` | Format rules | Converter | Workspace CTA | Format conversion demand | Medium |
| batch image resizer | Transactional | Students | EN global | `/image-tools/` | Many pages | Batch Image Studio | Workspace CTA | Assignment photo packs | Medium |

### Student / application workflows

| Phrase | Intent | Audience | Country/lang | Page | Problem | Feature | CTA | Evidence | Confidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| create assignment PDF from photos | How-to | Students | IN, EN | assignment guide | Photo stack submission | Images to PDF + A4 | Guide CTA | Student communities | High |
| add cover page / page numbers to PDF | How-to | Students | EN global | cover/page-number guide | Formal submission | Assignment packaging | Guide CTA | Course requirements | Medium |
| merge marksheets and certificates | How-to | Students / jobs | IN | certificates guide | Multi-doc packs | Merge + Organize | Guide CTA | Application packs | High |
| resize signature for form upload | How-to | Applicants | IN | signature guide | Rejected uploads | Signature resize | Guide CTA | Form rejection stories | High |
| check PDF before online upload | How-to | Applicants | EN global | `/student-tools/` | Last-mile failures | Preview + compress | Workspace CTA | Portal rejection pain | Medium |

## Competitor notes (observed, not exhaustive)

| Competitor | Platform | Observed strengths | Observed caveats | Source pattern | Last verified |
| --- | --- | --- | --- | --- | --- |
| Adobe Scan | Android/iOS | Strong brand, scan quality | Cloud ecosystem; not SnapText’s offline framing | Play listing / site | 2026-11-29 |
| CamScanner | Android/iOS | Broad scan + tools | Cloud features, ads/paywalls vary | Play listing | 2026-11-29 |
| Genius Scan | Android/iOS | Clean scanning UX | Narrower all-in-one PDF/text/image pack | Play / site | 2026-11-29 |
| iLovePDF / Smallpdf / PDF24 | Web + apps | Strong PDF SEO | Often web-upload oriented | Public sites | 2026-11-29 |
| Generic OCR / passport apps | Android | Single-purpose ASO focus | Fragmented workflows | Play search | 2026-11-29 |

Positioning comparison (hypothesis, not superiority claim):

- SnapText competes on **connected PDF + Text + Image workspaces** and **on-device core processing**
- Do not claim “first”, “only”, or “best” without current rigorous proof
- Name collisions exist for “SnapText” on Play; differentiate with descriptive subtitle and screenshots

## Hypotheses vs facts

**Facts**

- Users search for compress/merge/OCR/passport/signature workflows
- SnapText has product features that map to those problems
- Public package listing may not be broadly installable until production release

**Hypotheses**

- India English student queries will be an early organic opportunity
- Offline/privacy framing will resonate vs web converters
- Long-tail how-to guides will convert better than generic feature pages

## Next research actions (owner)

1. After sitemap indexing, export Search Console queries monthly
2. Review Play Console store listing search terms when available
3. Note which guide titles earn impressions first
4. Update this file with measured clicks — never invent volumes

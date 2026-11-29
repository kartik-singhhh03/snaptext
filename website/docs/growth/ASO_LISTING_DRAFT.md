# Google Play ASO Listing Draft

**Priority:** P0 for drafts / P1 for Play Console application  
**Owner action:** Paste into Play Console only after review; do not auto-publish from this file  
**Package:** `com.snaptext.snaptext`  
**Listing:** https://play.google.com/store/apps/details?id=com.snaptext.snaptext  
**Release state:** Closed testing – Alpha published (not confirmed public production)  
**Last updated:** 2026-11-29

## Character limits (current Google Play defaults)

- Title: 30 characters
- Short description: 80 characters
- Full description: 4000 characters

Validate counts in Play Console before saving.

## Title options

| Option | Text | Chars | Trade-off |
| --- | --- | --- | --- |
| A (recommended draft) | `SnapText: PDF, OCR & Image` | 26 | Keeps brand + three workspace keywords |
| B | `SnapText PDF OCR Scanner` | 24 | Stronger scanner cue; weaker “image” |
| C | `SnapText Document Tools` | 24 | Broader brand; weaker tool keywords |
| D | `SnapText: Offline PDF Tools` | 28 | Offline angle; drops OCR/image |

Do not change package ID. Do not auto-apply a title without owner approval.

Name collisions exist for “SnapText”. Differentiation depends on subtitle, screenshots, and description quality.

## Short description options (≤80)

1. `Offline PDF, OCR & image tools for Android. Your documents, handled.` (69)
2. `Merge, compress, OCR and prepare photos — on-device Android tools.` (66)
3. `PDF, text and image workspaces for assignments and applications.` (64)
4. `Offline scanner, OCR, PDF tools and image editor.` (49)

Recommended starting point: option 1.

## Full description draft

```text
SnapText — your documents, handled.

SnapText is an Android app with connected PDF, Text and Image workspaces. Prepare assignments, application packs, scans and everyday files with practical on-device controls.

PDF WORKSPACE
• Merge PDFs
• Split and extract pages
• Organize, rotate, duplicate and remove pages
• Compress PDFs with DPI and image-quality controls
• Convert PDF pages to images
• Convert images to multi-page PDFs (A4 / Letter options)
• Password-protect PDFs with AES-256 encryption
• Preview before export or ZIP share

TEXT WORKSPACE
• Clean OCR text
• Find and replace (including regex options)
• Text formatter and Unicode-aware statistics
• PDF to text, with OCR fallback for scanned pages where supported
• Text to PDF
• Table to CSV
• English and Hindi/Devanagari printed-text pathways on supported devices

IMAGE WORKSPACE
• Compress, resize and convert images
• Crop, rotate and adjustments
• Passport & ID Photo Studio with custom sizes
• Photo and signature preparation for online forms
• Batch image workflows
• Background remover with manual erase/restore for people/selfie-style subjects
• Transparent PNG and custom background exports

STUDENT AND APPLICATION WORKFLOWS
• Turn photographed pages into assignment PDFs
• Combine certificates and marksheets
• Prepare photos and signatures for upload limits
• Review file size and page order before submission

OFFLINE-FIRST CORE PROCESSING
Core document, PDF, image, OCR and text processing is designed to happen on your device. There is no mandatory account for core workflows and no requirement to upload your documents to a SnapText cloud processing API.

Advertising, purchases and certain technical services (such as ads, consent, billing, diagnostics or ML Kit-related services) may process their own information as described in the Privacy Policy.

IMPORTANT LIMITATIONS
• Compression and exact KB targets are best-effort
• Rasterization can remove searchable text
• Some annotations/bookmarks may not transfer through page operations
• Very large files can be memory-sensitive
• OCR quality varies; handwriting is not guaranteed
• Complex tables/columns may not reconstruct perfectly
• Devanagari Text PDF shaping has limitations
• Background removal is designed for people/selfies — not reliable universal object or pet removal
• Passport/ID sizing helpers do not certify government compliance

CURRENT AVAILABILITY
Release availability depends on Google Play testing and production status. If you are joining closed testing, use the official tester invitation flow provided by the developer. The public store listing page is not automatically a closed-test opt-in link.

FEEDBACK
Questions or issues: contactsweatandcode@gmail.com
Website: https://snaptext-xi.vercel.app/
Privacy Policy and Terms are available on the website.
```

Character count target: keep well under 4000. Re-count in an editor before paste.

## Localization drafts (prepare, do not auto-push)

### Global English

Use the drafts above.

### India English emphasis

Short description option:

`Offline PDF, Hindi OCR, photo & signature tools for forms and assignments.`

Full description: keep structure; emphasize college assignments, certificate packs, Hindi/English OCR, form photo/signature prep. Do not invent India-only features.

### Hindi (hi-IN) — draft direction only

Requires human translation review before Play Console upload. Do not machine-publish unreviewed Hindi copy.

Focus terms to translate carefully: PDF compress, merge, OCR, assignment, signature, passport photo, offline.

### USA / UK / Canada / Australia English

Same global English base; examples can mention application portals, passport-style photos, and privacy-conscious offline processing without claiming official authority approval.

### Germany / France (later)

P2 after demand and translation quality are real.

## Custom store listings (future plan)

Start only when Play Console data justifies them:

1. Students / assignments
2. PDF tools
3. Image / photo tools
4. Offline-first / privacy-conscious processing
5. India student workflows

Do not create dozens of thin variants.

## Listing experiments

Test one element at a time:

1. App icon
2. First screenshot
3. Screenshot heading
4. Feature graphic
5. Short description

Document winner only after enough impressions/clicks in Play Console. See `PLAY_STORE_ACQUISITION_GUIDE.md`.

## Owner Play Console checklist

1. Confirm closed testing vs production messaging
2. Paste reviewed title/short/full description
3. Upload screenshot set from `ASO_ASSET_BRIEF.md`
4. Add feature graphic
5. Optionally add promo video from real recordings
6. Save draft → review → publish to the correct track
7. Never use public listing URL as closed-test opt-in

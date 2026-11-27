# Next.js security and support (Phase 7A.1)

Audited: project `website/` under `D:\Projects\snaptext`.

## Version change

| | Version |
|--|---------|
| Before | `15.1.11` |
| After | **`16.4.6`** (Active LTS line at audit time) |
| React / React DOM | `19.0.0` (compatible peer range for Next 16.4.x) |

Pinned exactly in `website/package.json` (no `^` on `next`) to avoid accidental insecure minors.

## Why not stay on 15.1.x

- **CVE-2026-23864** (RSC DoS): Next.js **15.1.x** requires at least **15.1.12**. Installed `15.1.11` was below that floor.
- Later advisories (including **CVE-2026-96889** image-optimization RCE class issues and related Server Action DoS / cache-component issues) were addressed on the **15.5.x Maintenance LTS** and **16.x Active LTS** lines (e.g. security posts recommending `15.5.28` / `16.4.1` as patch floors; later patch releases continued on those lines).
- Static export and `images.unoptimized: true` reduce exposure to the Image Optimization API path, but **do not** make dependency CVEs irrelevant for local `next dev`, misconfigured hosting, or future config changes.

## Upgrade choice

Prefer **Active LTS** when the static marketing site migrates cleanly.

- Migrated successfully to **`next@16.4.6`** with unchanged `output: 'export'`, App Router pages, and no server actions / API routes / middleware.
- No canary releases used.

## Support policy (official)

Per [Next.js Support Policy](https://nextjs.org/support-policy) at audit time:

| Major | Status |
|-------|--------|
| **16.x** | Active LTS |
| **15.x** | Maintenance LTS — security updates for Next.js 15 extended through **31 January 2027** |

If this project ever pin-rolls back to Next 15 Maintenance LTS, migrate to Active LTS **before** that Maintenance end date.

## Architecture retained

- `output: 'export'`
- `images.unoptimized: true` (no Next image optimizer runtime required)
- No `middleware.ts`
- No Route Handlers beyond `robots.ts` / `sitemap.ts` metadata routes
- No Server Actions
- No API routes
- Website is self-contained under `website/` (Vercel Root Directory = `website`)

## Audit caveat

`npm audit` reporting **0 vulnerabilities** is necessary but **not sufficient** proof that a deployed site is “secure.” Re-check advisories before monetized launch; keep dependencies patched; do not enable server features casually.

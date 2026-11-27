# Phase 5C — Quiet Paper Studio Design System

## Design philosophy

SnapText is a document utility, not an AI dashboard.

**Quiet Paper Studio** prioritizes:
1. Clarity
2. Readability
3. Efficiency
4. Consistency
5. Distinctiveness
6. Accessibility
7. Performance

Avoided aesthetics: navy glow dashboards, purple gradients, glassmorphism,
oversized rounded cards, fake metrics, decorative blobs, marketplace templates.

## Color tokens

### Light
| Token | Hex |
|-------|-----|
| Background | `#F5F3ED` |
| Surface | `#FFFFFF` |
| Surface alt | `#EFEBE3` |
| Text primary | `#202832` |
| Text secondary | `#737C86` |
| Accent | `#315FA8` |
| Accent surface | `#EAF0F8` |
| Border | `#E5E1D8` |
| Success | `#3D7A5C` |
| Warning | `#B8852F` |
| Error | `#B54A4A` |

### Dark
| Token | Hex |
|-------|-----|
| Background | `#111922` |
| Surface | `#1B2734` |
| Surface alt | `#243343` |
| Text primary | `#F3F1EA` |
| Text secondary | `#A6B1BF` |
| Accent | `#91B8EB` |
| Border | `#354253` |

Accent is reserved for primary actions, selection, and active navigation.

## Typography

- Family: Roboto (Material / platform; no new font package).
- Hindi/Devanagari OCR text relies on system / editor rendering; PDF export
  continues to use bundled Noto fonts (Phase 5B).
- Headings use semibold, not heavy black weights.
- Body ~14–16pt with ~1.5–1.55 line height.

## Spacing and radii

- Spacing scale: 4 / 8 / 16 / 24 / 32 / 48
- Radii: 6 / 8 / 10 / 14 / 16 (avoid 24–32 marketplace rounding)
- Elevation: prefer 1px borders; near-zero shadow

## Components

- **AppButton** — primary solid accent, outline secondary, text tertiary
- **AppCard** — flat bordered surface
- **EmptyState** — compact icon + copy + optional CTA
- **SnapTextLogo** — scan-frame mark, no gradient/glow
- **ActionTile** — primary Scan (solid), Import (bordered)

## Themes

- Light and dark are equally intentional.
- Fresh installs default to **light**.
- Existing stored `theme_mode` preferences are preserved.

## Accessibility

- Min tap target 48px
- Accent/text contrast reviewed for primary actions
- Semantic labels on logo, nav, primary actions
- Respect system text scaling via Material text theme
- Motion ~150–200ms; no bounce loops

## Brand mark (Phase 5D)

Official mark: scan-frame corners + text lines.
See `docs/PHASE5D_BRAND_IDENTITY.md` for concepts, adaptive icons, and splash.

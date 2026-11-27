# Phase 5E — Editorial Design System

SnapText’s Quiet Paper Studio base, refined with Photsy-inspired editorial confidence. This is an original SnapText identity — not a Photsy copy.

## Typography

| Role | Family | Use |
|------|--------|-----|
| Primary UI | **Manrope** (400/500/600/700) | Headings, buttons, nav, settings, metadata, English body |
| Editorial accent | **Instrument Serif Italic** | Short brand phrases only (e.g. home “ready to edit.”, wordmark “Text”) |
| Latin fallback / PDF | **Noto Sans** | Existing PDF Latin embedding |
| Hindi | **Noto Sans Devanagari** | Editor, OCR display, export paths that embed Devanagari |

Rules:
- Never force Instrument Serif onto Devanagari or dense settings.
- Never use serif for navigation, buttons, or small metadata.
- Fonts are bundled under `assets/fonts/` — no runtime download.

### Licences (SIL OFL)

- `assets/licenses/OFL-Manrope.txt`
- `assets/licenses/OFL-InstrumentSerif.txt`
- `assets/licenses/OFL-NotoSans.txt`
- `assets/licenses/OFL-NotoSansDevanagari.txt`

## Color

### Light

| Token | Hex | Role |
|-------|-----|------|
| Paper | `#F7F6F2` | Scaffold |
| Surface | `#FFFFFF` | Cards / sheets |
| Ink | `#17171B` | Primary text |
| Secondary | `#74727A` | Supporting text |
| Border | `#E7E4DE` | Hairlines |
| Cobalt | `#315FA8` | Primary actions |
| Coral | `#E98273` | Small brand accents (logo fold tip) |
| Lavender | `#B7A8D9` | Reserved sparse accent |

### Dark

| Token | Hex |
|-------|-----|
| Background | `#111922` |
| Surface | `#1B2734` |
| Primary text | `#F3F1EA` |
| Secondary text | `#A6B1BF` |
| Cobalt accent | `#91B8EB` |
| Border | `#354253` |

Interface stays predominantly warm neutral with restrained cobalt actions. Coral/lavender are rare accents, not full-screen themes. No large decorative gradients.

## Spacing

4 / 8 / 12 / 16 / 24 / 32 / 48 logical pixels (`AppSpacing` + `md12`).

Screen margins default to 24 (`lg`). Prefer typography and whitespace over nested cards.

## Motion

| Token | Duration |
|-------|----------|
| Fast | 150ms |
| Standard | 180ms |
| Sheet | 220ms |

Use short fades, `AnimatedSwitcher`, pressed states, and gentle bottom-sheet entrances. Respect reduced-motion. No particle / parallax / heavy blur packages.

## Components

- `SnapTextLogo` / `SnapTextMarkPainter` — folded page + negative-space text bars + coral tip
- `SnapTextWordmark` — Manrope “Snap” + Instrument Serif “Text”
- `ActionTile` — primary cobalt / secondary bordered
- `EmptyState` — compact; Home empty state has **no** duplicate Scan CTA
- Theme buttons use pill radii; inputs/dialogs stay moderate radii

## Brand assets

| Path | Notes |
|------|-------|
| `brand/final/snaptext_mark.svg` | Editable colour mark |
| `brand/final/snaptext_mark_mono.svg` | Monochrome |
| `brand/final/snaptext_mark_dark.svg` | Dark-surface variant |
| `brand/final/snaptext_wordmark.svg` | Horizontal wordmark (spells SnapText) |
| `assets/brand/snaptext_mark*.png` | In-app raster |
| `android/.../mipmap-*/ic_launcher*` | Adaptive launcher (background `#F7F6F2`) |
| `tool/generate_brand_icons.dart` | Regenerates PNGs from geometry |

Application ID unchanged.

## Accessibility

- Maintain contrast for ink-on-paper and light-on-dark surfaces
- Helper copy wraps (`helperMaxLines` / external body text) — no clipped ellipses on Settings OCR/language helpers
- Bottom nav clearance via extra list padding
- TalkBack labels retained on logo, actions, and nav
- Touch targets ≥ 48 logical pixels where theme applies

## Light / dark behaviour

Same structure in both modes. Cobalt shifts to `#91B8EB` in dark. Brand coral tip remains for recognition. Splash / window backgrounds aligned to `#F7F6F2` / `#111922`.

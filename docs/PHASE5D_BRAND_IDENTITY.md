# Phase 5D — SnapText Brand Identity

## Brand concept

**Quiet Paper Studio identity for an offline document scanner.**

The SnapText mark expresses:
1. A scan frame (corner brackets)
2. Extracted text lines (three descending bars)

It is original artwork created for SnapText. It avoids AI/brain/robot motifs,
gradients, and glow effects.

## Logo concepts explored

| ID | Concept | Small-size notes | Selected |
|----|---------|------------------|----------|
| A | Corner brackets only | Very simple; weak product meaning | No |
| B | Margin rule + text lines | Readable typographically; less “scan” | No |
| C | Frame + text lines | Strong silhouette, clear dual meaning | **Yes** |

**Rationale for C:** At 48px the corners remain readable as a frame and the
three bars read as text. Works as a single-color mark on paper or cobalt
plates, and as a monochrome adaptive layer.

## Wordmark

Exact spelling: **SnapText**

Typography: Roboto / system sans, semibold, slight negative tracking.
Implemented in Flutter as `SnapTextWordmark`.

## Color usage

| Role | Light | Dark / mono |
|------|-------|-------------|
| Mark ink | `#315FA8` | `#91B8EB` (in-app) / white (mono) |
| Launcher background | `#F5F3ED` | — |
| Splash background | `#F5F3ED` / `#111922` | |
| Splash icon plate | `#EAF0F8` / `#1B2734` | |

## Asset inventory

### Source (editable)

| File | Format | Purpose | License |
|------|--------|---------|---------|
| `brand/concepts/01_corner_brackets.svg` | SVG | Concept A | Original SnapText |
| `brand/concepts/02_text_margin.svg` | SVG | Concept B | Original SnapText |
| `brand/concepts/03_frame_text.svg` | SVG | Concept C | Original SnapText |
| `brand/final/snaptext_mark.svg` | SVG | Final mark source | Original SnapText |
| `brand/final/snaptext_wordmark.svg` | SVG | Wordmark reference | Original SnapText |
| `tool/generate_brand_icons.dart` | Dart | Raster pipeline | Original SnapText |
| `brand/LICENSE.txt` | Text | Artwork license notice | — |

### Generated / packaged

| File | Purpose |
|------|---------|
| `assets/brand/snaptext_mark.png` | In-app opaque plate mark |
| `assets/brand/snaptext_mark_transparent.png` | Transparent mark |
| `android/.../mipmap-*/ic_launcher.png` | Legacy launcher |
| `android/.../mipmap-*/ic_launcher_foreground.png` | Adaptive foreground |
| `android/.../mipmap-*/ic_launcher_monochrome.png` | Themed/monochrome |
| `android/.../mipmap-anydpi-v26/ic_launcher.xml` | Adaptive icon |
| `android/.../drawable/splash_logo.png` | Splash centered mark |

### Fonts (unchanged)

Noto Sans / Noto Sans Devanagari — SIL OFL (existing license files under
`assets/licenses/`).

## Adaptive icon configuration

- Application ID (unchanged): `com.snaptext.snaptext`
- Label: `SnapText`
- `android:icon` / `android:roundIcon` → `@mipmap/ic_launcher` /
  `@mipmap/ic_launcher_round`
- Background color: `@color/ic_launcher_background` (`#F5F3ED`)
- Foreground: cobalt mark on transparent canvas (safe zone respected)
- Monochrome: white mark for Android 13+ themed icons

## Splash configuration

- Pre-Android 12: `LaunchTheme` → `@drawable/launch_background`
  (paper/dark paper + centered mark)
- Android 12+: `values-v31` / `values-night-v31` set
  `windowSplashScreenBackground`, `windowSplashScreenAnimatedIcon`,
  `windowSplashScreenIconBackgroundColor`
- `NormalTheme` window background matches Flutter scaffold paper/dark to
  reduce flash
- No artificial delay, no remote assets, no percentage loader

## In-app integration

- Home: `SnapTextLogo` + `SnapTextWordmark`
- Settings About: `SnapTextLogo`
- Painter: `SnapTextMarkPainter` matches SVG geometry

## Device verification (Samsung M53)

- Device: SM-M536B (`RFCT425R6FZ`), Android 16 / API 36
- Debug APK installed successfully (`app-debug.apk`)
- `aapt` label: `SnapText`; adaptive icon: `mipmap-anydpi-v26/ic_launcher.xml`
- Cold start (`am start -W`): ~3.0s TotalTime on debug build
- Home screenshot captured: wordmark + mark visible (dark theme)
- Screenshots: `brand/qa/`

## Known limitations

- Full launcher-grid wallpaper matrix, monochrome themed-icon visual check,
  and complete OCR/export regression on-device were not exhaustively walked
  in this session (Home/cold-start/install/label/icon packaging verified).
- iOS AppIcon / LaunchScreen assets were not regenerated (Android-first).
  Source SVGs can be reused later.
- Regenerating PNGs: `dart run tool/generate_brand_icons.dart` from project root.
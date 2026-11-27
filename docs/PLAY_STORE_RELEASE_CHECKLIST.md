# Play Store Release Checklist — SnapText

## A. Technical readiness

| Item | Status / value | Notes |
|------|----------------|-------|
| Package ID | `com.snaptext.snaptext` | Do not change |
| Display name | SnapText | |
| versionName / versionCode | `1.0.0` / `1` (`1.0.0+1`) | Increment both for updates |
| Target / compile SDK | Flutter defaults (expect API 36 for new apps) | Verify merged release |
| minSdk | Flutter / plugin minimum | Document Scanner / ML Kit compatible |
| AAB | Requires upload keystore | See RELEASE_SIGNING_GUIDE |
| Upload signing | `key.properties` (local) | Not committed |
| Play App Signing | `[CONFIRM]` enable in Console | |
| Obfuscation | `--obfuscate --split-debug-info=…` | Keep symbols private |
| R8 | Default Flutter/AGP; no custom ProGuard rules added | |
| Launcher / splash | Adaptive icons + splash assets | Phase 5D/5E |
| Font licences | Noto / Manrope / Instrument Serif OFL | Bundled |
| Third-party notices | `docs/THIRD_PARTY_NOTICES.md` | |

## B. Store metadata `[CONFIRM]`

- [ ] App name (≤30 chars as required)
- [ ] Short description
- [ ] Full description
- [ ] Feature graphic 1024×500
- [ ] Phone screenshots (light/dark, key flows)
- [ ] Support email / website
- [ ] Privacy policy HTTPS URL

## C. Play Console `[CONFIRM]`

- [ ] Developer account verified
- [ ] App category (e.g. Productivity / Tools)
- [ ] Content rating questionnaire
- [ ] Target audience / children
- [ ] Data Safety form (match worksheet)
- [ ] Ads declaration: **No** (until Phase 6B)
- [ ] App access (no login → declare accordingly)
- [ ] Testing track (internal → closed → production)

## D. Final device testing (Samsung M53)

- [ ] Fresh install from release AAB/APK
- [ ] Cold start / splash / launcher icon
- [ ] Camera / Document Scanner / gallery
- [ ] OCR English / Hindi / Auto
- [ ] SnapText Verify
- [ ] Save / History reopen
- [ ] TXT / Text PDF / Scanned PDF / Share
- [ ] Delete local data
- [ ] Airplane mode / offline OCR after models present
- [ ] Light + dark theme
- [ ] App restart retains expected local data

## E. External blockers

1. Create upload keystore + `key.properties`
2. Host privacy policy URL
3. Complete Play Console forms
4. Upload AAB to a testing track
5. Do **not** claim store publishing until Console accepts the release

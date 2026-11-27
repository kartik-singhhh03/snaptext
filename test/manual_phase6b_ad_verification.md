# Manual Phase 6B Ad Verification

Device target: **Samsung Galaxy M53** (or equivalent). Use **debug** builds and
Google **test** ads only until production IDs are configured.

## Preconditions

- Debug APK or `flutter run --debug`
- Network available for ad/consent tests
- Airplane-mode pass for offline checks
- Do **not** click production ads during development

## Checklist

### Test ad rendering

- [ ] Home shows a Google **test** native ad after consent allows requests
- [ ] Visible **Sponsored** label above the ad
- [ ] Ad assets/CTA use official template click targets (not the whole card)

### Home placement

- [ ] Ad appears after Recent documents / empty state
- [ ] Ad is not adjacent to Scan or Import
- [ ] Ad is not fixed over bottom navigation
- [ ] Empty-document state still keeps Scan/Import clearly separated from the ad

### No-ad screens

- [ ] Scanner — no ad
- [ ] Preview — no ad
- [ ] OCR / Verify — no ad
- [ ] Editor — no ad
- [ ] Export / PDF — no ad
- [ ] History — no ad
- [ ] Settings content — no ad (privacy options tile only when required)

### Offline behavior

- [ ] Airplane mode: app launches
- [ ] Scan / import / OCR / open document / edit / TXT / PDF still work per existing model rules
- [ ] No endless ad spinner; placement hidden if load fails

### Consent

- [ ] Consent form appears when UMP requires it (debug geography tools only if intentionally testing)
- [ ] Declining consent does not break core app; ads stay off
- [ ] Form is not re-shown on every screen navigation

### Privacy options

- [ ] **Advertising privacy options** appears in Settings only when UMP status is required
- [ ] Opening it does not wipe local documents

### Themes

- [ ] Light: Sponsored label + bordered ad readable
- [ ] Dark: ad not visually confused with a recent-document row

### Errors / disposal

- [ ] Forced offline after launch: failed load hides placement, no crash
- [ ] Leaving Home and returning does not spam tight ad request loops
- [ ] No fake / placeholder “ads”

### Samsung M53 notes

- [ ] Visual result: _______________________________
- [ ] Consent behavior: ____________________________
- [ ] Issues: ______________________________________

## Sign-off

Tester: ____________  Date: ____________
Build: debug / (note commit SHA) ____________
Production IDs configured? No / Yes (if Yes, attach AdMob app + unit IDs used)

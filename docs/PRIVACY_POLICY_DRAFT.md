# Privacy Policy Draft — SnapText

**Status:** Draft for developer review. Not published. Requires a public HTTPS
URL before Play Store listing. Replace all `[PLACEHOLDER]` values.

**Last reviewed against codebase:** Phase 7A (offline OCR + AdMob + SnapText Pro; USD/INR pricing policy; marketing site).

---

## 1. Who we are

**App name:** SnapText
**Package ID:** `com.snaptext.snaptext`
**Developer / publisher:** [PLACEHOLDER — legal name]
**Contact email:** [PLACEHOLDER — support@…]
**Postal address (if required):** [PLACEHOLDER]

## 2. Summary

SnapText is designed as an **offline-first** document scanner and text extractor.
Images you capture or import and text extracted by OCR are processed and stored
**on your device** by the SnapText app for the features you use (scan, edit,
history, export, share).

SnapText does **not** operate a SnapText cloud account, SnapText login, or
SnapText remote document server in the current release.

Optional advertising on the Home screen uses **Google AdMob**. Advertising is
separate from document processing. **Document images and OCR text are never
sent to AdMob by SnapText.**

## 3. Data the app accesses or creates

| Category | Examples | Purpose |
|----------|----------|---------|
| Photos / images | Camera captures, gallery imports, Document Scanner JPEGs | OCR and document pages |
| User-generated content | Extracted / edited text, document titles, Verify corrections | Editing, history, export |
| App settings | Theme, OCR script preference, language preference | App behavior |
| Device / app files | SQLite database, private image files, temporary export files | Persistence and sharing |

Sensitive fields that may appear *inside* scanned documents (IDs, phone numbers,
addresses) are treated as part of user content on-device. SnapText does not
separately classify or upload those fields.

## 4. Processing and storage

- Document images and SQLite records are stored in **application-private**
  storage on the device (via Flutter `path_provider` / Android app sandbox).
- Exports (TXT / PDF) are written to temporary/cache locations for sharing, then
  may be deleted by in-app cleanup paths.
- Android Auto Backup / cloud backup for app data is configured to **not** back
  up application files, databases, and preferences (`allowBackup="false"` plus
  extraction rules). Device OEM backups outside Android Auto Backup may still
  exist — [PLACEHOLDER confirm OEM behavior if needed].

## 5. Third-party SDKs and Google components

SnapText embeds or invokes Google-provided mobile components, including:

- **Google ML Kit Text Recognition** (on-device OCR models; Devanagari model may
  be bundled / downloaded via Google infrastructure).
- **Google ML Kit Document Scanner** (Android; UI/models via **Google Play
  services**; first-use model download may occur).
- **Android system camera / photo picker / share sheet** for capture and sharing.
- **Google Mobile Ads (AdMob)** and **User Messaging Platform (UMP)** for the
  optional Home-screen native advertisement and legally required consent /
  privacy messaging where applicable.

These components are provided by Google. They may communicate with Google
services for model delivery, Play services updates, advertising requests,
consent status, or other Google-managed functions **outside SnapText’s
control**. SnapText itself does not implement a custom upload of your scans to
a SnapText server.

**No** Firebase Analytics or Crashlytics is included in this Phase 6C build.

### Subscriptions (Google Play Billing via RevenueCat)

When SnapText Pro is offered:

- Purchases use **Google Play Billing** through the **RevenueCat** SDK
  (`purchases_flutter`). There is no SnapText login; RevenueCat may use an
  anonymous App User ID plus the Google Play account for purchase ownership.
- RevenueCat / Google may process purchase tokens, product identifiers,
  anonymous app user identifiers, device / app metadata, and IP addresses as
  needed to validate subscriptions. **[CONFIRM against current RevenueCat and
  Google Play Billing Data Safety disclosures before submission.]**
- SnapText does **not** send document images or OCR text to RevenueCat.
- Subscription validation requires network connectivity. Core OCR remains
  on-device and usable offline; purchase restore / status refresh needs network.
- Active Pro subscribers do not receive the Home advertisement.

### Advertising (AdMob)

When advertisements are enabled for a build:

- SnapText may request a **single compact native ad** on the Home screen only.
- Ads are **not** shown during Scan, camera capture, Preview, OCR, Verify,
  Editor, export, PDF rendering, History, or Settings content workflows.
- AdMob / Google may process device and advertising-related signals as described
  in Google’s disclosures (for example advertising ID / app-set ID where
  available, IP address, device/app info, and diagnostic information for ad
  serving and fraud prevention). **[CONFIRM against current Google Mobile Ads /
  AdMob Data Safety disclosure before Play submission.]**
- Personalization of ads depends on applicable law, Google’s policies, and the
  user’s consent / privacy choices gathered via UMP where required.
- SnapText sets a maximum ad content rating of **G** (general). Child-directed
  or Families-policy treatment is **not** configured by default and requires a
  deliberate developer policy decision aligned with Play Console age groups.
- Offline: core SnapText features continue; ads simply do not load.

## 6. Network communication

- Core document features are designed to work **without a SnapText backend**.
- Debug builds may use `INTERNET` for Flutter tooling (hot reload).
- Release builds include network-related permissions pulled by Google Play
  services / ML Kit / AdMob (`INTERNET`, `ACCESS_NETWORK_STATE` in merged
  manifests). That does **not** mean SnapText uploads your documents to a
  SnapText cloud.
- Advertising requests and UMP consent lookups require network connectivity
  when ads are enabled.

Do **not** claim “zero network use by every SDK on every device.”

## 7. Sharing

When you use **Share**, Android’s system share sheet delivers a file you chose
to export to the destination app you select (email, Drive, messaging, etc.).
Those destinations have their own privacy policies.

## 8. Retention and deletion

- Documents remain until you delete them in History or use **Delete local data**
  in Settings (removes saved documents, page images, temporary selections, and
  related preferences as implemented; theme preference may be retained).
- Uninstalling the app removes app-private storage on typical Android devices.
- Advertising / consent preferences may also be managed through the in-app
  **Advertising privacy options** entry when UMP reports that entry is required,
  and through device-level ad / privacy settings.

## 9. Children

[PLACEHOLDER — age rating / designed for / not directed at children under 13
(or local equivalent). Align with Play content rating questionnaire.]

Do not enable Google Play Families / child-directed ad treatment without
confirming the intended audience and AdMob Families policies.

## 10. Your choices

- Deny camera/photos permission (features that need them will not work).
- Delete individual documents or wipe local data.
- Export and share only when you choose.
- Where required, review advertising consent and use **Advertising privacy
  options** in Settings when shown.
- Subscribe to SnapText Pro, restore purchases, or manage / cancel the
  subscription in Google Play.
- Core scanning and OCR remain available without a subscription, if advertising
  consent is declined, or if the device is offline (ads / purchase sync will not
  complete offline).

## 11. Changes

We may update this policy. [PLACEHOLDER — how users are notified].

## 12. Contact

Questions: [PLACEHOLDER email].

---

### Developer confirmation checklist

- [ ] Legal entity name and contact finalized
- [ ] Public HTTPS policy URL hosted
- [ ] Children / audience answers aligned with Play Console
- [ ] AdMob account + privacy message (UMP) configured before live ads
- [ ] Production AdMob App ID + Native unit ID supplied (not Google sample IDs)
- [ ] Data Safety form matches this draft after final Google Ads SDK disclosure review
- [ ] No analytics added without updating this document

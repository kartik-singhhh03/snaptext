import type { Metadata } from 'next';
import { AnalyticsPreferencesButton } from '@/components/analytics/AnalyticsPreferencesButton';
import {
  absoluteUrl,
  brand,
  legalLastUpdated,
  publisherLegalName,
  supportEmail,
} from '@/lib/site';

export const metadata: Metadata = {
  title: 'Privacy Policy',
  description:
    'How SnapText handles on-device OCR, local document storage, website analytics consent, the launch waitlist, AdMob, UMP consent, and RevenueCat subscriptions.',
  alternates: absoluteUrl('/privacy/')
    ? { canonical: absoluteUrl('/privacy/') }
    : undefined,
};

export default function PrivacyPage() {
  return (
    <section className="section">
      <div className="wrap prose">
        <h1>Privacy Policy</h1>
        <p className="muted">Last updated: {legalLastUpdated}</p>

        <p className="note">
          <strong>Developer / legal review.</strong> This policy describes the
          SnapText Android app as implemented (offline-first OCR, local storage,
          optional AdMob Home ads with UMP, and optional SnapText Pro via Google
          Play Billing and RevenueCat) and the SnapText marketing website launch
          waitlist. It is not a certification of GDPR, UK GDPR, Swiss,
          CCPA/CPRA, or other worldwide compliance. Complete the flagged items
          below, align Google Play Data Safety with current Google / RevenueCat
          disclosures, and obtain legal review before relying on this page as
          final counsel-approved text.
        </p>

        <h2>1. Who we are</h2>
        <p>
          <strong>{brand.name}</strong> is an Android application (package{' '}
          <code>com.snaptext.snaptext</code>) for document scanning, on-device
          text extraction, and local PDF, text and image tools.
        </p>
        {publisherLegalName ? (
          <p>
            Publisher: <strong>{publisherLegalName}</strong>.
          </p>
        ) : (
          <p className="note">
            <strong>Developer input needed:</strong> formal legal / publisher
            name for Play Console and this policy has not been set. Do not invent
            a company name. Set{' '}
            <code>NEXT_PUBLIC_PUBLISHER_LEGAL_NAME</code> when confirmed. No
            residential address is published on this site.
          </p>
        )}
        <p>
          Privacy and support contact:{' '}
          <a href={`mailto:${supportEmail}`}>{supportEmail}</a>
        </p>

        <h2>2. Summary</h2>
        <p>
          SnapText is designed as an <strong>offline-first</strong> document
          app. Images you capture or import, text extracted by OCR, and files
          you process in the PDF, Text and Image workspaces are handled{' '}
          <strong>on your device</strong> for scanning, editing, history, export
          and sharing features you choose to use.
        </p>
        <p>
          Core document, text and image processing is performed locally on your
          device. Advertising, purchase and certain diagnostic services may
          process their own technical or transaction-related information as
          explained in this policy.
        </p>
        <p>
          SnapText does <strong>not</strong> operate a SnapText cloud account,
          SnapText login, or SnapText remote document server in the current app.
          SnapText does <strong>not</strong> upload your document images or OCR
          text to a SnapText backend for recognition or storage.
        </p>
        <p>
          Optional Home-screen advertising uses <strong>Google AdMob</strong>{' '}
          with Google’s <strong>User Messaging Platform (UMP)</strong> for
          consent where required. Optional <strong>SnapText Pro</strong> uses{' '}
          <strong>Google Play Billing</strong> through the{' '}
          <strong>RevenueCat</strong> SDK. Document images and OCR text are{' '}
          <strong>not</strong> sent by SnapText to AdMob or RevenueCat.
        </p>
        <p>
          The SnapText website may also use <strong>Google Analytics 4</strong>{' '}
          for traffic and engagement measurement, but only after a visitor
          explicitly accepts analytics.
        </p>

        <h2>3. Information the app accesses or creates</h2>
        <ul>
          <li>
            <strong>Photos and images</strong> — camera captures, gallery
            imports, and Document Scanner page images used for OCR and History.
          </li>
          <li>
            <strong>User content</strong> — extracted or edited text, document
            titles, and related corrections you make in the app.
          </li>
          <li>
            <strong>App settings</strong> — for example theme and OCR script
            preference, stored with on-device preferences.
          </li>
          <li>
            <strong>Local app files</strong> — SQLite database records, private
            image files, and temporary export files used for persistence and
            sharing.
          </li>
        </ul>
        <p>
          Text that appears inside a scan (for example IDs or addresses) is
          treated as part of your on-device document content. SnapText does not
          separately classify or upload those fields to a SnapText server.
        </p>

        <h2>4. On-device OCR, local tools and storage</h2>
        <p>
          Optical character recognition uses <strong>Google ML Kit</strong> text
          recognition on the device. Document capture may use Google ML Kit
          Document Scanner / Google Play services UI and models (first-use model
          download may occur through Google infrastructure). Portrait background
          masking uses Google ML Kit <strong>Selfie Segmentation</strong> on the
          device (people-focused; not general object removal). ML Kit may send
          limited diagnostic or performance data under Google’s ML Kit terms;
          SnapText does not upload your document pixels to a SnapText server for
          these features.
        </p>
        <p>
          PDF merge/split/compress/protect, text cleaning/formatting, and image
          resize/compress/convert tools run locally in the app. Password values
          you enter to protect a PDF are used only for that operation and are not
          stored in History or preferences.
        </p>
        <p>
          Document images and SQLite records are stored in application-private
          storage on the device (Flutter <code>path_provider</code> / Android
          app sandbox). Android Auto Backup for app data is configured with{' '}
          <code>allowBackup=&quot;false&quot;</code> and related extraction
          rules so SnapText does not opt into backing up app files, databases,
          and preferences through that mechanism. Device or OEM backups outside
          Android Auto Backup may still exist depending on the device
          manufacturer and user settings.
        </p>

        <h2>5. What SnapText does not upload</h2>
        <p>
          SnapText does not implement a custom upload of your scans or OCR text
          to a SnapText cloud. Core scanning and OCR are designed to work without
          a SnapText backend. When you use Share, the system share sheet delivers
          a file you chose to export to the destination app you select; those
          destinations have their own privacy policies.
        </p>
        <p>
          Release builds may include network-related permissions introduced by
          Google Play services, ML Kit, and AdMob (for example{' '}
          <code>INTERNET</code> and <code>ACCESS_NETWORK_STATE</code>). That
          does <strong>not</strong> mean SnapText uploads your documents to a
          SnapText server. Do not interpret this policy as a claim of “zero
          network use by every SDK on every device.”
        </p>

        <h2>6. Advertising (Google Mobile Ads / AdMob) and UMP</h2>
        <p>
          When advertisements are enabled for a build and you are not an active
          SnapText Pro subscriber, SnapText may request a single compact{' '}
          <strong>native ad on the Home screen only</strong>. Ads are not shown
          on scanner, preview, OCR, verify, editor, export, history, or settings
          content workflows.
        </p>
        <p>
          SnapText uses Google’s <strong>UMP</strong> to request consent
          information and show a consent form when required before Mobile Ads
          initialization. If ads are not permitted after consent checks, SnapText
          does not initialize Mobile Ads for loading and hides the Home
          placement. Where UMP reports that a privacy-options entry is required,
          Settings may show <strong>Advertising privacy options</strong>.
        </p>
        <p>
          Google / AdMob may process advertising-related signals as described in
          Google’s disclosures (for example advertising ID or app-set ID where
          available, IP address, device and app information, and diagnostics
          used for ad serving and fraud prevention). SnapText sets a maximum ad
          content rating of <strong>G</strong> (general). Personalization depends
          on applicable law, Google’s policies, and your UMP / device privacy
          choices. SnapText does not pass document images or OCR text into ad
          requests.
        </p>
        <p className="note">
          <strong>Confirm before Play submission:</strong> complete AdMob Data
          Safety / Advertising ID declarations against Google’s current Mobile
          Ads disclosures. Live ads also require real AdMob IDs, a published UMP
          privacy message, and a valid{' '}
          <a href="https://snaptext-xi.vercel.app/app-ads.txt">app-ads.txt</a>{' '}
          once a publisher ID is configured (example-only files must not be used
          as production authorization).
        </p>

        <h2>7. Subscriptions (RevenueCat and Google Play Billing)</h2>
        <p>
          Optional SnapText Pro purchases use <strong>Google Play Billing</strong>{' '}
          through the <strong>RevenueCat</strong> SDK (
          <code>purchases_flutter</code>). There is no SnapText account
          registration. RevenueCat may use an anonymous App User ID together with
          your Google Play account for purchase ownership.
        </p>
        <p>
          RevenueCat and Google may process purchase tokens, product identifiers,
          anonymous app user identifiers, device or app metadata, and IP
          addresses as needed to validate subscriptions, as described in their
          policies. SnapText does not send document images or OCR text to
          RevenueCat. Purchase restore and entitlement refresh need network
          access; core OCR remains usable offline. Active Pro subscribers do not
          receive the Home advertisement.
        </p>
        <p className="note">
          <strong>Confirm before Play submission:</strong> align the Play Data
          Safety form with current RevenueCat and Google Play Billing
          disclosures.
        </p>

        <h2>8. Device identifiers and diagnostics</h2>
        <p>
          SnapText does <strong>not</strong> include Firebase Analytics,
          Crashlytics, or a first-party analytics SDK in the current app
          dependencies. Advertising-related identifiers and diagnostics may
          still be processed by Google’s ads stack when ads are enabled, as noted
          above. Merged Android manifests may include Advertising ID / Ad
          Services-related permissions from Google Mobile Ads — declare
          Advertising ID use in Play Console when shipping ads.
        </p>

        <h2>9. Website launch waitlist</h2>
        <p>
          The SnapText marketing website may offer a voluntary{' '}
          <strong>launch waitlist</strong> so interested people can receive
          announcements when the Android app becomes publicly available and
          related product updates.
        </p>
        <p>
          When you submit the waitlist form, we collect the{' '}
          <strong>email address</strong> you provide, any{' '}
          <strong>optional interest selection</strong> you choose, and your{' '}
          <strong>explicit consent</strong> to receive SnapText launch
          announcements and product updates. We do not use the waitlist form to
          collect phone numbers or residential addresses.
        </p>
        <p>
          Form submissions are processed by <strong>Tally</strong> (the form
          provider). Completed signups are synced to a{' '}
          <strong>private Google Sheet</strong> controlled by SnapText for
          managing the launch list. Tally and Google process that information as
          service providers under their own policies. SnapText does{' '}
          <strong>not</strong> claim that waitlist email addresses are never
          shared with service providers — Tally and Google Sheets are required
          for this flow.
        </p>
        <p>
          Purpose of processing: to notify you about SnapText’s public launch and
          related product updates you consented to receive. We do not sell
          waitlist emails. We do not use waitlist signup alone as consent for
          unrelated marketing beyond the launch / product updates described in
          the form.
        </p>
        <p>
          To request removal from the waitlist or to stop receiving these
          updates, email{' '}
          <a href={`mailto:${supportEmail}`}>{supportEmail}</a> with the address
          you used to sign up. You may also use any unsubscribe mechanism
          included in future announcement emails when available.
        </p>
        <p>
          Document images and OCR text from the Android app are{' '}
          <strong>not</strong> collected through the website waitlist.
        </p>

        <h2>10. Website analytics (Google Analytics 4)</h2>
        <p>
          The SnapText website may use <strong>Google Analytics 4 (GA4)</strong>{' '}
          to understand website traffic, acquisition sources, broad geographic
          audience, device categories, engagement, waitlist interest, pricing
          interest, guide clicks, and advertiser enquiry interest.
        </p>
        <p>
          GA4 is controlled through a visitor consent choice on this website.
          Until analytics consent is granted, analytics storage is denied and
          the Google Analytics tag is not initialized for measurement. If you
          reject analytics or later withdraw consent, the website stops sending
          further GA4 events from that browser session.
        </p>
        <p>
          Website analytics events are designed to avoid sending waitlist email
          addresses, Tally form answers, contact message contents, or other
          intentional personally identifying form values as analytics event
          parameters. We may record non-sensitive metadata such as page paths,
          CTA location, destination type, feature name, and whether a waitlist
          submission succeeded.
        </p>
        <p>
          Google may process technical and usage information such as page views,
          approximate location derived from IP, referrer, device/browser data,
          and engagement metrics under its own terms. SnapText does not use this
          analytics setup to enable advertising personalization.
        </p>
        <p>
          You can change or withdraw your website analytics choice at any time:
        </p>
        <p>
          <AnalyticsPreferencesButton className="btn btn-ghost" />
        </p>

        <h2>11. Third-party services</h2>
        <p>
          Third parties process data under their own policies, including:
        </p>
        <ul>
          <li>
            <a href="https://policies.google.com/privacy">
              Google Privacy Policy
            </a>{' '}
            (ML Kit, Play services, AdMob, UMP, Play Billing, Google Sheets)
          </li>
          <li>
            <a href="https://www.google.com/policies/technologies/ads/">
              Google advertising technologies
            </a>
          </li>
          <li>
            <a href="https://www.revenuecat.com/privacy">
              RevenueCat Privacy Policy
            </a>
          </li>
          <li>
            <a href="https://tally.so/help/privacy-policy">
              Tally Privacy Policy
            </a>{' '}
            (website launch waitlist form processing)
          </li>
          <li>
            <a href="https://support.google.com/analytics/answer/7318509">
              Google Analytics Privacy Information
            </a>
          </li>
          <li>
            <a href="https://play.google.com/about/play-terms/">
              Google Play Terms of Service
            </a>
          </li>
        </ul>

        <h2>12. Retention and deletion</h2>
        <ul>
          <li>
            Documents remain on the device until you delete them in History or
            use <strong>Delete local data</strong> in Settings (removes saved
            documents, page images, temporary selections, and related
            preferences as implemented; theme preference may be retained).
          </li>
          <li>
            Uninstalling the app removes app-private storage on typical Android
            devices.
          </li>
          <li>
            Advertising and consent preferences may also be managed through
            in-app Advertising privacy options (when shown) and device-level ad
            / privacy settings.
          </li>
          <li>
            Waitlist email addresses are retained while the launch list is
            active and for a reasonable period afterward to honour removal
            requests and operational records, then deleted or suppressed from
            further announcements when you ask to be removed.
          </li>
        </ul>

        <h2>13. Your choices and privacy rights</h2>
        <p>
          You can deny camera or photos permission (features that need them will
          not work); delete individual documents or wipe local data; export or
          share only when you choose; review advertising consent and privacy
          options where required; and subscribe, restore, or manage / cancel
          SnapText Pro in Google Play. Core scanning and OCR remain available
          without a subscription, if advertising consent is declined, or while
          offline (ads and purchase sync will not complete offline).
        </p>
        <p>
          Depending on where you live (including the EEA, United Kingdom,
          Switzerland, and various US states), you may have rights to access,
          correct, delete, or restrict certain processing, or to object to
          certain advertising uses. For SnapText-held on-device content, use the
          in-app deletion controls or uninstall. For waitlist emails, email{' '}
          <a href={`mailto:${supportEmail}`}>{supportEmail}</a>. For data
          processed by Google, Tally, or RevenueCat, use their tools and
          policies and contact us at the same address so we can help route a
          request. This section describes available product controls; it does
          not assert that SnapText has completed a formal GDPR, UK GDPR, Swiss
          FADP, or CCPA/CPRA compliance programme.
        </p>
        <p>
          Website visitors can also reopen <strong>Analytics preferences</strong>{' '}
          from the footer or this page to change analytics consent later.
        </p>

        <h2>14. Children</h2>
        <p>
          SnapText is intended as a general-productivity document tool and is{' '}
          <strong>not directed at children under 13</strong> (or the equivalent
          minimum age in your country). We do not knowingly collect personal
          information from children through a SnapText account (the app has no
          SnapText login). Google Play content rating, target audience, and any
          Families / child-directed AdMob settings must be completed by the
          publisher in Play Console and AdMob and kept aligned with this
          statement.
        </p>
        <p className="note">
          <strong>Developer input needed:</strong> confirm the Play Console age
          groups / content rating questionnaire answers before production
          release. Do not enable Google Play Families or child-directed ad
          treatment without a deliberate audience decision.
        </p>

        <h2>15. International users</h2>
        <p>
          SnapText may be used by people in many countries. Advertising consent
          (UMP), Google Play Billing, RevenueCat, and the website waitlist
          (Tally / Google Sheets) operate under those providers’ international
          practices. If you use SnapText from the EEA, UK, Switzerland, or the
          United States, review Google’s, Tally’s, and RevenueCat’s notices for
          how they handle cross-border transfers and advertising identifiers.
          SnapText’s own document processing remains on your device.
        </p>

        <h2>16. Changes</h2>
        <p>
          We may update this Privacy Policy when the app or its third-party
          integrations change. The “Last updated” date at the top will change
          when we publish revisions at{' '}
          <a href="https://snaptext-xi.vercel.app/privacy/">
            https://snaptext-xi.vercel.app/privacy/
          </a>
          .
        </p>

        <h2>17. Contact</h2>
        <p>
          Privacy questions:{' '}
          <a href={`mailto:${supportEmail}`}>{supportEmail}</a>
        </p>
      </div>
    </section>
  );
}

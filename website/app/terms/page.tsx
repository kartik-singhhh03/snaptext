import type { Metadata } from 'next';
import {
  absoluteUrl,
  brand,
  legalLastUpdated,
  publisherLegalName,
  supportEmail,
} from '@/lib/site';

export const metadata: Metadata = {
  title: 'Terms of Use',
  description:
    'Terms for using SnapText, including free features, SnapText Pro subscriptions, billing, and OCR limitations.',
  alternates: absoluteUrl('/terms/')
    ? { canonical: absoluteUrl('/terms/') }
    : undefined,
};

export default function TermsPage() {
  return (
    <section className="section">
      <div className="wrap prose">
        <h1>Terms of Use</h1>
        <p className="muted">Last updated: {legalLastUpdated}</p>

        <p className="note">
          <strong>Developer / legal review.</strong> These Terms describe the
          SnapText Android app and this marketing website. They are not a
          substitute for jurisdiction-specific consumer-law advice. Complete
          flagged publisher identity and governing-law items, and obtain legal
          review, before treating this page as final counsel-approved terms.
        </p>

        <h2>1. Agreement</h2>
        <p>
          These Terms govern your use of the {brand.name} Android application
          (package <code>com.snaptext.snaptext</code>) and this website (
          <a href="https://snaptext-xi.vercel.app/">
            https://snaptext-xi.vercel.app/
          </a>
          ). By installing or using SnapText you agree to these Terms and the{' '}
          <a href="/privacy/">Privacy Policy</a>.
        </p>
        {publisherLegalName ? (
          <p>
            SnapText is published by <strong>{publisherLegalName}</strong>.
          </p>
        ) : (
          <p className="note">
            <strong>Developer input needed:</strong> formal legal / publisher
            name is not set yet. Set{' '}
            <code>NEXT_PUBLIC_PUBLISHER_LEGAL_NAME</code> when confirmed. No
            residential address is published here.
          </p>
        )}

        <h2>2. The service</h2>
        <p>
          SnapText provides on-device document capture assistance, OCR text
          extraction (Google ML Kit), local editing, document History, and
          export / share features (including plain text and PDF export modes
          implemented in the app). This website is informational and does{' '}
          <strong>not</strong> perform OCR on your documents in the browser.
        </p>

        <h2>3. Free functionality</h2>
        <p>
          Without a paid subscription you may use SnapText’s basic scanning,
          on-device OCR (including supported Latin and Devanagari workflows),
          editing, History, and standard export / share features, subject to
          device capabilities and these Terms. The free experience may show a
          Google AdMob native advertisement on the Home screen only, subject to
          consent requirements and build configuration.
        </p>

        <h2>4. SnapText Pro</h2>
        <p>
          Optional <strong>SnapText Pro</strong> is an auto-renewing
          subscription sold through Google Play. While the Pro entitlement is
          active, Home-screen advertisements are removed. Basic scanning and OCR
          remain available on the free tier; Pro’s current paid benefit is an
          ad-free Home experience for the active subscription period. Benefits
          may evolve; the Google Play product page and in-app disclosure at
          purchase control the offer you buy.
        </p>

        <h2>5. Billing, renewal, and cancellation</h2>
        <p>
          Prices are charged by Google Play in your local store currency and
          shown in-app from live store price strings (not hardcoded marketing
          figures). Subscriptions renew automatically until you cancel in Google
          Play subscription settings. SnapText cannot cancel Play billing on your
          behalf; use Manage subscription in the app (opens Google Play) or Play
          Subscriptions. Refunds, chargebacks, and billing disputes are handled
          under <strong>Google Play’s refund and payment policies</strong>, not
          by a separate SnapText payment processor.
        </p>

        <h2>6. Accounts</h2>
        <p>
          SnapText does not require a SnapText login. Purchases use your Google
          Play account via Google Play Billing and the RevenueCat SDK.
        </p>

        <h2>7. Acceptable use and user responsibilities</h2>
        <ul>
          <li>
            Use SnapText only in accordance with applicable law and Google Play
            policies.
          </li>
          <li>
            Do not misuse the app to infringe others’ rights, to process content
            you are not entitled to scan, or to disrupt Google Play Billing,
            AdMob, device security, or other users.
          </li>
          <li>
            You are responsible for reviewing OCR and export outputs before
            relying on them.
          </li>
          <li>
            You are responsible for backing up important documents; local wipe
            and uninstall permanently remove app-private SnapText data on typical
            devices.
          </li>
        </ul>

        <h2>8. OCR accuracy and service limitations</h2>
        <p>
          OCR can be incomplete or incorrect (including for handwriting, poor
          lighting, skewed photos, uncommon fonts, or complex tables). SnapText
          does not guarantee perfect recognition, searchable-PDF text placement,
          or suitability for legal, financial, medical, immigration, or other
          critical purposes. Always verify results.
        </p>
        <p>
          Features that depend on Google Play services, ML Kit models, AdMob,
          RevenueCat, or network connectivity may be unavailable offline or when
          those services fail. SnapText does not promise uninterrupted or
          error-free operation.
        </p>

        <h2>9. Intellectual property</h2>
        <p>
          SnapText branding, UI, and non-third-party code are owned by the
          publisher. Third-party SDKs (including Google ML Kit, Google Mobile
          Ads, RevenueCat, and related components) remain subject to their
          licences and terms. You retain rights to your document content; you
          grant only the limited permission needed for the app to process that
          content on your device to provide the features you use.
        </p>

        <h2>10. Disclaimers and limitation of liability</h2>
        <p>
          To the fullest extent permitted by law, SnapText and this website are
          provided <strong>“as is”</strong> and <strong>“as available”</strong>{' '}
          without warranties of any kind, whether express or implied, including
          merchantability, fitness for a particular purpose, and
          non-infringement.
        </p>
        <p>
          To the fullest extent permitted by law, the publisher is not liable for
          indirect, incidental, special, consequential, or punitive damages, or
          for loss of data, profits, or business arising from your use of
          SnapText or reliance on OCR output. Where liability cannot be excluded,
          it is limited to the amount you paid for SnapText Pro in the three
          months before the claim (or the minimum amount required by mandatory
          law if greater).
        </p>
        <p className="note">
          <strong>Legal review needed:</strong> mandatory consumer-protection
          rights in your country (including EEA / UK / other jurisdictions) may
          give you remedies that these Terms cannot limit. Nothing here is
          intended to exclude liability that cannot legally be excluded.
        </p>

        <h2>11. Changes</h2>
        <p>
          We may update these Terms when the product or store offerings change.
          The “Last updated” date will change when revisions are published at{' '}
          <a href="https://snaptext-xi.vercel.app/terms/">
            https://snaptext-xi.vercel.app/terms/
          </a>
          . Continued use after an update constitutes acceptance where permitted
          by law.
        </p>

        <h2>12. Support and contact</h2>
        <p>
          Support:{' '}
          <a href={`mailto:${supportEmail}`}>{supportEmail}</a>
          . Also see the <a href="/support/">Support</a> page.
        </p>

        <h2>13. Governing law</h2>
        <p className="note">
          <strong>Developer / legal input needed:</strong> governing law and
          venue have not been finalized for this publisher. Until counsel
          specifies otherwise, disputes may be subject to the mandatory consumer
          laws of your country of residence and Google Play’s applicable terms.
          Do not treat a missing governing-law clause as a completed legal
          choice-of-law election.
        </p>
      </div>
    </section>
  );
}

import type { Metadata } from 'next';
import { absoluteUrl } from '@/lib/site';

export const metadata: Metadata = {
  title: 'Terms of use',
  description:
    'SnapText terms summary. Publish a reviewed Terms page before store launch.',
  alternates: absoluteUrl('/terms/')
    ? { canonical: absoluteUrl('/terms/') }
    : undefined,
};

export default function TermsPage() {
  return (
    <section className="section">
      <div className="wrap prose">
        <h1>Terms of use</h1>
        <p className="note">
          <strong>Draft — not final legal terms.</strong> Developer/legal review
          text lives in <code>docs/TERMS_OF_USE_DRAFT.md</code>. Do not treat
          this marketing page as binding terms until reviewed, given real
          developer identity, and published at a stable HTTPS URL.
        </p>
        <h2>The service</h2>
        <p>
          SnapText is an Android application for scanning documents, extracting
          text with on-device OCR, editing, and exporting files. This website is
          informational and does not provide browser OCR.
        </p>
        <h2>Subscriptions</h2>
        <p>
          Optional SnapText Pro subscriptions are sold through Google Play,
          auto-renew until cancelled in Google Play, and currently remove
          Home-screen advertisements while active. Store prices and renewal
          terms shown at purchase control the transaction.
        </p>
        <h2>Accuracy</h2>
        <p>
          OCR can be wrong. You are responsible for reviewing outputs before
          relying on them.
        </p>
      </div>
    </section>
  );
}

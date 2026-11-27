import type { Metadata } from 'next';
import { absoluteUrl, supportEmail } from '@/lib/site';

export const metadata: Metadata = {
  title: 'Privacy',
  description:
    'SnapText privacy summary for the marketing site. The binding policy must be hosted publicly before Play listing.',
  alternates: absoluteUrl('/privacy/')
    ? { canonical: absoluteUrl('/privacy/') }
    : undefined,
};

export default function PrivacyPage() {
  return (
    <section className="section">
      <div className="wrap prose">
        <h1>Privacy</h1>
        <p className="note">
          <strong>Draft — not final legal policy.</strong> This page summarises
          the product design only. Before Google Play production publication,
          replace placeholders with a lawyer-reviewed policy at a stable HTTPS
          URL (real developer identity and contact), and keep Data Safety
          aligned. Draft details live in the repository at{' '}
          <code>docs/PRIVACY_POLICY_DRAFT.md</code>.
        </p>
        <h2>Documents and OCR</h2>
        <p>
          SnapText is offline-first for scanning and OCR. Document images and
          extracted text are processed and stored on the device for app
          features. SnapText does not operate a SnapText cloud document server.
        </p>
        <h2>Advertising and subscriptions</h2>
        <p>
          The free app may show a Home-screen ad via Google AdMob / UMP.
          SnapText Pro uses Google Play Billing through RevenueCat. Active Pro
          removes Home ads. Advertising and purchase validation need network
          access. SnapText does not send document images or OCR text to AdMob or
          RevenueCat.
        </p>
        <h2>Contact</h2>
        {supportEmail ? (
          <p>
            Privacy questions:{' '}
            <a href={`mailto:${supportEmail}`}>{supportEmail}</a>
          </p>
        ) : (
          <p className="muted">
            Support email not configured yet (
            <code>NEXT_PUBLIC_SUPPORT_EMAIL</code>).
          </p>
        )}
      </div>
    </section>
  );
}

import type { Metadata } from 'next';
import { absoluteUrl, supportEmail } from '@/lib/site';

export const metadata: Metadata = {
  title: 'Support',
  description: 'Get help with SnapText scanning, OCR, export, ads, and Pro.',
  alternates: absoluteUrl('/support/')
    ? { canonical: absoluteUrl('/support/') }
    : undefined,
};

export default function SupportPage() {
  return (
    <section className="section">
      <div className="wrap prose">
        <h1>Support</h1>
        <p>
          For help with scanning, recognition, export, advertisements, or
          SnapText Pro, contact the publisher once a support address is
          configured.
        </p>
        {supportEmail ? (
          <p>
            Email <a href={`mailto:${supportEmail}`}>{supportEmail}</a>
          </p>
        ) : (
          <p className="note">
            No public support email is configured yet. Set{' '}
            <code>NEXT_PUBLIC_SUPPORT_EMAIL</code> before launch.
          </p>
        )}
        <h2>Manage or cancel Pro</h2>
        <p>
          Subscriptions are managed in Google Play (Subscriptions). The app
          cannot cancel billing itself.
        </p>
      </div>
    </section>
  );
}

import type { Metadata } from 'next';
import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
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
          SnapText Pro, email the publisher.
        </p>
        <p>
          Email{' '}
          <AnalyticsLink
            href={`mailto:${supportEmail}`}
            eventName="contact_click"
            ctaLocation="support_page"
          >
            {supportEmail}
          </AnalyticsLink>
        </p>
        <h2>Policies</h2>
        <p>
          Read the <a href="/privacy/">Privacy Policy</a> and{' '}
          <a href="/terms/">Terms of Use</a>.
        </p>
        <h2>Manage or cancel Pro</h2>
        <p>
          Subscriptions are managed in Google Play (Subscriptions). The app
          cannot cancel billing itself. Use Manage subscription in SnapText or
          open Google Play → Payments &amp; subscriptions.
        </p>
      </div>
    </section>
  );
}

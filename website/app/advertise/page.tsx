import type { Metadata } from 'next';
import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import { absoluteUrl, supportEmail } from '@/lib/site';

export const metadata: Metadata = {
  title: 'Advertise with SnapText',
  description:
    'Enquire about a manually approved sponsored placement on the SnapText Android home screen. No automated marketplace.',
  alternates: absoluteUrl('/advertise/')
    ? { canonical: absoluteUrl('/advertise/') }
    : undefined,
};

/**
 * Manual advertiser enquiry — separate from the waitlist Tally form.
 * Optional: set NEXT_PUBLIC_TALLY_ADVERTISE_EMBED_URL later for a dedicated form.
 * Until then, use mailto with a structured subject (no executable advertiser HTML).
 */
export default function AdvertisePage() {
  const mailto = `mailto:${supportEmail}?subject=${encodeURIComponent(
    'SnapText advertise enquiry',
  )}`;

  return (
    <section className="section">
      <div className="wrap prose">
        <h1>Advertise with SnapText</h1>
        <p>
          SnapText offers a single, clearly labelled sponsored placement on the
          Home screen for free users. Campaigns are reviewed and scheduled
          manually — there is no self-serve advertiser dashboard yet.
        </p>
        <p>
          We do not sell document contents, filenames, or OCR text for
          advertising. Sponsors must not impersonate SnapText tools.
        </p>

        <h2>What we collect in an enquiry</h2>
        <ul>
          <li>Business name and website</li>
          <li>Product or service description</li>
          <li>Contact email</li>
          <li>Target audience</li>
          <li>Campaign dates</li>
          <li>Preferred placement notes</li>
          <li>Creative assets or link (validated image types/sizes)</li>
          <li>Budget range</li>
        </ul>

        <h2>Process</h2>
        <ol>
          <li>You submit an enquiry.</li>
          <li>We review creative, destination URL (HTTPS only), and fit.</li>
          <li>Approval, payment terms, and scheduling are handled manually.</li>
          <li>
            Live campaigns are published through a signed static feed — not
            through AdMob creatives mixed into the same object.
          </li>
        </ol>
        <p>
          Impression guarantees and automated reporting are not available until
          a first-party event pipeline exists. Do not treat this page as a
          claim of measured reach.
        </p>

        <h2>Contact</h2>
        <p>
          Email{' '}
          <AnalyticsLink
            href={mailto}
            eventName="advertise_cta_click"
            ctaLocation="advertise_page"
          >
            {supportEmail}
          </AnalyticsLink>{' '}
          with the fields listed above. A dedicated Tally form (separate from
          the waitlist) can be added later without changing the app package.
        </p>
      </div>
    </section>
  );
}

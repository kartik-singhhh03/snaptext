import type { Metadata } from 'next';
import { PlayCta, WaitlistCta } from '@/components/CtaButton';
import { PricingToggle } from '@/components/PricingToggle';
import { absoluteUrl } from '@/lib/site';

export const metadata: Metadata = {
  title: 'Pricing',
  description:
    'SnapText Pro reference pricing: USD international and INR India. Purchases are completed in Google Play.',
  alternates: absoluteUrl('/pricing/')
    ? { canonical: absoluteUrl('/pricing/') }
    : undefined,
};

export default function PricingPage() {
  return (
    <section className="section">
      <div className="wrap prose">
        <nav className="breadcrumbs" aria-label="Breadcrumb">
          <a href="/">Home</a> / Pricing
        </nav>
        <h1>SnapText Pro pricing</h1>
        <p>
          Simple scanning with an optional Pro subscription. One product with
          monthly and annual plans — both unlock the same entitlement: an
          ad-free Home experience while Pro is active.
        </p>
        <PricingToggle />
        <h2>What Pro includes today</h2>
        <ul>
          <li>Removal of the Home-screen native advertisement</li>
        </ul>
        <p className="muted">
          Basic scanning, OCR, editing, history, and standard exports remain
          free. Do not expect website checkout — billing is Google Play only for
          the Android app.
        </p>
        <div className="cta-row">
          <WaitlistCta ctaLocation="pricing_page" secondaryEvent="pricing_cta_click" />
          <PlayCta
            className="btn btn-ghost"
            ctaLocation="pricing_page"
            secondaryEvent="pricing_cta_click"
          />
        </div>
      </div>
    </section>
  );
}

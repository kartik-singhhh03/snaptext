import Link from 'next/link';
import { Reveal } from '@/components/Reveal';

export function PricingSection() {
  return (
    <section className="section" id="pricing" aria-labelledby="pricing-title">
      <div className="wrap">
        <Reveal className="section-head">
          <p className="section-kicker">SnapText Pro</p>
          <h2 id="pricing-title" className="section-title">
            Simple scanning.{' '}
            <span className="serif-accent">Optional Pro.</span>
          </h2>
          <p className="section-sub">
            Core scanning, OCR, editing, history, and standard exports stay
            available without Pro. Subscriptions are managed through Google Play
            Billing — live prices appear in the app and on Google Play.
          </p>
        </Reveal>

        <div className="pricing-grid">
          <Reveal delayMs={40}>
            <article className="price-teaser">
              <h3>SnapText</h3>
              <p>Free Android experience</p>
              <ul>
                <li>Document scanning &amp; gallery import</li>
                <li>On-device English &amp; Hindi OCR</li>
                <li>Review, edit, history, TXT &amp; PDF export</li>
                <li>Home-screen advertisement may appear</li>
              </ul>
            </article>
          </Reveal>

          <Reveal delayMs={120}>
            <article className="price-teaser featured">
              <h3>SnapText Pro</h3>
              <p>Optional subscription</p>
              <ul>
                <li>Everything in free SnapText</li>
                <li>Removes the Home-screen advertisement</li>
                <li>Monthly or annual plans via Google Play</li>
                <li>Cancel anytime in Google Play subscriptions</li>
              </ul>
            </article>
          </Reveal>
        </div>

        <Reveal className="cta-row pricing-actions" delayMs={160}>
          <Link className="btn btn-primary" href="/pricing/">
            Explore SnapText Pro
          </Link>
        </Reveal>
      </div>
    </section>
  );
}

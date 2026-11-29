import { Reveal } from '@/components/Reveal';
import { releaseStatus } from '@/lib/releaseStatus';

export function PricingSection() {
  return (
    <section className="section section-tight" aria-labelledby="pricing-title">
      <div className="wrap">
        <Reveal className="pricing-panel">
          <p className="section-kicker">Access</p>
          <h2 id="pricing-title" className="section-title">
            Useful document tools, without making every simple task a paid
            upgrade.
          </h2>
          <ul className="pricing-list">
            <li>Essential scanning and OCR pathways</li>
            <li>PDF, text and image utilities in one app</li>
            <li>Flexible controls with honest previews</li>
            <li>Offline-first document processing by design</li>
          </ul>
          <p className="workspace-note">
            {releaseStatus.proBenefitNote} Subscription prices come from Google
            Play when available. We do not promise that every feature stays free
            forever.
          </p>
        </Reveal>
      </div>
    </section>
  );
}

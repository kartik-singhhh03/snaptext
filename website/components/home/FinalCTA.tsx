import Link from 'next/link';
import { PlayCta, WaitlistCta } from '@/components/CtaButton';
import { Reveal } from '@/components/Reveal';

export function FinalCTA() {
  return (
    <section className="final-cta" aria-labelledby="final-cta-title">
      <div className="final-cta-glow" aria-hidden="true" />
      <div className="wrap">
        <Reveal>
          <h2 id="final-cta-title" className="section-title">
            Make every document{' '}
            <span className="serif-accent">more useful.</span>
          </h2>
          <p className="section-sub">
            Capture carefully. Review honestly. Export cleanly — with SnapText
            on Android. Join the launch list to hear when public access opens.
          </p>
          <div className="cta-row" style={{ justifyContent: 'center' }}>
            <WaitlistCta />
            <PlayCta className="btn btn-ghost" />
            <Link className="btn btn-link" href="#features">
              Explore features →
            </Link>
          </div>
        </Reveal>
      </div>
    </section>
  );
}

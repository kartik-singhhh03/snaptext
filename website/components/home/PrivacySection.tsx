import Link from 'next/link';
import { Reveal } from '@/components/Reveal';

export function PrivacySection() {
  return (
    <section className="section section-tight" aria-labelledby="privacy-title">
      <div className="wrap">
        <Reveal>
          <div className="privacy-panel">
            <div className="section-head">
              <p className="section-kicker">Privacy-first handling</p>
              <h2 id="privacy-title" className="section-title">
                Your documents deserve{' '}
                <span className="serif-accent">care.</span>
              </h2>
              <p className="section-sub" style={{ marginLeft: 0 }}>
                SnapText is designed as an offline-first scanner. Core OCR runs
                on your device. You can review extracted text before sharing.
                Free SnapText may show a Home-screen advertisement; SnapText Pro
                removes that ad while your subscription is active.
              </p>
            </div>

            <div className="privacy-grid">
              <article className="privacy-item">
                <h3>On-device OCR</h3>
                <p>
                  Recognition uses on-device models. SnapText does not upload your
                  pages to a SnapText backend for OCR.
                </p>
              </article>
              <article className="privacy-item">
                <h3>Review before share</h3>
                <p>
                  Edit extracted text and verify important fields so mistakes are
                  caught before export.
                </p>
              </article>
              <article className="privacy-item">
                <h3>Local documents</h3>
                <p>
                  Documents stay in app-private storage for history and export —
                  no SnapText cloud document account.
                </p>
              </article>
            </div>

            <Link className="btn btn-ghost" href="/privacy/">
              Read our privacy policy
            </Link>
          </div>
        </Reveal>
      </div>
    </section>
  );
}

import Link from 'next/link';
import { PlayCta } from '@/components/CtaButton';
import { ProductShowcase } from '@/components/home/ProductShowcase';

function ChipIcon({
  path,
  className,
}: {
  path: string;
  className: string;
}) {
  return (
    <span className={`chip-dot ${className}`} aria-hidden="true">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
        <path d={path} strokeLinecap="round" strokeLinejoin="round" />
      </svg>
    </span>
  );
}

export function HeroSection() {
  return (
    <section className="hero" aria-labelledby="hero-title">
      <div className="hero-glow" aria-hidden="true" />
      <div className="wrap">
        <div className="hero-inner">
          <p className="eyebrow hero-anim" style={{ ['--delay' as string]: '0ms' }}>
            SnapText · Document scanner &amp; OCR
          </p>

          <h1
            id="hero-title"
            className="hero-title hero-anim"
            style={{ ['--delay' as string]: '80ms' }}
          >
            Don&apos;t just scan.
            <span className="serif-accent">Be sure.</span>
          </h1>

          <p
            className="hero-lead hero-anim"
            style={{ ['--delay' as string]: '160ms' }}
          >
            Turn document photos into <strong>editable text</strong>. Review
            every result, make corrections and export clean{' '}
            <strong>TXT and PDFs</strong> — with OCR running on your device.
          </p>

          <div
            className="hero-anim"
            style={{ ['--delay' as string]: '240ms' }}
          >
            <div className="cta-row hero-actions" id="get-snaptext">
              <a className="btn btn-primary" href="#waitlist">
                Join the waitlist
              </a>
              <PlayCta className="btn btn-ghost" />
              <Link className="btn btn-link" href="#how-it-works">
                See how it works →
              </Link>
            </div>
            <p className="hero-note">
              Android app · Closed testing in progress · Public listing coming
              soon
            </p>
          </div>

          <div
            className="chip-row hero-anim"
            aria-label="Highlights"
            style={{ ['--delay' as string]: '320ms' }}
          >
            <span className="chip">
              <ChipIcon className="peach" path="M4 7h16M4 12h10M4 17h14" />
              Document scanning
            </span>
            <span className="chip">
              <ChipIcon
                className="lavender"
                path="M4 19V5h10l6 6v8H4z M14 5v6h6"
              />
              Hindi + English OCR
            </span>
            <span className="chip">
              <ChipIcon
                className="blue"
                path="M7 4h10a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2z M9 10h6 M9 14h4"
              />
              Searchable PDFs
            </span>
            <span className="chip">
              <ChipIcon
                className="warm"
                path="M12 3l7 4v5c0 4.5-3 7.5-7 9-4-1.5-7-4.5-7-9V7l7-4z"
              />
              Local documents
            </span>
          </div>
        </div>
      </div>

      <ProductShowcase />
    </section>
  );
}

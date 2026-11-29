import Link from 'next/link';
import { PlayCta, WaitlistCta } from '@/components/CtaButton';
import { StoreBadges } from '@/components/StoreBadges';
import { ProductShowcase } from '@/components/home/ProductShowcase';
import { closedTestingUrl, playStoreUrl } from '@/lib/site';
import { releaseStatus } from '@/lib/releaseStatus';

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

function HeroPrimaryCta() {
  if (releaseStatus.publicPlayListingLive && playStoreUrl) {
    return <PlayCta className="btn btn-primary" ctaLocation="hero" />;
  }
  if (closedTestingUrl) {
    return (
      <PlayCta
        className="btn btn-primary"
        ctaLocation="hero"
        liveLabel="Join closed testing"
      />
    );
  }
  return <WaitlistCta className="btn btn-primary" ctaLocation="hero" />;
}

export function HeroSection() {
  return (
    <section className="hero glow-region" aria-labelledby="hero-title">
      <div className="hero-glow" aria-hidden="true" />
      <div className="hero-glow-drift" aria-hidden="true" />
      <div className="wrap">
        <div className="hero-inner">
          <p className="eyebrow hero-anim" style={{ ['--delay' as string]: '0ms' }}>
            One app. Three connected workspaces.
          </p>

          <h1
            id="hero-title"
            className="hero-title hero-anim"
            style={{ ['--delay' as string]: '80ms' }}
          >
            Your documents,
            <span className="serif-accent">handled.</span>
          </h1>

          <p
            className="hero-lead hero-anim"
            style={{ ['--delay' as string]: '160ms' }}
          >
            Scan, extract, clean, convert and prepare your documents — all from
            your phone. From assignment PDFs and scanned notes to application
            photos and signatures, SnapText brings everyday document tools into
            one simple workspace.
          </p>

          <div
            className="hero-anim"
            style={{ ['--delay' as string]: '240ms' }}
          >
            <div className="cta-row hero-actions" id="get-snaptext">
              <HeroPrimaryCta />
              {!releaseStatus.publicPlayListingLive && closedTestingUrl ? (
                <WaitlistCta
                  className="btn btn-ghost"
                  label="Join the waitlist"
                  ctaLocation="hero_secondary"
                />
              ) : (
                <PlayCta className="btn btn-ghost" ctaLocation="hero_secondary" />
              )}
              <Link className="btn btn-link" href="#workspaces">
                Explore SnapText →
              </Link>
            </div>
            <p className="hero-note">{releaseStatus.heroNote}</p>
            <StoreBadges className="hero-store-badges" ctaLocation="hero_badges" />
          </div>

          <div
            className="chip-row hero-anim"
            aria-label="Highlights"
            style={{ ['--delay' as string]: '320ms' }}
          >
            <span className="chip">
              <ChipIcon className="peach" path="M4 7h16M4 12h10M4 17h14" />
              PDF workspace
            </span>
            <span className="chip">
              <ChipIcon
                className="lavender"
                path="M4 19V5h10l6 6v8H4z M14 5v6h6"
              />
              Text workspace
            </span>
            <span className="chip">
              <ChipIcon
                className="blue"
                path="M4 16l4-8 4 5 3-4 5 7H4z M8 8a2 2 0 1 0 0-4 2 2 0 0 0 0 4z"
              />
              Image workspace
            </span>
            <span className="chip">
              <ChipIcon
                className="warm"
                path="M12 3l7 4v5c0 4.5-3 7.5-7 9-4-1.5-7-4.5-7-9V7l7-4z"
              />
              On-device first
            </span>
          </div>
        </div>
      </div>

      <ProductShowcase />
    </section>
  );
}

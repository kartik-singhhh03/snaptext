import { Reveal } from '@/components/Reveal';
import { WaitlistCta } from '@/components/CtaButton';
import { TallyEmbed } from '@/components/TallyEmbed';

type WaitlistSectionProps = {
  /** Use a quieter footer placement without duplicating the form. */
  compact?: boolean;
};

export function WaitlistSection({ compact = false }: WaitlistSectionProps) {
  if (compact) {
    return (
      <section
        className="section section-tight waitlist-teaser"
        aria-labelledby="waitlist-teaser-title"
      >
        <div className="wrap">
          <Reveal className="section-head">
            <p className="section-kicker">Launch list</p>
            <h2 id="waitlist-teaser-title" className="section-title">
              Ready when SnapText launches?{' '}
              <span className="serif-accent">Join the list.</span>
            </h2>
            <p className="section-sub">
              Get early access news for SnapText PDF, text and image workspaces
              on Android.
            </p>
            <div className="cta-row pricing-actions">
              <WaitlistCta className="btn btn-primary" ctaLocation="waitlist_teaser" />
            </div>
          </Reveal>
        </div>
      </section>
    );
  }

  return (
    <section
      className="section waitlist-section"
      id="waitlist"
      aria-labelledby="waitlist-title"
    >
      <div className="waitlist-glow" aria-hidden="true" />
      <div className="wrap">
        <Reveal className="section-head">
          <p className="section-kicker">Free launch waitlist</p>
          <h2 id="waitlist-title" className="section-title">
            Get ready for a better way to handle documents.{' '}
            <span className="serif-accent">Be first in line.</span>
          </h2>
          <p className="section-sub">
            Join the SnapText launch list for updates on the offline-first
            document workspace — PDF, text and image tools in one Android app.
          </p>
        </Reveal>

        <Reveal delayMs={100}>
          <div className="waitlist-card">
            <p className="waitlist-card-label">Join the waitlist</p>
            <TallyEmbed />
            <p className="waitlist-footnote">
              Submissions are handled by Tally. By joining, you consent to
              receive SnapText launch announcements and product updates. You can
              ask to be removed anytime — see our{' '}
              <a href="/privacy/">Privacy Policy</a>.
            </p>
          </div>
        </Reveal>
      </div>
    </section>
  );
}

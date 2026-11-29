'use client';

import { closedTestingUrl, playStoreUrl } from '@/lib/site';
import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import {
  trackPlayStoreCtaClick,
  trackPricingCtaClick,
  trackWaitlistCtaClick,
} from '@/lib/analytics/events';

type PlayCtaProps = {
  className?: string;
  comingSoonLabel?: string;
  liveLabel?: string;
  ctaLocation?: string;
  secondaryEvent?: 'pricing_cta_click';
};

/**
 * Primary store CTA.
 * - Uses NEXT_PUBLIC_PLAY_STORE_URL when the public listing is live.
 * - Falls back to NEXT_PUBLIC_CLOSED_TESTING_URL for beta opt-in.
 * - Otherwise renders a truthful disabled “Coming soon” control.
 */
export function PlayCta({
  className = 'btn btn-primary',
  comingSoonLabel = 'Coming soon on Google Play',
  liveLabel = 'Get it on Google Play',
  ctaLocation = 'unknown',
  secondaryEvent,
}: PlayCtaProps) {
  if (playStoreUrl) {
    return (
      <a
        className={className}
        href={playStoreUrl}
        rel="noopener noreferrer"
        onClick={() => {
          trackPlayStoreCtaClick({
            ctaLocation,
            destination: playStoreUrl,
          });
          if (secondaryEvent === 'pricing_cta_click') {
            trackPricingCtaClick({
              ctaLocation,
              destination: playStoreUrl,
            });
          }
        }}
      >
        {liveLabel}
      </a>
    );
  }

  if (closedTestingUrl) {
    return (
      <a className={className} href={closedTestingUrl} rel="noopener noreferrer">
        Join closed testing
      </a>
    );
  }

  return (
    <span className={`${className} is-disabled`} aria-disabled="true">
      {comingSoonLabel}
    </span>
  );
}

/** Navbar / mobile primary CTA — join the launch waitlist until Play is live. */
export function NavCta({
  className = 'btn btn-primary',
  ctaLocation = 'nav',
}: {
  className?: string;
  ctaLocation?: string;
}) {
  if (playStoreUrl) {
    return (
      <a
        className={className}
        href={playStoreUrl}
        rel="noopener noreferrer"
        onClick={() =>
          trackPlayStoreCtaClick({
            ctaLocation,
            destination: playStoreUrl,
          })
        }
      >
        Get SnapText
      </a>
    );
  }

  return (
    <AnalyticsLink
      className={className}
      href="/#waitlist"
      eventName="waitlist_cta_click"
      ctaLocation={ctaLocation}
    >
      Join waitlist
    </AnalyticsLink>
  );
}

export function WaitlistCta({
  className = 'btn btn-primary',
  label = 'Join the waitlist',
  ctaLocation = 'unknown',
  secondaryEvent,
}: {
  className?: string;
  label?: string;
  ctaLocation?: string;
  secondaryEvent?: 'pricing_cta_click';
}) {
  return (
    <a
      className={className}
      href="/#waitlist"
      onClick={() => {
        trackWaitlistCtaClick({
          ctaLocation,
          destination: '/#waitlist',
        });
        if (secondaryEvent === 'pricing_cta_click') {
          trackPricingCtaClick({
            ctaLocation,
            destination: '/#waitlist',
          });
        }
      }}
    >
      {label}
    </a>
  );
}

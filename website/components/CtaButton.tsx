'use client';

import { closedTestingUrl, playStoreUrl } from '@/lib/site';
import { releaseStatus } from '@/lib/releaseStatus';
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
 * - Uses NEXT_PUBLIC_PLAY_STORE_URL only when public production availability is confirmed.
 * - Falls back to NEXT_PUBLIC_CLOSED_TESTING_URL for a real tester opt-in link.
 * - Otherwise keeps a truthful waitlist / closed-testing message.
 */
export function PlayCta({
  className = 'btn btn-primary',
  comingSoonLabel = releaseStatus.closedTestingPublished
    ? 'Closed testing on Google Play'
    : 'Coming soon on Google Play',
  liveLabel = 'Get it on Google Play',
  ctaLocation = 'unknown',
  secondaryEvent,
}: PlayCtaProps) {
  if (releaseStatus.publicPlayListingLive && playStoreUrl) {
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
      <a
        className={className}
        href={closedTestingUrl}
        target="_blank"
        rel="noopener noreferrer"
        onClick={() => {
          if (secondaryEvent === 'pricing_cta_click') {
            trackPricingCtaClick({
              ctaLocation,
              destination: closedTestingUrl,
            });
          }
        }}
      >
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

/** Navbar / mobile primary CTA — join the launch waitlist until public Play is live. */
export function NavCta({
  className = 'btn btn-primary',
  ctaLocation = 'nav',
}: {
  className?: string;
  ctaLocation?: string;
}) {
  if (releaseStatus.publicPlayListingLive && playStoreUrl) {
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

  if (closedTestingUrl) {
    return (
      <a
        className={className}
        href={closedTestingUrl}
        target="_blank"
        rel="noopener noreferrer"
      >
        Join closed testing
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

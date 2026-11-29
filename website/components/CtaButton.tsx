'use client';

import { playStoreUrl } from '@/lib/site';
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
 * Public store CTA.
 * - Uses the Play Store URL only when public production availability is confirmed.
 * - Otherwise stays waitlist-first. Closed-testing opt-in is not exposed as a
 *   public marketing invitation on the website.
 */
export function PlayCta({
  className = 'btn btn-primary',
  comingSoonLabel = 'Coming soon on Google Play',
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

  return (
    <span className={`${className} is-disabled`} aria-disabled="true">
      {comingSoonLabel}
    </span>
  );
}

/** Navbar / mobile primary CTA — waitlist until public Play is live. */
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

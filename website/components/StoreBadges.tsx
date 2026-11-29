'use client';

import Image from 'next/image';
import {
  officialPlayListingUrl,
  playStoreUrl,
  productHunt,
} from '@/lib/site';
import { releaseStatus } from '@/lib/releaseStatus';
import { trackPlayStoreCtaClick } from '@/lib/analytics/events';

type StoreBadgesProps = {
  className?: string;
  ctaLocation?: string;
  showPlay?: boolean;
  showProductHunt?: boolean;
};

function ProductHuntBadge() {
  const mark = (
    <span className="ph-badge">
      <span className="ph-badge-mark" aria-hidden="true">
        <svg viewBox="0 0 40 40" width="18" height="18" role="img">
          <circle cx="20" cy="20" r="20" fill="#DA552F" />
          <path
            fill="#fff"
            d="M22.7 17.5H18.5v5h4.2c1.4 0 2.5-1.1 2.5-2.5s-1.1-2.5-2.5-2.5zm0-3.5c3.3 0 6 2.7 6 6s-2.7 6-6 6H15V10h7.7z"
          />
        </svg>
      </span>
      <span className="ph-badge-copy">
        <span className="ph-badge-kicker">Coming soon on</span>
        <span className="ph-badge-name">Product Hunt</span>
      </span>
    </span>
  );

  if (productHunt.url) {
    return (
      <a
        className="store-badge-link"
        href={productHunt.url}
        target="_blank"
        rel="noopener noreferrer"
        aria-label={productHunt.label}
      >
        {mark}
      </a>
    );
  }

  return (
    <span className="store-badge-static" aria-label={productHunt.label}>
      {mark}
    </span>
  );
}

/**
 * Official Google Play badge (only when public production is live)
 * plus Product Hunt coming-soon mark.
 * Closed-testing opt-in is intentionally not exposed here.
 */
export function StoreBadges({
  className = '',
  ctaLocation = 'store_badges',
  showPlay = true,
  showProductHunt = true,
}: StoreBadgesProps) {
  const publicLive = releaseStatus.publicPlayListingLive && playStoreUrl;

  return (
    <div className={`store-badges ${className}`.trim()}>
      {showPlay && publicLive ? (
        <a
          className="play-badge-link"
          href={playStoreUrl}
          target="_blank"
          rel="noopener noreferrer"
          onClick={() =>
            trackPlayStoreCtaClick({
              ctaLocation,
              destination: playStoreUrl,
            })
          }
        >
          <Image
            src="/brand/badges/google-play-badge.png"
            alt="Get it on Google Play"
            width={155}
            height={60}
            className="play-badge-img"
          />
        </a>
      ) : null}

      {showPlay && !publicLive ? (
        <span className="store-coming-soon" aria-label="Coming soon on Google Play">
          <Image
            src="/brand/badges/google-play-badge.png"
            alt=""
            width={110}
            height={42}
            className="play-badge-img play-badge-img-inline"
            aria-hidden="true"
          />
          <span>Coming soon</span>
        </span>
      ) : null}

      {showProductHunt ? <ProductHuntBadge /> : null}

      {showPlay && publicLive ? (
        <span className="sr-only">Listing: {officialPlayListingUrl}</span>
      ) : null}
    </div>
  );
}

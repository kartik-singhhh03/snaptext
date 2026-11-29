'use client';

import Link from 'next/link';
import type { CSSProperties, ReactNode } from 'react';
import type { AnalyticsEventName } from '@/lib/analytics/events';
import {
  trackAdvertiseCtaClick,
  trackContactClick,
  trackFeaturePageCtaClick,
  trackFeatureGuideClick,
  trackPlayStoreCtaClick,
  trackPricingCtaClick,
  trackWaitlistCtaClick,
  trackWorkspaceCtaClick,
} from '@/lib/analytics/events';

type AnalyticsLinkProps = {
  href: string;
  children: ReactNode;
  className?: string;
  rel?: string;
  target?: string;
  style?: CSSProperties;
  eventName?: AnalyticsEventName;
  ctaLocation?: string;
  featureName?: string;
};

function fireEvent({
  eventName,
  href,
  ctaLocation,
  featureName,
}: Pick<AnalyticsLinkProps, 'eventName' | 'href' | 'ctaLocation' | 'featureName'>) {
  if (!eventName) return;

  switch (eventName) {
    case 'waitlist_cta_click':
      trackWaitlistCtaClick({ ctaLocation: ctaLocation || 'unknown', destination: href });
      break;
    case 'play_store_cta_click':
      trackPlayStoreCtaClick({ ctaLocation: ctaLocation || 'unknown', destination: href });
      break;
    case 'pricing_cta_click':
      trackPricingCtaClick({ ctaLocation: ctaLocation || 'unknown', destination: href });
      break;
    case 'advertise_cta_click':
      trackAdvertiseCtaClick({ ctaLocation: ctaLocation || 'unknown', destination: href });
      break;
    case 'contact_click':
      trackContactClick({ ctaLocation: ctaLocation || 'unknown', destination: href });
      break;
    case 'feature_guide_click':
      trackFeatureGuideClick({
        ctaLocation: ctaLocation || 'unknown',
        featureName: featureName || 'unknown',
        destination: href,
      });
      break;
    case 'workspace_cta_click':
      trackWorkspaceCtaClick({
        ctaLocation: ctaLocation || 'unknown',
        workspaceName: featureName || 'unknown',
        destination: href,
      });
      break;
    case 'feature_page_cta_click':
      trackFeaturePageCtaClick({
        ctaLocation: ctaLocation || 'unknown',
        featureName: featureName || 'unknown',
        destination: href,
      });
      break;
    default:
      break;
  }
}

export function AnalyticsLink(props: AnalyticsLinkProps) {
  const {
    href,
    children,
    className,
    rel,
    target,
    style,
    eventName,
    ctaLocation,
    featureName,
  } =
    props;

  const onClick = () => fireEvent({ eventName, href, ctaLocation, featureName });
  const external =
    href.startsWith('http://') ||
    href.startsWith('https://') ||
    href.startsWith('mailto:');

  if (external) {
    return (
      <a
        className={className}
        href={href}
        rel={rel}
        target={target}
        style={style}
        onClick={onClick}
      >
        {children}
      </a>
    );
  }

  return (
    <Link className={className} href={href} style={style} onClick={onClick}>
      {children}
    </Link>
  );
}

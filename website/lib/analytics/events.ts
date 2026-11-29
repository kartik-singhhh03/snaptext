import { trackEvent } from '@/lib/analytics/gtag';

export type AnalyticsEventName =
  | 'waitlist_cta_click'
  | 'waitlist_form_start'
  | 'waitlist_signup'
  | 'play_store_cta_click'
  | 'pricing_cta_click'
  | 'advertise_cta_click'
  | 'contact_click'
  | 'feature_guide_click'
  | 'workspace_section_view'
  | 'guide_scroll_depth'
  | 'workspace_cta_click'
  | 'feature_page_cta_click';

type EventParams = Record<string, string | number | boolean | undefined>;

function safeValue(value: string | undefined): string | undefined {
  if (!value) return undefined;
  return value.trim().slice(0, 100);
}

function sanitizeDestination(destination: string | undefined): string | undefined {
  if (!destination) return undefined;

  try {
    if (destination.startsWith('mailto:')) {
      return 'mailto:support';
    }

    const parsed = new URL(destination, 'https://snaptext-xi.vercel.app');
    if (parsed.origin === 'https://snaptext-xi.vercel.app') {
      return `${parsed.pathname}${parsed.hash}`;
    }
    return `${parsed.origin}${parsed.pathname}`;
  } catch {
    return safeValue(destination);
  }
}

function emit(name: AnalyticsEventName, params: EventParams) {
  trackEvent(name, params);
}

export function trackWaitlistCtaClick(params: {
  ctaLocation: string;
  destination?: string;
}) {
  emit('waitlist_cta_click', {
    cta_location: safeValue(params.ctaLocation),
    destination: sanitizeDestination(params.destination),
  });
}

export function trackWaitlistFormStart(params: {
  formId: string;
  ctaLocation?: string;
}) {
  emit('waitlist_form_start', {
    form_id: safeValue(params.formId),
    cta_location: safeValue(params.ctaLocation),
  });
}

export function trackWaitlistSignup(params: {
  formId: string;
  submissionId: string;
}) {
  emit('waitlist_signup', {
    form_id: safeValue(params.formId),
    submission_id: safeValue(params.submissionId),
  });
}

export function trackPlayStoreCtaClick(params: {
  ctaLocation: string;
  destination: string;
}) {
  emit('play_store_cta_click', {
    cta_location: safeValue(params.ctaLocation),
    destination: sanitizeDestination(params.destination),
  });
}

export function trackPricingCtaClick(params: {
  ctaLocation: string;
  destination?: string;
}) {
  emit('pricing_cta_click', {
    cta_location: safeValue(params.ctaLocation),
    destination: sanitizeDestination(params.destination),
  });
}

export function trackAdvertiseCtaClick(params: {
  ctaLocation: string;
  destination?: string;
}) {
  emit('advertise_cta_click', {
    cta_location: safeValue(params.ctaLocation),
    destination: sanitizeDestination(params.destination),
  });
}

export function trackContactClick(params: {
  ctaLocation: string;
  destination?: string;
}) {
  emit('contact_click', {
    cta_location: safeValue(params.ctaLocation),
    destination: sanitizeDestination(params.destination),
  });
}

export function trackFeatureGuideClick(params: {
  ctaLocation: string;
  featureName: string;
  destination: string;
}) {
  emit('feature_guide_click', {
    cta_location: safeValue(params.ctaLocation),
    feature_name: safeValue(params.featureName),
    destination: sanitizeDestination(params.destination),
  });
}

export function trackWorkspaceSectionView(params: {
  pageSection: string;
  featureName: string;
}) {
  emit('workspace_section_view', {
    page_section: safeValue(params.pageSection),
    feature_name: safeValue(params.featureName),
  });
}

export function trackGuideScrollDepth(params: {
  guideName: string;
  scrollDepth: number;
}) {
  emit('guide_scroll_depth', {
    guide_name: safeValue(params.guideName),
    scroll_depth: params.scrollDepth,
  });
}

export function trackWorkspaceCtaClick(params: {
  ctaLocation: string;
  workspaceName: string;
  destination: string;
}) {
  emit('workspace_cta_click', {
    cta_location: safeValue(params.ctaLocation),
    workspace_name: safeValue(params.workspaceName),
    destination: sanitizeDestination(params.destination),
  });
}

export function trackFeaturePageCtaClick(params: {
  ctaLocation: string;
  featureName: string;
  destination: string;
}) {
  emit('feature_page_cta_click', {
    cta_location: safeValue(params.ctaLocation),
    feature_name: safeValue(params.featureName),
    destination: sanitizeDestination(params.destination),
  });
}

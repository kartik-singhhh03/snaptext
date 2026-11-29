export const ANALYTICS_STORAGE_KEY = 'snaptext.analytics.consent.v1';
export const OPEN_PREFERENCES_EVENT = 'snaptext:open-analytics-preferences';
export const CONSENT_CHANGE_EVENT = 'snaptext:analytics-consent-change';

export type AnalyticsConsentState = 'granted' | 'denied' | 'unset';

declare global {
  interface Window {
    dataLayer?: unknown[];
    gtag?: (...args: unknown[]) => void;
    __snaptextGaConfigured?: boolean;
    __snaptextGaMeasurementId?: string;
  }
}

const GA_PATTERN = /^G-[A-Z0-9]{6,}$/i;
const FALLBACK_PRODUCTION_HOST = 'snaptext-xi.vercel.app';

export function getMeasurementId(): string | null {
  const value = process.env.NEXT_PUBLIC_GA_MEASUREMENT_ID?.trim() || '';
  return GA_PATTERN.test(value) ? value : null;
}

export function getApprovedHostnames(): string[] {
  const hosts = new Set<string>([FALLBACK_PRODUCTION_HOST]);
  const siteUrl = process.env.NEXT_PUBLIC_SITE_URL?.trim();

  if (siteUrl) {
    try {
      hosts.add(new URL(siteUrl).hostname.toLowerCase());
    } catch {
      // Ignore invalid preview values and keep analytics disabled there.
    }
  }

  return [...hosts];
}

export function isApprovedHostname(hostname: string): boolean {
  if (!hostname) return false;
  const normalized = hostname.toLowerCase();
  if (
    normalized === 'localhost' ||
    normalized === '127.0.0.1' ||
    normalized.endsWith('.vercel.app') && normalized !== FALLBACK_PRODUCTION_HOST
  ) {
    return false;
  }

  return getApprovedHostnames().includes(normalized);
}

export function canUseAnalyticsOnCurrentHost(): boolean {
  if (typeof window === 'undefined') return false;
  return isApprovedHostname(window.location.hostname);
}

export function isAnalyticsRuntimeEnabled(): boolean {
  return Boolean(getMeasurementId() && canUseAnalyticsOnCurrentHost());
}

export function sanitizePath(pathname: string, hash = ''): string {
  const cleanPath = pathname.startsWith('/') ? pathname : `/${pathname}`;
  const safeHash = hash && hash.startsWith('#') ? hash : '';
  return `${cleanPath}${safeHash}`;
}

export function getPageLocation(path: string): string {
  if (typeof window === 'undefined') return path;
  return `${window.location.origin}${path}`;
}

export function readStoredConsent(): AnalyticsConsentState {
  if (typeof window === 'undefined') return 'unset';
  const value = window.localStorage.getItem(ANALYTICS_STORAGE_KEY);
  if (value === 'granted' || value === 'denied') return value;
  return 'unset';
}

export function persistConsent(state: Exclude<AnalyticsConsentState, 'unset'>) {
  if (typeof window === 'undefined') return;
  window.localStorage.setItem(ANALYTICS_STORAGE_KEY, state);
  window.dispatchEvent(
    new CustomEvent(CONSENT_CHANGE_EVENT, {
      detail: { state },
    }),
  );
}

export function initDataLayer() {
  if (typeof window === 'undefined') return;
  window.dataLayer = window.dataLayer || [];
  window.gtag =
    window.gtag ||
    function gtag(...args: unknown[]) {
      window.dataLayer?.push(args);
    };
}

export function setDefaultConsent() {
  if (typeof window === 'undefined') return;
  initDataLayer();
  window.gtag?.('consent', 'default', {
    analytics_storage: 'denied',
    ad_storage: 'denied',
    ad_user_data: 'denied',
    ad_personalization: 'denied',
    wait_for_update: 500,
  });
}

export function updateConsent(state: Exclude<AnalyticsConsentState, 'unset'>) {
  if (typeof window === 'undefined') return;
  initDataLayer();
  const granted = state === 'granted';
  window.gtag?.('consent', 'update', {
    analytics_storage: granted ? 'granted' : 'denied',
    ad_storage: 'denied',
    ad_user_data: 'denied',
    ad_personalization: 'denied',
  });
}

export function configureAnalytics() {
  if (typeof window === 'undefined') return;
  const measurementId = getMeasurementId();
  if (!measurementId || !canUseAnalyticsOnCurrentHost()) return;
  if (window.__snaptextGaConfigured) return;

  initDataLayer();
  window.gtag?.('js', new Date());
  window.gtag?.('config', measurementId, {
    send_page_view: false,
    anonymize_ip: true,
    allow_google_signals: false,
    allow_ad_personalization_signals: false,
  });
  window.__snaptextGaConfigured = true;
  window.__snaptextGaMeasurementId = measurementId;
}

export function trackPageView(path: string) {
  if (!isAnalyticsRuntimeEnabled()) return;
  configureAnalytics();

  const sanitizedPath = sanitizePath(path);
  window.gtag?.('event', 'page_view', {
    page_title: document.title,
    page_path: sanitizedPath,
    page_location: getPageLocation(sanitizedPath),
  });
}

export function trackEvent(
  name: string,
  params: Record<string, string | number | boolean | undefined> = {},
) {
  if (!isAnalyticsRuntimeEnabled()) return;
  configureAnalytics();

  const cleaned = Object.fromEntries(
    Object.entries(params).filter(([, value]) => value !== undefined),
  );
  window.gtag?.('event', name, cleaned);
}

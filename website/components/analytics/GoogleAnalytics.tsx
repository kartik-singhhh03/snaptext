'use client';

import Script from 'next/script';
import { usePathname, useSearchParams } from 'next/navigation';
import { useEffect, useMemo, useRef, useState } from 'react';
import {
  CONSENT_CHANGE_EVENT,
  configureAnalytics,
  getMeasurementId,
  initDataLayer,
  isAnalyticsRuntimeEnabled,
  readStoredConsent,
  setDefaultConsent,
  trackPageView,
  updateConsent,
} from '@/lib/analytics/gtag';
import { trackWorkspaceSectionView } from '@/lib/analytics/events';

const workspaceTargets = [
  {
    selector: '#pdf-workspace',
    pageSection: 'pdf_workspace',
    featureName: 'pdf_tools',
  },
  {
    selector: '#text-workspace',
    pageSection: 'text_workspace',
    featureName: 'text_tools',
  },
  {
    selector: '#image-workspace',
    pageSection: 'image_workspace',
    featureName: 'image_tools',
  },
] as const;

export function GoogleAnalytics() {
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const measurementId = useMemo(() => getMeasurementId(), []);
  const [consent, setConsent] = useState(readStoredConsent);
  const lastTrackedPath = useRef<string | null>(null);
  const viewedSections = useRef(new Set<string>());

  useEffect(() => {
    initDataLayer();
    setDefaultConsent();

    const handleConsent = (event: Event) => {
      const detail = (event as CustomEvent<{ state?: 'granted' | 'denied' }>).detail;
      if (detail?.state) {
        setConsent(detail.state);
      } else {
        setConsent(readStoredConsent());
      }
    };

    window.addEventListener(CONSENT_CHANGE_EVENT, handleConsent);
    window.addEventListener('storage', handleConsent);
    return () => {
      window.removeEventListener(CONSENT_CHANGE_EVENT, handleConsent);
      window.removeEventListener('storage', handleConsent);
    };
  }, []);

  useEffect(() => {
    if (consent !== 'granted') {
      if (consent === 'denied') updateConsent('denied');
      return;
    }
    if (!measurementId || !isAnalyticsRuntimeEnabled()) return;

    updateConsent('granted');
    configureAnalytics();
  }, [consent, measurementId]);

  useEffect(() => {
    if (consent !== 'granted' || !measurementId || !isAnalyticsRuntimeEnabled()) return;

    const query = searchParams?.toString();
    const path = pathname || '/';
    const routeKey = query ? `${path}?${query}` : path;
    if (lastTrackedPath.current === routeKey) return;
    lastTrackedPath.current = routeKey;
    trackPageView(path);
  }, [consent, measurementId, pathname, searchParams]);

  useEffect(() => {
    if (
      consent !== 'granted' ||
      !measurementId ||
      !isAnalyticsRuntimeEnabled() ||
      pathname !== '/'
    ) {
      return;
    }

    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (!entry.isIntersecting) continue;

          const target = workspaceTargets.find(
            (item) => item.selector === `#${entry.target.id}`,
          );
          if (!target) continue;
          if (viewedSections.current.has(target.pageSection)) continue;

          viewedSections.current.add(target.pageSection);
          trackWorkspaceSectionView(target);
        }
      },
      { threshold: 0.45 },
    );

    const elements = workspaceTargets
      .map((item) => document.querySelector<HTMLElement>(item.selector))
      .filter(Boolean) as HTMLElement[];

    elements.forEach((element) => observer.observe(element));
    return () => observer.disconnect();
  }, [consent, measurementId, pathname]);

  if (!measurementId) return null;

  return consent === 'granted' && isAnalyticsRuntimeEnabled() ? (
    <>
      <Script
        id="snaptext-ga-src"
        src={`https://www.googletagmanager.com/gtag/js?id=${measurementId}`}
        strategy="afterInteractive"
      />
      <Script id="snaptext-ga-config" strategy="afterInteractive">
        {`
          window.dataLayer = window.dataLayer || [];
          window.gtag = window.gtag || function(){dataLayer.push(arguments);}
          window.gtag('consent', 'update', {
            analytics_storage: 'granted',
            ad_storage: 'denied',
            ad_user_data: 'denied',
            ad_personalization: 'denied'
          });
          if (!window.__snaptextGaConfigured) {
            window.gtag('js', new Date());
            window.gtag('config', '${measurementId}', {
              send_page_view: false,
              anonymize_ip: true,
              allow_google_signals: false,
              allow_ad_personalization_signals: false
            });
            window.__snaptextGaConfigured = true;
            window.__snaptextGaMeasurementId = '${measurementId}';
          }
        `}
      </Script>
    </>
  ) : null;
}

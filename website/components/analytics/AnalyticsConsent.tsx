'use client';

import { useEffect, useState } from 'react';
import {
  canUseAnalyticsOnCurrentHost,
  CONSENT_CHANGE_EVENT,
  OPEN_PREFERENCES_EVENT,
  type AnalyticsConsentState,
  getMeasurementId,
  persistConsent,
  readStoredConsent,
  updateConsent,
} from '@/lib/analytics/gtag';

function applyConsent(state: Exclude<AnalyticsConsentState, 'unset'>) {
  persistConsent(state);
  updateConsent(state);
}

export function AnalyticsConsent() {
  const [consent, setConsent] = useState<AnalyticsConsentState>('unset');
  const [enabled, setEnabled] = useState(false);
  const [manageOpen, setManageOpen] = useState(false);

  useEffect(() => {
    setEnabled(Boolean(getMeasurementId()) && canUseAnalyticsOnCurrentHost());
    setConsent(readStoredConsent());

    const handleOpen = () => setManageOpen(true);
    const handleConsent = (event: Event) => {
      const detail = (event as CustomEvent<{ state?: AnalyticsConsentState }>).detail;
      setConsent(detail?.state || readStoredConsent());
    };

    window.addEventListener(OPEN_PREFERENCES_EVENT, handleOpen);
    window.addEventListener(CONSENT_CHANGE_EVENT, handleConsent);
    window.addEventListener('storage', handleConsent);
    return () => {
      window.removeEventListener(OPEN_PREFERENCES_EVENT, handleOpen);
      window.removeEventListener(CONSENT_CHANGE_EVENT, handleConsent);
      window.removeEventListener('storage', handleConsent);
    };
  }, []);

  const accept = () => {
    applyConsent('granted');
    setConsent('granted');
    setManageOpen(false);
  };

  const reject = () => {
    applyConsent('denied');
    setConsent('denied');
    setManageOpen(false);
  };

  const showBanner = consent === 'unset';
  const showPanel = manageOpen || showBanner;

  if (!enabled || !showPanel) return null;

  return (
    <div className="analytics-consent-shell" role="region" aria-label="Analytics preferences">
      <div className="analytics-consent-card">
        <p className="analytics-consent-eyebrow">Privacy choices</p>
        <h2 className="analytics-consent-title">Help us understand website traffic</h2>
        <p className="analytics-consent-copy">
          SnapText uses Google Analytics 4 only after consent to measure website
          traffic, acquisition, engagement, and waitlist interest. We do not
          intentionally send waitlist emails or form answers as analytics event
          parameters.
        </p>

        <div className="analytics-consent-actions">
          <button type="button" className="btn btn-primary" onClick={accept}>
            Accept analytics
          </button>
          <button type="button" className="btn btn-ghost" onClick={reject}>
            Reject analytics
          </button>
          {!showBanner ? (
            <button
              type="button"
              className="btn btn-link"
              onClick={() => setManageOpen(false)}
            >
              Close
            </button>
          ) : null}
        </div>

        <div className="analytics-consent-manage">
          <span>
            Current setting:{' '}
            <strong>{consent === 'granted' ? 'Accepted' : 'Not accepted'}</strong>
          </span>
          {consent === 'granted' ? (
            <button type="button" className="btn btn-link" onClick={reject}>
              Withdraw consent
            </button>
          ) : null}
        </div>
      </div>
    </div>
  );
}

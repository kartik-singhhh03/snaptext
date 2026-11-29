'use client';

import { useEffect, useState } from 'react';
import {
  canUseAnalyticsOnCurrentHost,
  getMeasurementId,
} from '@/lib/analytics/gtag';
import { OPEN_PREFERENCES_EVENT } from '@/lib/analytics/gtag';

type AnalyticsPreferencesButtonProps = {
  className?: string;
  label?: string;
};

export function AnalyticsPreferencesButton({
  className,
  label = 'Analytics preferences',
}: AnalyticsPreferencesButtonProps) {
  const [enabled, setEnabled] = useState(false);

  useEffect(() => {
    setEnabled(Boolean(getMeasurementId()) && canUseAnalyticsOnCurrentHost());
  }, []);

  if (!enabled) return null;

  return (
    <button
      type="button"
      className={className}
      onClick={() => window.dispatchEvent(new Event(OPEN_PREFERENCES_EVENT))}
    >
      {label}
    </button>
  );
}

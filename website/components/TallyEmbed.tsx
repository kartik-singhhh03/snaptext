'use client';

import Script from 'next/script';
import { useCallback, useEffect, useRef } from 'react';
import {
  trackWaitlistFormStart,
  trackWaitlistSignup,
} from '@/lib/analytics/events';

declare global {
  interface Window {
    Tally?: {
      loadEmbeds: () => void;
    };
  }
}

const TALLY_SCRIPT = 'https://tally.so/widgets/embed.js';
const TALLY_EMBED_SRC =
  'https://tally.so/embed/GelQo2?alignLeft=1&hideTitle=1&transparentBackground=1&dynamicHeight=1';

function activateEmbeds() {
  if (typeof window === 'undefined') return;
  if (window.Tally) {
    window.Tally.loadEmbeds();
    return;
  }
  document
    .querySelectorAll<HTMLIFrameElement>('iframe[data-tally-src]:not([src])')
    .forEach((frame) => {
      frame.src = frame.dataset.tallySrc || '';
    });
}

/** Official Tally waitlist embed (form GelQo2). */
export function TallyEmbed() {
  const frameRef = useRef<HTMLIFrameElement | null>(null);
  const startedRef = useRef(false);
  const submittedIdsRef = useRef(new Set<string>());

  const onLoad = useCallback(() => {
    activateEmbeds();
  }, []);

  useEffect(() => {
    activateEmbeds();
  }, []);

  useEffect(() => {
    const onMessage = (event: MessageEvent) => {
      if (event.origin !== 'https://tally.so') return;
      if (event.source !== frameRef.current?.contentWindow) return;
      if (typeof event.data !== 'string' || !event.data.includes('Tally.')) return;

      try {
        const parsed = JSON.parse(event.data) as {
          eventName?: string;
          payload?: { formId?: string; id?: string };
        };
        const eventName =
          parsed.eventName ||
          (event.data.includes('Tally.FormSubmitted')
            ? 'Tally.FormSubmitted'
            : event.data.includes('Tally.FormPageView')
              ? 'Tally.FormPageView'
              : '');

        if (
          eventName === 'Tally.FormPageView' &&
          !startedRef.current &&
          parsed.payload?.formId
        ) {
          startedRef.current = true;
          trackWaitlistFormStart({
            formId: parsed.payload.formId,
            ctaLocation: 'waitlist_embed',
          });
        }

        if (
          eventName === 'Tally.FormSubmitted' &&
          parsed.payload?.formId &&
          parsed.payload.id &&
          !submittedIdsRef.current.has(parsed.payload.id)
        ) {
          submittedIdsRef.current.add(parsed.payload.id);
          trackWaitlistSignup({
            formId: parsed.payload.formId,
            submissionId: parsed.payload.id,
          });
        }
      } catch {
        // Ignore malformed or unrelated postMessage payloads.
      }
    };

    window.addEventListener('message', onMessage);
    return () => window.removeEventListener('message', onMessage);
  }, []);

  return (
    <div className="tally-shell">
      <iframe
        ref={frameRef}
        data-tally-src={TALLY_EMBED_SRC}
        loading="lazy"
        width="100%"
        height={327}
        frameBorder={0}
        marginHeight={0}
        marginWidth={0}
        title="SnapText launch waitlist"
        className="tally-embed"
      />
      <Script src={TALLY_SCRIPT} strategy="lazyOnload" onLoad={onLoad} />
    </div>
  );
}

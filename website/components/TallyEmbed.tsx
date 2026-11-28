'use client';

import Script from 'next/script';
import { useCallback, useEffect } from 'react';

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
  const onLoad = useCallback(() => {
    activateEmbeds();
  }, []);

  useEffect(() => {
    activateEmbeds();
  }, []);

  return (
    <div className="tally-shell">
      <iframe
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

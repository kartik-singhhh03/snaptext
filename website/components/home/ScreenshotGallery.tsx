'use client';

import Image from 'next/image';
import { useCallback, useEffect, useId, useState } from 'react';
import { appScreenshots } from '@/lib/site';

const items = [
  appScreenshots.homeDashboard,
  appScreenshots.homeWorkspaces,
  appScreenshots.pdfWorkspace,
  appScreenshots.textWorkspace,
  appScreenshots.imageWorkspace,
  appScreenshots.backgroundRemover,
  appScreenshots.homeRecentAd,
] as const;

export function ScreenshotGallery() {
  const [active, setActive] = useState<number | null>(null);
  const titleId = useId();
  const dialogLabel = useId();

  const close = useCallback(() => setActive(null), []);

  useEffect(() => {
    if (active === null) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') close();
      if (e.key === 'ArrowRight') {
        setActive((i) => (i === null ? 0 : (i + 1) % items.length));
      }
      if (e.key === 'ArrowLeft') {
        setActive((i) =>
          i === null ? 0 : (i - 1 + items.length) % items.length,
        );
      }
    };
    window.addEventListener('keydown', onKey);
    const prev = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    return () => {
      window.removeEventListener('keydown', onKey);
      document.body.style.overflow = prev;
    };
  }, [active, close]);

  return (
    <section className="section" aria-labelledby={titleId}>
      <div className="wrap">
        <div className="section-head">
          <p className="section-kicker">Inside the app</p>
          <h2 id={titleId} className="section-title">
            Real screens from SnapText.
          </h2>
          <p className="section-sub">
            Captured on Android — not mockups. Tap a shot to enlarge.
          </p>
        </div>

        <ul className="shot-gallery">
          {items.map((item, index) => (
            <li key={item.src}>
              <button
                type="button"
                className="shot-thumb"
                onClick={() => setActive(index)}
                aria-label={`Enlarge: ${item.alt}`}
              >
                <Image
                  src={item.src}
                  alt={item.alt}
                  width={item.width}
                  height={item.height}
                  sizes="(max-width: 960px) 42vw, 180px"
                  loading="lazy"
                />
              </button>
            </li>
          ))}
        </ul>
      </div>

      {active !== null ? (
        <div
          className="shot-lightbox"
          role="dialog"
          aria-modal="true"
          aria-labelledby={dialogLabel}
          onClick={close}
        >
          <div
            className="shot-lightbox-inner"
            onClick={(e) => e.stopPropagation()}
          >
            <p id={dialogLabel} className="shot-lightbox-caption">
              {items[active].alt}
            </p>
            <Image
              src={items[active].src}
              alt={items[active].alt}
              width={items[active].width}
              height={items[active].height}
              sizes="(max-width: 960px) 92vw, 420px"
              priority
            />
            <div className="shot-lightbox-actions">
              <button
                type="button"
                className="btn btn-ghost"
                onClick={() =>
                  setActive((i) =>
                    i === null ? 0 : (i - 1 + items.length) % items.length,
                  )
                }
              >
                Previous
              </button>
              <button type="button" className="btn btn-primary" onClick={close}>
                Close
              </button>
              <button
                type="button"
                className="btn btn-ghost"
                onClick={() =>
                  setActive((i) => (i === null ? 0 : (i + 1) % items.length))
                }
              >
                Next
              </button>
            </div>
          </div>
        </div>
      ) : null}
    </section>
  );
}

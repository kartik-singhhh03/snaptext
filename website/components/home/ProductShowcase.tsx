'use client';

import Image from 'next/image';
import { useMemo, useState } from 'react';
import { Reveal } from '@/components/Reveal';
import { appScreenshots } from '@/lib/site';

type FocusKey = 'pdf' | 'home' | 'image';

type PhoneProps = {
  src: string;
  alt: string;
  className: string;
  priority?: boolean;
  width: number;
  height: number;
};

function Phone({ src, alt, className, priority = false, width, height }: PhoneProps) {
  return (
    <div className={`phone ${className}`}>
      <div className="phone-screen">
        <Image
          src={src}
          alt={alt}
          width={width}
          height={height}
          priority={priority}
          sizes="(max-width: 960px) 72vw, 280px"
        />
      </div>
    </div>
  );
}

export function ProductShowcase() {
  const { homeDashboard, pdfWorkspace, imageWorkspace, textWorkspace } =
    appScreenshots;
  const [focus, setFocus] = useState<FocusKey>('home');

  const composition = useMemo(() => {
    if (focus === 'pdf') {
      return {
        left: textWorkspace,
        center: pdfWorkspace,
        right: homeDashboard,
      };
    }
    if (focus === 'image') {
      return {
        left: homeDashboard,
        center: imageWorkspace,
        right: pdfWorkspace,
      };
    }
    return {
      left: pdfWorkspace,
      center: homeDashboard,
      right: imageWorkspace,
    };
  }, [focus, homeDashboard, imageWorkspace, pdfWorkspace, textWorkspace]);

  return (
    <div className="showcase glow-region">
      <div className="wrap-wide">
        <div
          className="showcase-tabs"
          role="tablist"
          aria-label="Choose a SnapText workspace preview"
        >
          {(
            [
              { key: 'pdf', label: 'PDF' },
              { key: 'home', label: 'Home' },
              { key: 'image', label: 'Image' },
            ] as const
          ).map((tab) => (
            <button
              key={tab.key}
              type="button"
              role="tab"
              aria-selected={focus === tab.key}
              className={`showcase-tab${focus === tab.key ? ' is-active' : ''}`}
              onClick={() => setFocus(tab.key)}
            >
              {tab.label}
            </button>
          ))}
        </div>

        <Reveal className="showcase-stage" variant="scale" delayMs={120} immediate>
          <Phone
            className="phone-left phone-float-a"
            src={composition.left.src}
            alt={composition.left.alt}
            width={composition.left.width}
            height={composition.left.height}
          />
          <Phone
            className="phone-center phone-float-b"
            src={composition.center.src}
            alt={composition.center.alt}
            width={composition.center.width}
            height={composition.center.height}
            priority
          />
          <Phone
            className="phone-right phone-float-c"
            src={composition.right.src}
            alt={composition.right.alt}
            width={composition.right.width}
            height={composition.right.height}
          />
          <span className="float-label a">Three workspaces</span>
          <span className="float-label b">Real device screenshots</span>
        </Reveal>

        <div className="showcase-mobile-rail" aria-label="SnapText screenshots">
          <Phone
            className="phone-mobile-card"
            src={homeDashboard.src}
            alt={homeDashboard.alt}
            width={homeDashboard.width}
            height={homeDashboard.height}
            priority
          />
          <Phone
            className="phone-mobile-card"
            src={pdfWorkspace.src}
            alt={pdfWorkspace.alt}
            width={pdfWorkspace.width}
            height={pdfWorkspace.height}
          />
          <Phone
            className="phone-mobile-card"
            src={imageWorkspace.src}
            alt={imageWorkspace.alt}
            width={imageWorkspace.width}
            height={imageWorkspace.height}
          />
        </div>
      </div>
    </div>
  );
}

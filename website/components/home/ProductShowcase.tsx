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
  caption?: string;
};

function Phone({
  src,
  alt,
  className,
  priority = false,
  width,
  height,
}: PhoneProps) {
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
        left: { shot: textWorkspace, caption: 'Text Workspace' },
        center: { shot: pdfWorkspace, caption: 'PDF Workspace' },
        right: { shot: homeDashboard, caption: 'Home Dashboard' },
      };
    }
    if (focus === 'image') {
      return {
        left: { shot: homeDashboard, caption: 'Home Dashboard' },
        center: { shot: imageWorkspace, caption: 'Image Workspace' },
        right: { shot: pdfWorkspace, caption: 'PDF Workspace' },
      };
    }
    return {
      left: { shot: pdfWorkspace, caption: 'PDF Workspace' },
      center: { shot: homeDashboard, caption: 'Home Dashboard' },
      right: { shot: imageWorkspace, caption: 'Image Workspace' },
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

        <Reveal className="showcase-stage" delayMs={120} immediate>
          <div className="showcase-phones">
            <Phone
              className="phone-left phone-float-a"
              src={composition.left.shot.src}
              alt={composition.left.shot.alt}
              width={composition.left.shot.width}
              height={composition.left.shot.height}
            />
            <Phone
              className="phone-center phone-float-b"
              src={composition.center.shot.src}
              alt={composition.center.shot.alt}
              width={composition.center.shot.width}
              height={composition.center.shot.height}
              priority
            />
            <Phone
              className="phone-right phone-float-c"
              src={composition.right.shot.src}
              alt={composition.right.shot.alt}
              width={composition.right.shot.width}
              height={composition.right.shot.height}
            />
          </div>
          <div className="showcase-captions" aria-hidden="true">
            <span>{composition.left.caption}</span>
            <span>{composition.center.caption}</span>
            <span>{composition.right.caption}</span>
          </div>
        </Reveal>

        <div className="showcase-mobile-rail" aria-label="SnapText screenshots">
          <figure className="showcase-mobile-item">
            <Phone
              className="phone-mobile-card"
              src={homeDashboard.src}
              alt={homeDashboard.alt}
              width={homeDashboard.width}
              height={homeDashboard.height}
              priority
            />
            <figcaption>Home Dashboard</figcaption>
          </figure>
          <figure className="showcase-mobile-item">
            <Phone
              className="phone-mobile-card"
              src={pdfWorkspace.src}
              alt={pdfWorkspace.alt}
              width={pdfWorkspace.width}
              height={pdfWorkspace.height}
            />
            <figcaption>PDF Workspace</figcaption>
          </figure>
          <figure className="showcase-mobile-item">
            <Phone
              className="phone-mobile-card"
              src={imageWorkspace.src}
              alt={imageWorkspace.alt}
              width={imageWorkspace.width}
              height={imageWorkspace.height}
            />
            <figcaption>Image Workspace</figcaption>
          </figure>
        </div>
      </div>
    </div>
  );
}

import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import Image from 'next/image';
import { Reveal } from '@/components/Reveal';
import { appScreenshots } from '@/lib/site';
import { releaseStatus } from '@/lib/releaseStatus';

type FeatureCard = {
  id: string;
  kicker: string;
  title: string;
  description: string;
  chips: string[];
  note?: string;
  cta: string;
  href: string;
  screenshot: (typeof appScreenshots)[keyof typeof appScreenshots];
  secondaryScreenshot?: (typeof appScreenshots)[keyof typeof appScreenshots];
  tone: 'peach' | 'lavender' | 'blue' | 'warm';
};

const featureCards: FeatureCard[] = [
  {
    id: 'pdf-workspace',
    kicker: 'PDF Workspace',
    title: 'PDFs, ready for the next step.',
    description:
      'Merge, split, organize, compress and protect documents with practical controls and real previews.',
    chips: ['Merge', 'Split', 'Compress', 'Organize', 'Protect'],
    note: 'File-size targets are best-effort. Raster compression may remove searchable text.',
    cta: 'Explore PDF tools',
    href: '/pdf-tools/',
    screenshot: appScreenshots.pdfWorkspace,
    tone: 'peach',
  },
  {
    id: 'text-workspace',
    kicker: 'Text Workspace',
    title: 'Make extracted text actually useful.',
    description:
      'Clean OCR results, find and replace content, format text and turn documents into useful files.',
    chips: ['OCR', 'Clean', 'Format', 'Search', 'Convert'],
    note: 'Handwriting OCR is not perfect. Complex tables and Devanagari PDF shaping have known limits.',
    cta: 'Explore text tools',
    href: '/text-tools/',
    screenshot: appScreenshots.textWorkspace,
    tone: 'lavender',
  },
  {
    id: 'image-workspace',
    kicker: 'Image Workspace',
    title: 'More control over every image.',
    description:
      'Resize, compress, crop, adjust and prepare photographs with flexible image controls.',
    chips: ['Resize', 'Compress', 'Crop', 'Background', 'Passport'],
    note: 'Background Remover is designed for people/selfies — not universal object removal.',
    cta: 'Explore image tools',
    href: '/image-tools/',
    screenshot: appScreenshots.imageWorkspace,
    secondaryScreenshot: appScreenshots.backgroundRemover,
    tone: 'blue',
  },
];

export function WorkspaceShowcase() {
  return (
    <section className="section glow-region" id="workspaces" aria-labelledby="workspaces-title">
      <div className="wrap">
        <Reveal className="section-head">
          <p className="section-kicker">Product</p>
          <h2 id="workspaces-title" className="section-title">
            Three workspaces.
            <span className="serif-accent"> One phone.</span>
          </h2>
          <p className="section-sub">
            SnapText is built as connected PDF, Text and Image workspaces —
            not a pile of disconnected utilities.
          </p>
          {releaseStatus.workspacesAvailability === 'upcoming' ? (
            <p className="release-pill">{releaseStatus.upcomingLabel}</p>
          ) : null}
        </Reveal>

        <div className="editorial-stack">
          {featureCards.map((card, index) => (
            <Reveal
              key={card.id}
              className={`editorial-card tone-${card.tone}${index % 2 === 1 ? ' is-flip' : ''}`}
            >
              <article id={card.id} className="editorial-copy">
                <p className="section-kicker">{card.kicker}</p>
                <h3 className="editorial-title">{card.title}</h3>
                <p className="editorial-lead">{card.description}</p>
                <div className="editorial-chips" aria-label={`${card.kicker} tools`}>
                  {card.chips.map((chip) => (
                    <span key={chip} className="editorial-chip">
                      {chip}
                    </span>
                  ))}
                </div>
                {card.note ? <p className="workspace-note">{card.note}</p> : null}
                <AnalyticsLink
                  className="btn btn-ghost"
                  href={card.href}
                  eventName="workspace_cta_click"
                  ctaLocation="home_workspace_showcase"
                  featureName={card.kicker.toLowerCase().replace(/\s+/g, '_')}
                >
                  {card.cta}
                </AnalyticsLink>
              </article>

              <div className="editorial-visual">
                <div className="editorial-phone">
                  <div className="phone phone-solo">
                    <div className="phone-screen">
                      <Image
                        src={card.screenshot.src}
                        alt={card.screenshot.alt}
                        width={card.screenshot.width}
                        height={card.screenshot.height}
                        sizes="(max-width: 960px) 70vw, 300px"
                        loading="lazy"
                      />
                    </div>
                  </div>
                </div>
                {card.secondaryScreenshot ? (
                  <div className="editorial-secondary">
                    <Image
                      src={card.secondaryScreenshot.src}
                      alt={card.secondaryScreenshot.alt}
                      width={card.secondaryScreenshot.width}
                      height={card.secondaryScreenshot.height}
                      sizes="(max-width: 960px) 40vw, 180px"
                      loading="lazy"
                    />
                    <span className="editorial-float">Brush refine</span>
                  </div>
                ) : (
                  <div className="editorial-meta" aria-hidden="true">
                    {card.chips.slice(0, 3).map((chip) => (
                      <span key={chip}>{chip}</span>
                    ))}
                  </div>
                )}
              </div>
            </Reveal>
          ))}
        </div>
      </div>
    </section>
  );
}

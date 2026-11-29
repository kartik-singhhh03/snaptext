import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import Image from 'next/image';
import { Reveal } from '@/components/Reveal';
import { appScreenshots } from '@/lib/site';
import { releaseStatus } from '@/lib/releaseStatus';

type Workspace = {
  id: string;
  kicker: string;
  title: string;
  description: string;
  bullets: string[];
  note?: string;
  cta: string;
  href: string;
  screenshot: (typeof appScreenshots)[keyof typeof appScreenshots];
  reverse?: boolean;
};

const workspaces: Workspace[] = [
  {
    id: 'pdf-workspace',
    kicker: 'PDF Workspace',
    title: 'Everything your PDFs need.',
    description:
      'Merge, split, organize, compress, protect and convert PDF documents using practical controls and real previews.',
    bullets: [
      'Merge, split, organize, rotate and reorder pages',
      'Compression with honest size reporting and DPI/quality controls',
      'PDF ↔ images with paper-size options',
      'AES-256 password protection',
      'Draft previews before you share or Save As',
    ],
    note: 'File-size targets are best-effort. Raster compression may remove searchable text. Annotations and bookmarks may not survive every operation.',
    cta: 'Explore PDF tools',
    href: '/pdf-tools/',
    screenshot: appScreenshots.pdfWorkspace,
  },
  {
    id: 'text-workspace',
    kicker: 'Text Workspace',
    title: 'Make extracted text actually useful.',
    description:
      'Clean OCR results, find and replace text, format documents, inspect statistics and convert information into useful files.',
    bullets: [
      'Clean Text for OCR tidy-up',
      'Find & Replace with case, whole-word and regex options',
      'Formatter, statistics, PDF → Text and Text → PDF',
      'Table to CSV for structured exports',
      'Hindi and English OCR pathways where supported',
    ],
    note: 'Handwriting OCR is not perfect. Complex tables and Devanagari PDF shaping have known limits — preview before you rely on print output.',
    cta: 'Explore text tools',
    href: '/text-tools/',
    screenshot: appScreenshots.textWorkspace,
    reverse: true,
  },
  {
    id: 'image-workspace',
    kicker: 'Image Workspace',
    title: 'More control over every image.',
    description:
      'Resize, compress, convert, crop, adjust and prepare photographs using flexible on-device image controls.',
    bullets: [
      'Compress, resize, convert, crop and adjust',
      'Passport & ID Photo Studio and Batch Image Studio',
      'Background Remover with brush refine',
      'Photo & Signature Maker for application packs',
      'Transparent PNG and solid-background exports',
    ],
    note: 'Background Remover uses on-device selfie/people segmentation — not guaranteed general object removal. Passport sizes vary by issuing authority.',
    cta: 'Explore image tools',
    href: '/image-tools/',
    screenshot: appScreenshots.imageWorkspace,
  },
];

export function WorkspaceShowcase() {
  return (
    <section className="section" id="workspaces" aria-labelledby="workspaces-title">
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

        <div className="workspace-stack">
          {workspaces.map((ws) => (
            <Reveal key={ws.id} className={`workspace-row${ws.reverse ? ' is-reverse' : ''}`}>
              <article id={ws.id} className="workspace-copy">
                <p className="section-kicker">{ws.kicker}</p>
                <h3 className="workspace-title">{ws.title}</h3>
                <p className="workspace-lead">{ws.description}</p>
                <ul className="workspace-list">
                  {ws.bullets.map((b) => (
                    <li key={b}>{b}</li>
                  ))}
                </ul>
                {ws.note ? <p className="workspace-note">{ws.note}</p> : null}
                <AnalyticsLink
                  className="btn btn-ghost"
                  href={ws.href}
                  eventName="workspace_cta_click"
                  ctaLocation="home_workspace_showcase"
                  featureName={ws.kicker.toLowerCase().replace(/\s+/g, '_')}
                >
                  {ws.cta}
                </AnalyticsLink>
              </article>
              <figure className="workspace-shot">
                <div className="phone phone-solo">
                  <div className="phone-screen">
                    <Image
                      src={ws.screenshot.src}
                      alt={ws.screenshot.alt}
                      width={ws.screenshot.width}
                      height={ws.screenshot.height}
                      sizes="(max-width: 960px) 70vw, 300px"
                      loading="lazy"
                    />
                  </div>
                </div>
                <figcaption>{ws.kicker} on SnapText for Android</figcaption>
              </figure>
            </Reveal>
          ))}
        </div>
      </div>
    </section>
  );
}

import Image from 'next/image';
import type { Metadata } from 'next';
import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import { PlayCta, WaitlistCta } from '@/components/CtaButton';
import { BreadcrumbJsonLd } from '@/components/JsonLd';
import { absoluteUrl, appScreenshots } from '@/lib/site';

export const metadata: Metadata = {
  title: 'PDF Tools for Android',
  description:
    'Merge PDFs, split pages, organize documents, compress files, convert images, and password-protect PDFs in SnapText for Android.',
  alternates: absoluteUrl('/pdf-tools/')
    ? { canonical: absoluteUrl('/pdf-tools/') }
    : undefined,
  openGraph: {
    title: 'SnapText PDF Tools for Android',
    description:
      'Merge, split, compress, convert, and protect PDFs with practical controls on Android.',
    url: absoluteUrl('/pdf-tools/'),
    images: absoluteUrl(appScreenshots.pdfWorkspace.src)
      ? [{ url: absoluteUrl(appScreenshots.pdfWorkspace.src)! }]
      : undefined,
  },
};

const guideLinks = [
  {
    href: '/guides/compress-pdf-under-500-kb-android/',
    label: 'How to compress a PDF under 500 KB on Android',
  },
  {
    href: '/guides/combine-photos-into-a4-assignment-pdf/',
    label: 'How to combine multiple photos into an A4 assignment PDF',
  },
  {
    href: '/guides/organize-certificates-into-one-pdf/',
    label: 'How to organize multiple certificates into one PDF',
  },
] as const;

export default function PdfToolsPage() {
  return (
    <section className="section">
      <BreadcrumbJsonLd
        items={[
          { name: 'Home', path: '/' },
          { name: 'PDF tools', path: '/pdf-tools/' },
        ]}
      />
      <div className="wrap prose">
        <nav className="breadcrumbs" aria-label="Breadcrumb">
          <a href="/">Home</a> / PDF tools
        </nav>
        <h1>PDF tools for Android that stay practical</h1>
        <p className="muted">
          Need to merge PDFs, compress scanned documents, split pages, or build
          one clean file for an upload portal? SnapText groups those workflows
          into one Android PDF workspace instead of sending you across several
          apps and web converters.
        </p>

        <Image
          src={appScreenshots.pdfWorkspace.src}
          alt={appScreenshots.pdfWorkspace.alt}
          width={appScreenshots.pdfWorkspace.width}
          height={appScreenshots.pdfWorkspace.height}
          sizes="(max-width: 900px) 88vw, 420px"
          priority
        />

        <h2>What you can do in the PDF workspace</h2>
        <ul>
          <li>Merge multiple PDFs into one file</li>
          <li>Split or extract page ranges</li>
          <li>Reorder, rotate, duplicate, and remove pages</li>
          <li>Compress PDFs with DPI and image-quality controls</li>
          <li>Convert PDF pages to JPG or PNG</li>
          <li>Turn images into multi-page PDFs with A4 or Letter layouts</li>
          <li>Password-protect a PDF with AES-256 encryption</li>
          <li>Preview before export or ZIP share</li>
        </ul>

        <h2>Who this page is for</h2>
        <ul>
          <li>Students combining assignments, marksheets, and certificates</li>
          <li>Job applicants preparing upload-ready attachments</li>
          <li>Freelancers merging scans, IDs, and client paperwork</li>
          <li>Everyday Android users who want offline-first PDF controls</li>
        </ul>

        <h2>Important limitations</h2>
        <ul>
          <li>Compression targets are best-effort, not guaranteed exact outcomes</li>
          <li>Raster compression can remove searchable text layers</li>
          <li>Some annotations, bookmarks, or form structures may not transfer</li>
          <li>Very large documents can be memory-sensitive on lower-end devices</li>
        </ul>

        <h2>Related guides</h2>
        <div className="grid-3">
          {guideLinks.map((guide) => (
            <AnalyticsLink
              key={guide.href}
              href={guide.href}
              className="feature"
              eventName="feature_guide_click"
              ctaLocation="pdf_tools_page"
              featureName="pdf_tools"
            >
              <strong>{guide.label}</strong>
            </AnalyticsLink>
          ))}
        </div>

        <h2>Try SnapText next</h2>
        <div className="cta-row">
          <WaitlistCta label="Join the waitlist" ctaLocation="pdf_tools_page" />
          <PlayCta className="btn btn-ghost" ctaLocation="pdf_tools_page" />
          <AnalyticsLink
            href="/features/pdf-export/"
            className="btn btn-link"
            eventName="feature_page_cta_click"
            ctaLocation="pdf_tools_page"
            featureName="pdf_export"
          >
            Read about PDF export
          </AnalyticsLink>
        </div>
      </div>
    </section>
  );
}

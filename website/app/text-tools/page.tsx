import Image from 'next/image';
import type { Metadata } from 'next';
import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import { PlayCta, WaitlistCta } from '@/components/CtaButton';
import { BreadcrumbJsonLd } from '@/components/JsonLd';
import { absoluteUrl, appScreenshots } from '@/lib/site';

export const metadata: Metadata = {
  title: 'Text Tools and OCR for Android',
  description:
    'Extract text from photos or PDFs, clean OCR output, run find and replace, generate PDFs, and export CSV with SnapText for Android.',
  alternates: absoluteUrl('/text-tools/')
    ? { canonical: absoluteUrl('/text-tools/') }
    : undefined,
  openGraph: {
    title: 'SnapText Text Tools and OCR for Android',
    description:
      'Offline-first OCR cleanup, PDF-to-text, Text-to-PDF, and text formatting for real Android document workflows.',
    url: absoluteUrl('/text-tools/'),
    images: absoluteUrl(appScreenshots.textWorkspace.src)
      ? [{ url: absoluteUrl(appScreenshots.textWorkspace.src)! }]
      : undefined,
  },
};

const guideLinks = [
  {
    href: '/guides/extract-clean-text-from-a-scanned-pdf/',
    label: 'How to extract and clean text from a scanned PDF',
  },
  {
    href: '/guides/text-pdf-vs-scanned-pdf/',
    label: 'How to choose between Text PDF and Scanned PDF',
  },
  {
    href: '/guides/scan-english-hindi/',
    label: 'How to scan English and Hindi documents',
  },
] as const;

export default function TextToolsPage() {
  return (
    <section className="section">
      <BreadcrumbJsonLd
        items={[
          { name: 'Home', path: '/' },
          { name: 'Text tools', path: '/text-tools/' },
        ]}
      />
      <div className="wrap prose">
        <nav className="breadcrumbs" aria-label="Breadcrumb">
          <a href="/">Home</a> / Text tools
        </nav>
        <h1>Text tools and OCR for Android</h1>
        <p className="muted">
          SnapText is not only about scanning a page. The text workspace helps
          you clean OCR output, inspect statistics, convert text back into PDF,
          and turn messy copied content into something reusable.
        </p>

        <Image
          src={appScreenshots.textWorkspace.src}
          alt={appScreenshots.textWorkspace.alt}
          width={appScreenshots.textWorkspace.width}
          height={appScreenshots.textWorkspace.height}
          sizes="(max-width: 900px) 88vw, 420px"
          priority
        />

        <h2>What the text workspace covers</h2>
        <ul>
          <li>Clean Text for line-break repair and OCR cleanup</li>
          <li>Find and Replace with case, whole-word, and regex support</li>
          <li>Text Formatter and Unicode-aware statistics</li>
          <li>PDF to Text extraction with OCR fallback for scanned files</li>
          <li>Text to PDF generation for sharable output</li>
          <li>Table to CSV for structured exports</li>
        </ul>

        <h2>When SnapText text tools help most</h2>
        <ul>
          <li>Cleaning lecture notes scanned from printed handouts</li>
          <li>Extracting editable text from a scanned PDF on Android</li>
          <li>Preparing plain-text data for reports or applications</li>
          <li>Reviewing Hindi and English OCR on supported Android devices</li>
        </ul>

        <h2>Known limitations</h2>
        <ul>
          <li>Complex tables and multi-column PDFs may need manual correction</li>
          <li>OCR quality still depends on image quality and print clarity</li>
          <li>Devanagari PDF shaping has layout limitations in some exports</li>
          <li>Find previews are practical previews, not full editor-wide highlights</li>
        </ul>

        <h2>Related guides</h2>
        <div className="grid-3">
          {guideLinks.map((guide) => (
            <AnalyticsLink
              key={guide.href}
              href={guide.href}
              className="feature"
              eventName="feature_guide_click"
              ctaLocation="text_tools_page"
              featureName="text_tools"
            >
              <strong>{guide.label}</strong>
            </AnalyticsLink>
          ))}
        </div>

        <h2>Try SnapText next</h2>
        <div className="cta-row">
          <WaitlistCta label="Join the waitlist" ctaLocation="text_tools_page" />
          <PlayCta className="btn btn-ghost" ctaLocation="text_tools_page" />
          <AnalyticsLink
            href="/features/image-to-text/"
            className="btn btn-link"
            eventName="feature_page_cta_click"
            ctaLocation="text_tools_page"
            featureName="image_to_text"
          >
            Read about image to text
          </AnalyticsLink>
        </div>
      </div>
    </section>
  );
}

import Image from 'next/image';
import type { Metadata } from 'next';
import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import { PlayCta, WaitlistCta } from '@/components/CtaButton';
import { BreadcrumbJsonLd } from '@/components/JsonLd';
import { absoluteUrl, appScreenshots } from '@/lib/site';

export const metadata: Metadata = {
  title: 'Student and Application Tools',
  description:
    'Prepare assignment PDFs, organize certificates, resize photos and signatures, and check upload-ready documents with SnapText for Android.',
  alternates: absoluteUrl('/student-tools/')
    ? { canonical: absoluteUrl('/student-tools/') }
    : undefined,
  openGraph: {
    title: 'SnapText Student and Application Tools',
    description:
      'Build assignment PDFs, organize certificates, and prepare upload-ready photo and signature files on Android.',
    url: absoluteUrl('/student-tools/'),
    images: absoluteUrl(appScreenshots.homeDashboard.src)
      ? [{ url: absoluteUrl(appScreenshots.homeDashboard.src)! }]
      : undefined,
  },
};

const guideLinks = [
  {
    href: '/guides/combine-photos-into-a4-assignment-pdf/',
    label: 'How to combine multiple photos into an A4 assignment PDF',
  },
  {
    href: '/guides/add-cover-pages-and-page-numbers-to-assignment-pdf/',
    label: 'How to add cover pages and page numbers to an assignment PDF',
  },
  {
    href: '/guides/prepare-photo-and-signature-for-online-application/',
    label: 'How to prepare a photograph and signature for an online application',
  },
] as const;

export default function StudentToolsPage() {
  return (
    <section className="section">
      <BreadcrumbJsonLd
        items={[
          { name: 'Home', path: '/' },
          { name: 'Student tools', path: '/student-tools/' },
        ]}
      />
      <div className="wrap prose">
        <nav className="breadcrumbs" aria-label="Breadcrumb">
          <a href="/">Home</a> / Student tools
        </nav>
        <h1>Student and application document tools on Android</h1>
        <p className="muted">
          Many of the highest-intent SnapText workflows are about getting files
          ready for real submission rules: photographed assignments, certificate
          packs, photo and signature uploads, and file-size restrictions.
        </p>

        <Image
          src={appScreenshots.homeDashboard.src}
          alt={appScreenshots.homeDashboard.alt}
          width={appScreenshots.homeDashboard.width}
          height={appScreenshots.homeDashboard.height}
          sizes="(max-width: 900px) 88vw, 420px"
          priority
        />

        <h2>Common student workflows</h2>
        <ol>
          <li>Select assignment or certificate images and keep the order clean.</li>
          <li>Crop, rotate, or resize pages where needed.</li>
          <li>Convert images into an A4 or Letter PDF.</li>
          <li>Add a cover page or page numbers where the workflow supports it.</li>
          <li>Compress for upload limits and recheck before sharing.</li>
        </ol>

        <h2>Useful for</h2>
        <ul>
          <li>Assignment photo-to-PDF preparation</li>
          <li>Combining certificates into one PDF</li>
          <li>Compressing files for college and job portals</li>
          <li>Preparing signature and photo uploads with custom size rules</li>
          <li>Cleaning OCR output from lecture notes or printed forms</li>
        </ul>

        <h2>Important accuracy notes</h2>
        <ul>
          <li>SnapText checks local file properties, not full portal backend rules</li>
          <li>Passport and ID photo outputs still need user review against authority rules</li>
          <li>Compression and exact size targets are best-effort, not guaranteed</li>
          <li>OCR remains assistive and should be reviewed before submission</li>
        </ul>

        <h2>Related guides</h2>
        <div className="grid-3">
          {guideLinks.map((guide) => (
            <AnalyticsLink
              key={guide.href}
              href={guide.href}
              className="feature"
              eventName="feature_guide_click"
              ctaLocation="student_tools_page"
              featureName="student_tools"
            >
              <strong>{guide.label}</strong>
            </AnalyticsLink>
          ))}
        </div>

        <h2>Start with SnapText</h2>
        <div className="cta-row">
          <WaitlistCta label="Join the waitlist" ctaLocation="student_tools_page" />
          <PlayCta className="btn btn-ghost" ctaLocation="student_tools_page" />
          <AnalyticsLink
            href="/pdf-tools/"
            className="btn btn-link"
            eventName="workspace_cta_click"
            ctaLocation="student_tools_page"
            featureName="pdf_workspace"
          >
            Explore PDF tools
          </AnalyticsLink>
        </div>
      </div>
    </section>
  );
}

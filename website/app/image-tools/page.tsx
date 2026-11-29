import Image from 'next/image';
import type { Metadata } from 'next';
import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import { PlayCta, WaitlistCta } from '@/components/CtaButton';
import { BreadcrumbJsonLd } from '@/components/JsonLd';
import { absoluteUrl, appScreenshots } from '@/lib/site';

export const metadata: Metadata = {
  title: 'Image Tools for Android',
  description:
    'Compress images, resize photos to custom dimensions, convert formats, prepare passport photos, and remove portrait backgrounds in SnapText for Android.',
  alternates: absoluteUrl('/image-tools/')
    ? { canonical: absoluteUrl('/image-tools/') }
    : undefined,
  openGraph: {
    title: 'SnapText Image Tools for Android',
    description:
      'Resize, compress, convert, crop, adjust, and prepare upload-ready image files on Android.',
    url: absoluteUrl('/image-tools/'),
    images: absoluteUrl(appScreenshots.imageWorkspace.src)
      ? [{ url: absoluteUrl(appScreenshots.imageWorkspace.src)! }]
      : undefined,
  },
};

const guideLinks = [
  {
    href: '/guides/prepare-photo-and-signature-for-online-application/',
    label: 'How to prepare a photograph and signature for an online application',
  },
  {
    href: '/guides/resize-signature-to-custom-pixels-and-file-size/',
    label: 'How to resize a signature to custom pixels and file size',
  },
  {
    href: '/guides/create-passport-size-photo-on-android/',
    label: 'How to create a passport-size photograph on Android',
  },
] as const;

export default function ImageToolsPage() {
  return (
    <section className="section">
      <BreadcrumbJsonLd
        items={[
          { name: 'Home', path: '/' },
          { name: 'Image tools', path: '/image-tools/' },
        ]}
      />
      <div className="wrap prose">
        <nav className="breadcrumbs" aria-label="Breadcrumb">
          <a href="/">Home</a> / Image tools
        </nav>
        <h1>Image tools for Android file preparation</h1>
        <p className="muted">
          SnapText groups together common image preparation tasks for documents,
          forms, and uploads: compression, resizing, format conversion, custom
          background work, passport layouts, and batch adjustments.
        </p>

        <Image
          src={appScreenshots.imageWorkspace.src}
          alt={appScreenshots.imageWorkspace.alt}
          width={appScreenshots.imageWorkspace.width}
          height={appScreenshots.imageWorkspace.height}
          sizes="(max-width: 900px) 88vw, 420px"
          priority
        />

        <h2>What you can do</h2>
        <ul>
          <li>Compress images for lower file-size requirements</li>
          <li>Resize to custom width, height, and print DPI</li>
          <li>Convert JPG, PNG, and WebP formats</li>
          <li>Crop, rotate, and adjust brightness or contrast</li>
          <li>Prepare passport and ID photo sheets</li>
          <li>Batch-process multiple image files</li>
          <li>Use Background Remover for people-focused cutouts with brush refine</li>
          <li>Export transparent PNG or solid-colour backgrounds</li>
        </ul>

        <h2>Best-fit use cases</h2>
        <ul>
          <li>Online application photo and signature requirements</li>
          <li>Assignment page cleanup before Images to PDF</li>
          <li>Profile photo resizing for forms and portals</li>
          <li>Document-photo cleanup before upload or print</li>
        </ul>

        <h2>Known limitations</h2>
        <ul>
          <li>Background removal is designed for people and selfies, not pets or objects</li>
          <li>Hair and complex edges can need manual cleanup</li>
          <li>Official photo dimensions vary by authority and country</li>
          <li>Exact target KB results depend on the source image and file format</li>
        </ul>

        <h2>Background Remover example</h2>
        <Image
          src={appScreenshots.backgroundRemover.src}
          alt={appScreenshots.backgroundRemover.alt}
          width={appScreenshots.backgroundRemover.width}
          height={appScreenshots.backgroundRemover.height}
          sizes="(max-width: 900px) 88vw, 420px"
        />

        <h2>Related guides</h2>
        <div className="grid-3">
          {guideLinks.map((guide) => (
            <AnalyticsLink
              key={guide.href}
              href={guide.href}
              className="feature"
              eventName="feature_guide_click"
              ctaLocation="image_tools_page"
              featureName="image_tools"
            >
              <strong>{guide.label}</strong>
            </AnalyticsLink>
          ))}
        </div>

        <h2>Try SnapText next</h2>
        <div className="cta-row">
          <WaitlistCta label="Join the waitlist" ctaLocation="image_tools_page" />
          <PlayCta className="btn btn-ghost" ctaLocation="image_tools_page" />
          <AnalyticsLink
            href="/features/document-scanner/"
            className="btn btn-link"
            eventName="feature_page_cta_click"
            ctaLocation="image_tools_page"
            featureName="document_scanner"
          >
            Read about document capture
          </AnalyticsLink>
        </div>
      </div>
    </section>
  );
}

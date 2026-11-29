import type { Metadata } from 'next';
import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import { absoluteUrl } from '@/lib/site';
import { guidePages } from '@/lib/pages';

export const metadata: Metadata = {
  title: 'Guides for PDF, OCR and image workflows on Android',
  description:
    'Practical SnapText guides for compressing PDFs, preparing assignment files, resizing photos and signatures, and cleaning OCR text on Android.',
  alternates: absoluteUrl('/guides/')
    ? { canonical: absoluteUrl('/guides/') }
    : undefined,
  openGraph: {
    title: 'SnapText guides for Android document workflows',
    description:
      'Step-by-step articles for PDF compression, assignment PDFs, OCR cleanup, and application photo preparation.',
    url: absoluteUrl('/guides/'),
  },
};

export default function GuidesIndexPage() {
  return (
    <section className="section">
      <div className="wrap">
        <h1>Guides</h1>
        <p className="sub">
          Short, practical articles for real document workflows. OCR runs in the
          Android app — not in the browser.
        </p>
        <div className="grid-3">
          {guidePages.map((g) => (
            <AnalyticsLink
              key={g.slug}
              href={`/guides/${g.slug}/`}
              className="feature"
              eventName="feature_guide_click"
              ctaLocation="guides_index"
              featureName={g.slug}
              style={{ textDecoration: 'none', color: 'inherit' }}
            >
              <h3>{g.title}</h3>
              <p>{g.description}</p>
            </AnalyticsLink>
          ))}
        </div>
      </div>
    </section>
  );
}

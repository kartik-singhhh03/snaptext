import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import Image from 'next/image';
import { Reveal } from '@/components/Reveal';

const features = [
  {
    href: '/features/document-scanner/',
    label: 'Document scanner',
    title: 'Your documents, neatly captured.',
    body: 'Scan with Document Scanner when available, or import clear photos from your gallery. Rotate and organise pages before recognition.',
    src: '/screenshots/home.png',
    alt: 'SnapText home screen for scanning and importing documents',
  },
  {
    href: '/features/image-to-text/',
    label: 'Image to text',
    title: 'Text that you can actually use.',
    body: 'On-device OCR extracts printed text. Review and edit the result before you share — including English and Hindi on supported devices.',
    src: '/screenshots/scanner.png',
    alt: 'SnapText recognition mode with Auto, Latin, and Devanagari options',
  },
  {
    href: '/features/pdf-export/',
    label: 'Searchable PDF',
    title: 'Every page, ready to search.',
    body: 'Export a searchable PDF when you need selectable text in a portable document, or choose Text PDF / Scanned PDF for other workflows.',
    src: '/screenshots/editor.png',
    alt: 'SnapText editor with export options after text recognition',
  },
  {
    href: '/features/pdf-export/',
    label: 'Export & organise',
    title: 'From scan to finished document.',
    body: 'Save locally, export UTF-8 TXT or PDF, and keep recent documents in History for follow-up edits and sharing.',
    src: '/screenshots/export.png',
    alt: 'SnapText export choices for TXT and PDF formats',
  },
] as const;

export function FeatureGrid() {
  return (
    <section className="section section-tight" id="features" aria-labelledby="features-title">
      <div className="wrap">
        <Reveal className="section-head">
          <p className="section-kicker">Features</p>
          <h2 id="features-title" className="section-title">
            Built for the whole path —{' '}
            <span className="serif-accent">not just the scan.</span>
          </h2>
          <p className="section-sub">
            Capture, extract, review, and export in one Android workflow. Each
            step is designed so you stay in control of the final text.
          </p>
        </Reveal>

        <div className="feature-grid">
          {features.map((feature, index) => (
            <Reveal key={feature.title} delayMs={index * 80}>
              <AnalyticsLink
                className="feature-card"
                href={feature.href}
                eventName="feature_guide_click"
                ctaLocation="home_feature_grid"
                featureName={feature.label.toLowerCase().replace(/\s+/g, '_')}
              >
                <div className="feature-card-body">
                  <span className="feature-label">{feature.label}</span>
                  <h3>{feature.title}</h3>
                  <p>{feature.body}</p>
                </div>
                <div className="feature-shot">
                  <Image
                    src={feature.src}
                    alt={feature.alt}
                    width={1080}
                    height={1920}
                    sizes="210px"
                    loading="lazy"
                  />
                </div>
              </AnalyticsLink>
            </Reveal>
          ))}
        </div>
      </div>
    </section>
  );
}

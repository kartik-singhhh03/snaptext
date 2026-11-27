import type { Metadata } from 'next';
import Link from 'next/link';
import { absoluteUrl } from '@/lib/site';
import { guidePages } from '@/lib/pages';

export const metadata: Metadata = {
  title: 'Guides',
  description: 'Practical SnapText guides for scanning, OCR review, and PDF export.',
  alternates: absoluteUrl('/guides/')
    ? { canonical: absoluteUrl('/guides/') }
    : undefined,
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
            <Link
              key={g.slug}
              href={`/guides/${g.slug}/`}
              className="feature"
              style={{ textDecoration: 'none', color: 'inherit' }}
            >
              <h3>{g.title}</h3>
              <p>{g.description}</p>
            </Link>
          ))}
        </div>
      </div>
    </section>
  );
}

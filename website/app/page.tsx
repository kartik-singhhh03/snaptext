import Link from 'next/link';
import { PlayCta } from '@/components/CtaButton';
import { SoftwareApplicationJsonLd } from '@/components/JsonLd';
import { brand } from '@/lib/site';

export default function HomePage() {
  return (
    <>
      <SoftwareApplicationJsonLd />
      <section className="hero">
        <div className="wrap">
          <p className="muted" style={{ marginBottom: '0.75rem' }}>
            {brand.name}
          </p>
          <h1>
            Don&apos;t just scan.
            <br />
            Be sure.
          </h1>
          <p className="lead">
            Turn document photos into editable text, review the result, and
            export documents with the SnapText Android app — OCR runs on your
            device, not in this browser.
          </p>
          <div className="cta-row">
            <PlayCta />
            <Link className="btn btn-ghost" href="/how-it-works/">
              How it works
            </Link>
          </div>
        </div>
      </section>

      <section className="section">
        <div className="wrap">
          <h2>Built for careful document work</h2>
          <p className="sub">
            Capture pages, extract printed English and Hindi text on supported
            devices, verify mistakes, and export TXT or PDF.
          </p>
          <div className="grid-3">
            <Link className="feature" href="/features/document-scanner/" style={{ textDecoration: 'none', color: 'inherit' }}>
              <h3>Document scanner</h3>
              <p>Scan with Document Scanner when available, or import from gallery.</p>
            </Link>
            <Link className="feature" href="/features/image-to-text/" style={{ textDecoration: 'none', color: 'inherit' }}>
              <h3>Image to text</h3>
              <p>On-device OCR with review and editing before you share.</p>
            </Link>
            <Link className="feature" href="/features/pdf-export/" style={{ textDecoration: 'none', color: 'inherit' }}>
              <h3>PDF export</h3>
              <p>Choose Text PDF for selectable text or Scanned PDF for page fidelity.</p>
            </Link>
          </div>
        </div>
      </section>

      <section className="section" style={{ background: 'var(--ivory-soft)' }}>
        <div className="wrap">
          <h2>Local documents. Optional Pro.</h2>
          <hr className="accent-line" />
          <p className="sub">
            Free SnapText may show a Home-screen advertisement. SnapText Pro
            removes that ad while your subscription is active. Core scanning and
            OCR stay available without Pro.
          </p>
          <Link className="btn btn-ghost" href="/pricing/">
            View pricing
          </Link>
        </div>
      </section>
    </>
  );
}

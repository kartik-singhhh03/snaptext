import type { Metadata } from 'next';
import { absoluteUrl } from '@/lib/site';

export const metadata: Metadata = {
  title: 'How it works',
  description: 'Scan, review, edit, and export documents with SnapText on Android.',
  alternates: absoluteUrl('/how-it-works/')
    ? { canonical: absoluteUrl('/how-it-works/') }
    : undefined,
};

const steps = [
  {
    title: 'Scan or import',
    body: 'Use Document Scanner when available, the system camera, or gallery import.',
  },
  {
    title: 'Extract text',
    body: 'Run on-device OCR for printed English, Hindi on supported devices, or Auto/mixed scripts.',
  },
  {
    title: 'Review and edit',
    body: 'Fix mistakes in the editor and use SnapText Verify to compare against the page.',
  },
  {
    title: 'Export and share',
    body: 'Export UTF-8 TXT, Text PDF, or Scanned PDF, then share with Android apps you trust.',
  },
];

export default function HowItWorksPage() {
  return (
    <section className="section">
      <div className="wrap prose">
        <nav className="breadcrumbs" aria-label="Breadcrumb">
          <a href="/">Home</a> / How it works
        </nav>
        <h1>How SnapText works</h1>
        <p className="muted">
          OCR happens in the Android application on your device. This website
          does not process your documents.
        </p>
        <ol>
          {steps.map((s) => (
            <li key={s.title} style={{ marginBottom: '1rem' }}>
              <strong>{s.title}.</strong> {s.body}
            </li>
          ))}
        </ol>
        <p className="muted">
          Prefer the short overview? See the three-step walkthrough on the{' '}
          <a href="/#how-it-works">home page</a>.
        </p>
      </div>
    </section>
  );
}

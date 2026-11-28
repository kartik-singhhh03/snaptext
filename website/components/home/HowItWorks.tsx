import Image from 'next/image';
import Link from 'next/link';
import { Reveal } from '@/components/Reveal';

const steps = [
  {
    n: '01',
    title: 'Capture',
    body: 'Scan a document or select an image from your gallery.',
    src: '/screenshots/home.png',
    alt: 'SnapText capture actions on the home screen',
  },
  {
    n: '02',
    title: 'Review',
    body: 'Extract text, inspect OCR results, and correct mistakes.',
    src: '/screenshots/scanner.png',
    alt: 'SnapText page preview before extracting text',
  },
  {
    n: '03',
    title: 'Export',
    body: 'Save your work as TXT or PDF, including searchable PDF when you need it.',
    src: '/screenshots/editor.png',
    alt: 'SnapText editor ready to save and export',
  },
] as const;

export function HowItWorks() {
  return (
    <section className="section" id="how-it-works" aria-labelledby="how-title">
      <div className="wrap">
        <Reveal className="section-head">
          <p className="section-kicker">How it works</p>
          <h2 id="how-title" className="section-title">
            Three calm steps.{' '}
            <span className="serif-accent">One careful result.</span>
          </h2>
          <p className="section-sub">
            OCR happens in the Android app on your device. This website does not
            process your documents.
          </p>
        </Reveal>

        <div className="steps">
          {steps.map((step, index) => (
            <Reveal key={step.n} className="step" delayMs={index * 100}>
              <div className="step-num" aria-hidden="true">
                {step.n}
              </div>
              <h3>{step.title}</h3>
              <p>{step.body}</p>
              <div className="step-preview">
                <Image
                  src={step.src}
                  alt={step.alt}
                  width={1080}
                  height={1920}
                  sizes="150px"
                  loading="lazy"
                />
              </div>
            </Reveal>
          ))}
        </div>

        <Reveal className="pricing-actions" delayMs={200}>
          <Link className="btn btn-ghost" href="/how-it-works/">
            Read the full workflow
          </Link>
        </Reveal>
      </div>
    </section>
  );
}

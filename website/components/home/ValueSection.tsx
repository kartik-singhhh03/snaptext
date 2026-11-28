import { Reveal } from '@/components/Reveal';

export function ValueSection() {
  return (
    <section className="section" aria-labelledby="value-title">
      <div className="wrap">
        <Reveal className="section-head">
          <p className="section-kicker">The point of SnapText</p>
          <h2 id="value-title" className="section-title">
            From paper to something useful.{' '}
            <span className="serif-accent">Without the busywork.</span>
          </h2>
          <p className="section-sub">
            SnapText is built for careful document work: capture a page, extract
            printed English and Hindi text on supported devices, verify what
            matters, then export a clean TXT or PDF — without sending your pages
            to a SnapText cloud for recognition.
          </p>
        </Reveal>
      </div>
    </section>
  );
}

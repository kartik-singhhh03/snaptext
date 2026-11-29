import Image from 'next/image';
import Link from 'next/link';
import { Reveal } from '@/components/Reveal';
import { appScreenshots } from '@/lib/site';
import { releaseStatus } from '@/lib/releaseStatus';

const cards = [
  {
    title: 'Assignment submission',
    body: 'Arrange photos, build a PDF, add a cover and page numbers, compress if needed, then inspect before you share.',
  },
  {
    title: 'Photo & signature prep',
    body: 'Crop photographs, clean signatures, set custom pixel sizes and preview both assets before export.',
  },
  {
    title: 'Certificate packaging',
    body: 'Combine PDFs and images, reorder pages, add covers and numbering, then recheck the final file.',
  },
  {
    title: 'Submission checking',
    body: 'Run offline checks against your selected profile — format, size, pages and resolution warnings — then fix and recheck.',
  },
] as const;

const flowSteps = [
  'Select photographs and documents',
  'Arrange pages',
  'Add cover and numbering',
  'Compress the result',
  'Check file properties',
  'Export',
] as const;

export function StudentWorkflows() {
  return (
    <section
      className="section glow-region"
      id="student-workflows"
      aria-labelledby="student-title"
    >
      <div className="wrap">
        <Reveal className="section-head">
          <p className="section-kicker">Student & document workflows</p>
          <h2 id="student-title" className="section-title">
            From assignment photos to a finished submission.
          </h2>
          <p className="section-sub">
            Check your document against your selected requirements before
            uploading. SnapText validates local file properties — it cannot
            guarantee that an external portal will accept every upload.
          </p>
          {releaseStatus.workspacesAvailability === 'upcoming' ? (
            <p className="release-pill">{releaseStatus.upcomingLabel}</p>
          ) : null}
        </Reveal>

        <Reveal className="workflow-flow-card">
          <ol className="workflow-flow-list">
            {flowSteps.map((step, index) => (
              <li key={step}>
                <span className="workflow-flow-index">{index + 1}</span>
                <span>{step}</span>
              </li>
            ))}
          </ol>
          <Link className="btn btn-ghost" href="/student-tools/">
            Explore student tools
          </Link>
        </Reveal>

        <div className="student-layout">
          <Reveal className="student-shot">
            <div className="phone phone-solo">
              <div className="phone-screen">
                <Image
                  src={appScreenshots.backgroundRemover.src}
                  alt={appScreenshots.backgroundRemover.alt}
                  width={appScreenshots.backgroundRemover.width}
                  height={appScreenshots.backgroundRemover.height}
                  sizes="(max-width: 960px) 70vw, 300px"
                  loading="lazy"
                />
              </div>
            </div>
            <p className="shot-caption">
              Background Remover — local selfie/people segmentation with brush
              refine. Hair and complex edges may need manual cleanup.
            </p>
          </Reveal>

          <div className="student-cards">
            {cards.map((card) => (
              <Reveal key={card.title} className="student-card">
                <h3>{card.title}</h3>
                <p>{card.body}</p>
              </Reveal>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}

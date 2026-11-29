import { Reveal } from '@/components/Reveal';

const flows = [
  {
    title: 'Scan to export',
    steps: ['Scan', 'Extract text', 'Clean & edit', 'Organize', 'Preview', 'Export'],
  },
  {
    title: 'Photo to application',
    steps: [
      'Photograph',
      'Crop',
      'Remove background',
      'Resize',
      'Compress',
      'Prepare',
    ],
  },
  {
    title: 'Certificates pack',
    steps: [
      'Select files',
      'Reorder pages',
      'Cover & numbers',
      'Compress',
      'Check',
      'Share',
    ],
  },
] as const;

export function WorkflowSection() {
  return (
    <section className="section section-tight" aria-labelledby="workflows-title">
      <div className="wrap">
        <Reveal className="section-head">
          <p className="section-kicker">Connected flows</p>
          <h2 id="workflows-title" className="section-title">
            One system for the documents you finish.
          </h2>
          <p className="section-sub">
            Move between scanning, text cleanup, PDF prep and image tools without
            starting over in another app.
          </p>
        </Reveal>

        <div className="flow-grid">
          {flows.map((flow) => (
            <Reveal key={flow.title} className="flow-card">
              <h3>{flow.title}</h3>
              <ol className="flow-steps">
                {flow.steps.map((step) => (
                  <li key={step}>
                    <span>{step}</span>
                  </li>
                ))}
              </ol>
            </Reveal>
          ))}
        </div>
      </div>
    </section>
  );
}

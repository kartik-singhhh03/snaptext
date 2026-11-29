import { Reveal } from '@/components/Reveal';
import { founder } from '@/lib/site';

function LinkedInIcon() {
  return (
    <svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true">
      <path
        fill="currentColor"
        d="M4.98 3.5C4.98 4.88 3.86 6 2.5 6S0 4.88 0 3.5 1.12 1 2.5 1s2.48 1.12 2.48 2.5zM.5 8.5h4V23h-4V8.5zM8.5 8.5h3.8v2h.05c.53-1 1.82-2.05 3.75-2.05 4.01 0 4.75 2.64 4.75 6.07V23h-4v-6.6c0-1.57-.03-3.59-2.19-3.59-2.19 0-2.53 1.71-2.53 3.48V23h-4V8.5z"
      />
    </svg>
  );
}

function XIcon() {
  return (
    <svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true">
      <path
        fill="currentColor"
        d="M18.9 2H22l-6.8 7.8L23.2 22h-6.5l-5.1-6.7L5.8 22H2.7l7.3-8.3L.8 2h6.7l4.6 6.1L18.9 2zm-1.1 18h1.8L6.3 3.9H4.4L17.8 20z"
      />
    </svg>
  );
}

export function FounderSection() {
  return (
    <section className="section founder-section" aria-labelledby="founder-title">
      <div className="wrap">
        <Reveal className="founder-card">
          <p className="section-kicker">Founder</p>
          <h2 id="founder-title" className="founder-title">
            Built by {founder.name}.
          </h2>
          <p className="founder-copy">{founder.role}</p>
          <div className="founder-links">
            <a
              className="founder-link"
              href={founder.linkedinUrl}
              target="_blank"
              rel="noopener noreferrer"
            >
              <LinkedInIcon />
              LinkedIn
            </a>
            <a
              className="founder-link"
              href={founder.xUrl}
              target="_blank"
              rel="noopener noreferrer"
            >
              <XIcon />
              Follow on X
            </a>
          </div>
        </Reveal>
      </div>
    </section>
  );
}

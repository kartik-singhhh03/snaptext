import { Reveal } from '@/components/Reveal';

const faqs = [
  {
    q: 'What is SnapText?',
    a: 'SnapText is an Android document productivity app with connected PDF, Text and Image workspaces. Scan, extract, clean, convert and prepare documents on your phone.',
  },
  {
    q: 'Does SnapText work offline?',
    a: 'Core PDF, text and image processing is designed to run on your device. Optional advertising, purchases and certain technical services use Google or partner networks when those features are active.',
  },
  {
    q: 'Which languages are supported for OCR?',
    a: 'SnapText can recognise printed Latin (English) text and printed Devanagari (Hindi) text on supported Android configurations. Always verify critical fields. Handwriting OCR is not perfect.',
  },
  {
    q: 'What can I do with PDFs?',
    a: 'Merge, split, organize, compress, convert to and from images, and password-protect PDFs with practical previews. File-size targets are best-effort.',
  },
  {
    q: 'What is Background Remover good for?',
    a: 'On-device selfie/people segmentation with erase, restore and brush refine. It is not guaranteed general object removal; hair and complex edges may need manual cleanup.',
  },
  {
    q: 'Where are my documents stored?',
    a: 'Documents are stored in app-private storage on your device for history and export. SnapText does not operate a SnapText cloud document-processing server for core workflows.',
  },
  {
    q: 'Is SnapText free?',
    a: 'Essential scanning, OCR, PDF, text and image utilities remain accessible without forcing every simple task behind a paywall. Free SnapText may show a Home-screen advertisement.',
  },
  {
    q: 'What does SnapText Pro include?',
    a: 'SnapText Pro removes the Home-screen native advertisement while your subscription is active. Extra premium feature packs are not claimed unless separately implemented.',
  },
  {
    q: 'How do I cancel my subscription?',
    a: 'Manage or cancel SnapText Pro in Google Play (Payments & subscriptions), or use Manage subscription from inside the app. The app cannot cancel billing by itself.',
  },
  {
    q: 'When will SnapText be available on Google Play?',
    a: 'SnapText is currently in closed testing. A public Google Play listing will follow when release is approved. This site updates the download CTA when a stable public install URL is confirmed.',
  },
] as const;

export function FAQAccordion() {
  return (
    <section className="section" id="faq" aria-labelledby="faq-title">
      <div className="wrap">
        <Reveal className="section-head">
          <p className="section-kicker">FAQ</p>
          <h2 id="faq-title" className="section-title">
            Clear answers.{' '}
            <span className="serif-accent">No fluff.</span>
          </h2>
        </Reveal>

        <div className="faq-list">
          {faqs.map((item, index) => (
            <Reveal key={item.q} delayMs={Math.min(index * 40, 200)}>
              <details className="faq-item">
                <summary>{item.q}</summary>
                <div className="faq-body">
                  <p>{item.a}</p>
                </div>
              </details>
            </Reveal>
          ))}
        </div>
      </div>
    </section>
  );
}

import { Reveal } from '@/components/Reveal';

const faqs = [
  {
    q: 'What is SnapText?',
    a: 'SnapText is an Android document scanner and OCR app. It helps you turn document photos into editable text, review the result, and export TXT or PDF.',
  },
  {
    q: 'Does SnapText work offline?',
    a: 'Core scanning and OCR are designed to run on your device. Optional advertising and subscription features use Google services when those features are active and a network connection is available.',
  },
  {
    q: 'Which languages are supported?',
    a: 'SnapText can recognise printed Latin (English) text and printed Devanagari (Hindi) text on supported Android configurations. Auto mode helps with mixed-script pages. Always verify critical fields.',
  },
  {
    q: 'Can I edit extracted text?',
    a: 'Yes. After OCR, you can review and edit the text in the editor before saving, exporting, or sharing.',
  },
  {
    q: 'What is a searchable PDF?',
    a: 'A searchable PDF keeps a portable document format while making recognised text selectable and searchable. SnapText also offers Text PDF and Scanned PDF options depending on whether you prioritise selectable text or visual page fidelity.',
  },
  {
    q: 'Where are my documents stored?',
    a: 'Documents are stored in app-private storage on your device for history and export. SnapText does not operate a SnapText cloud document server in the current app.',
  },
  {
    q: 'Is SnapText free?',
    a: 'Yes. Basic scanning, OCR, editing, history, and standard exports remain free. Free SnapText may show a Home-screen advertisement.',
  },
  {
    q: 'What does SnapText Pro include?',
    a: 'SnapText Pro removes the Home-screen native advertisement while your subscription is active. It does not invent extra OCR capabilities beyond the free experience.',
  },
  {
    q: 'How do I cancel my subscription?',
    a: 'Manage or cancel SnapText Pro in Google Play (Payments & subscriptions), or use Manage subscription from inside the app. The app cannot cancel billing by itself.',
  },
  {
    q: 'When will SnapText be available on Google Play?',
    a: 'SnapText is currently in closed testing review. A public Google Play listing will follow when release is approved. This site will update the download CTA when the listing goes live.',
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

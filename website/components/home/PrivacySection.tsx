import Link from 'next/link';
import { Reveal } from '@/components/Reveal';

export function PrivacySection() {
  return (
    <section className="section" id="privacy-first" aria-labelledby="privacy-title">
      <div className="wrap">
        <Reveal className="privacy-panel">
          <p className="section-kicker">Privacy & offline-first</p>
          <h2 id="privacy-title" className="section-title">
            Your documents stay yours.
          </h2>
          <p className="section-sub privacy-lead">
            Your document processing is designed to happen on your device.
            Advertising, purchases and certain technical services may process
            their own information as described in our Privacy Policy.
          </p>
          <ul className="privacy-list">
            <li>Core PDF, text and image workflows run locally</li>
            <li>OCR uses on-device ML Kit where available</li>
            <li>No mandatory account for core document tools</li>
            <li>No cloud document-processing API required for everyday work</li>
          </ul>
          <p className="workspace-note">
            AdMob, consent (UMP), RevenueCat, Google Play Billing and diagnostic
            paths can process technical, advertising or purchase data. This is
            not a claim of formal DPDP certification.
          </p>
          <Link className="btn btn-ghost" href="/privacy">
            Read the Privacy Policy
          </Link>
        </Reveal>
      </div>
    </section>
  );
}

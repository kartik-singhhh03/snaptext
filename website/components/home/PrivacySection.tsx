import Link from 'next/link';
import Image from 'next/image';
import { Reveal } from '@/components/Reveal';

const orbitLabels = [
  { label: 'Offline OCR', angle: 0 },
  { label: 'PDF tools', angle: 60 },
  { label: 'Text editing', angle: 120 },
  { label: 'Image editing', angle: 180 },
  { label: 'Background removal', angle: 240 },
  { label: 'Local processing', angle: 300 },
] as const;

export function PrivacySection() {
  return (
    <section
      className="section privacy-orbit-section glow-region"
      id="privacy-first"
      aria-labelledby="privacy-title"
    >
      <div className="wrap privacy-orbit-grid">
        <Reveal className="privacy-orbit-visual" variant="scale">
          <div className="privacy-orbit-glow" aria-hidden="true" />
          <div className="privacy-orbit-ring ring-a" aria-hidden="true" />
          <div className="privacy-orbit-ring ring-b" aria-hidden="true" />
          <div className="privacy-orbit-core">
            <Image
              src="/brand/icon-512.png"
              alt=""
              width={56}
              height={56}
            />
            <span>Your device</span>
          </div>
          {orbitLabels.map((item) => (
            <span
              key={item.label}
              className="privacy-orbit-label"
              style={{ ['--orbit-angle' as string]: `${item.angle}deg` }}
            >
              {item.label}
            </span>
          ))}
        </Reveal>

        <Reveal className="privacy-panel privacy-panel-elevated">
          <p className="section-kicker">Privacy & offline-first</p>
          <h2 id="privacy-title" className="section-title">
            Your documents. Your device.
          </h2>
          <p className="section-sub privacy-lead">
            Core document, image and text processing happens locally on your
            phone. Advertising, purchases and certain technical services may
            process their own information as described in our Privacy Policy.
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
          <Link className="btn btn-ghost" href="/privacy/">
            Read the Privacy Policy
          </Link>
        </Reveal>
      </div>
    </section>
  );
}

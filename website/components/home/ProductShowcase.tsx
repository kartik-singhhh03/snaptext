import Image from 'next/image';
import { Reveal } from '@/components/Reveal';

type PhoneProps = {
  src: string;
  alt: string;
  className: string;
  priority?: boolean;
};

function Phone({ src, alt, className, priority = false }: PhoneProps) {
  return (
    <div className={`phone ${className}`}>
      <div className="phone-screen">
        <Image
          src={src}
          alt={alt}
          width={1080}
          height={1920}
          priority={priority}
          sizes="(max-width: 960px) 72vw, 280px"
        />
      </div>
    </div>
  );
}

export function ProductShowcase() {
  return (
    <div className="showcase">
      <div className="wrap-wide">
        <Reveal className="showcase-stage" variant="scale" delayMs={180} immediate>
          <Phone
            className="phone-left"
            src="/screenshots/scanner.png"
            alt="SnapText document preview with recognition mode for Auto, Latin, and Devanagari"
          />
          <Phone
            className="phone-center"
            src="/screenshots/home.png"
            alt="SnapText home screen with Scan Document and Import Image actions"
            priority
          />
          <Phone
            className="phone-right"
            src="/screenshots/editor.png"
            alt="SnapText editor showing extracted text ready to save and export"
          />
          <span className="float-label a">On-device OCR</span>
          <span className="float-label b">Review before export</span>
        </Reveal>

        <div className="showcase-mobile-extras" aria-hidden="true">
          <Phone
            className=""
            src="/screenshots/scanner.png"
            alt=""
          />
          <Phone
            className=""
            src="/screenshots/editor.png"
            alt=""
          />
        </div>
      </div>
    </div>
  );
}

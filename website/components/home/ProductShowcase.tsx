import Image from 'next/image';
import { Reveal } from '@/components/Reveal';
import { appScreenshots } from '@/lib/site';

type PhoneProps = {
  src: string;
  alt: string;
  className: string;
  priority?: boolean;
  width: number;
  height: number;
};

function Phone({ src, alt, className, priority = false, width, height }: PhoneProps) {
  return (
    <div className={`phone ${className}`}>
      <div className="phone-screen">
        <Image
          src={src}
          alt={alt}
          width={width}
          height={height}
          priority={priority}
          sizes="(max-width: 960px) 72vw, 280px"
        />
      </div>
    </div>
  );
}

export function ProductShowcase() {
  const { homeDashboard, pdfWorkspace, imageWorkspace } = appScreenshots;

  return (
    <div className="showcase">
      <div className="wrap-wide">
        <Reveal className="showcase-stage" variant="scale" delayMs={180} immediate>
          <Phone
            className="phone-left"
            src={pdfWorkspace.src}
            alt={pdfWorkspace.alt}
            width={pdfWorkspace.width}
            height={pdfWorkspace.height}
          />
          <Phone
            className="phone-center"
            src={homeDashboard.src}
            alt={homeDashboard.alt}
            width={homeDashboard.width}
            height={homeDashboard.height}
            priority
          />
          <Phone
            className="phone-right"
            src={imageWorkspace.src}
            alt={imageWorkspace.alt}
            width={imageWorkspace.width}
            height={imageWorkspace.height}
          />
          <span className="float-label a">Three workspaces</span>
          <span className="float-label b">Real device screenshots</span>
        </Reveal>

        <div className="showcase-mobile-extras" aria-hidden="true">
          <Phone
            className=""
            src={pdfWorkspace.src}
            alt=""
            width={pdfWorkspace.width}
            height={pdfWorkspace.height}
          />
          <Phone
            className=""
            src={imageWorkspace.src}
            alt=""
            width={imageWorkspace.width}
            height={imageWorkspace.height}
          />
        </div>
      </div>
    </div>
  );
}

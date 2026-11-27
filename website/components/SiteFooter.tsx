import Link from 'next/link';
import { brand } from '@/lib/site';

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <div className="wrap cols">
        <div>
          <strong style={{ color: 'var(--charcoal)' }}>{brand.name}</strong>
          <p>Android OCR scanner. Local documents. Careful review.</p>
        </div>
        <div>
          <p>
            <Link href="/features/document-scanner/">Document scanner</Link>
          </p>
          <p>
            <Link href="/features/hindi-ocr/">Hindi OCR</Link>
          </p>
          <p>
            <Link href="/features/pdf-export/">PDF export</Link>
          </p>
        </div>
        <div>
          <p>
            <Link href="/pricing/">Pricing</Link>
          </p>
          <p>
            <Link href="/privacy/">Privacy</Link>
          </p>
          <p>
            <Link href="/terms/">Terms</Link>
          </p>
          <p>
            <Link href="/support/">Support</Link>
          </p>
        </div>
      </div>
    </footer>
  );
}

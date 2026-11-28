import Image from 'next/image';
import Link from 'next/link';
import {
  brand,
  footerLegal,
  footerProduct,
  footerResources,
} from '@/lib/site';

export function SiteFooter() {
  const year = new Date().getFullYear();

  return (
    <footer className="site-footer">
      <div className="wrap footer-grid">
        <div className="footer-brand">
          <Link className="brand" href="/">
            <Image
              className="brand-mark"
              src="/brand/icon-512.png"
              alt=""
              width={28}
              height={28}
            />
            <span>{brand.name}</span>
          </Link>
          <p>
            Android document scanner and OCR. Turn page photos into editable
            text, review every result, and export clean documents — with OCR
            running on your device.
          </p>
        </div>

        <div className="footer-col">
          <h4>Product</h4>
          {footerProduct.map((item) => (
            <Link key={item.href} href={item.href}>
              {item.label}
            </Link>
          ))}
        </div>

        <div className="footer-col">
          <h4>Resources</h4>
          {footerResources.map((item) =>
            item.href.startsWith('mailto:') ? (
              <a key={item.href} href={item.href}>
                {item.label}
              </a>
            ) : (
              <Link key={item.href} href={item.href}>
                {item.label}
              </Link>
            ),
          )}
        </div>

        <div className="footer-col">
          <h4>Legal</h4>
          {footerLegal.map((item) => (
            <Link key={item.href} href={item.href}>
              {item.label}
            </Link>
          ))}
        </div>
      </div>

      <div className="wrap footer-bottom">
        <span>
          © {year} {brand.name}. All rights reserved.
        </span>
        <span>Android OCR scanner · Local document handling</span>
      </div>
    </footer>
  );
}

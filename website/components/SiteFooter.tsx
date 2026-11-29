import { AnalyticsPreferencesButton } from '@/components/analytics/AnalyticsPreferencesButton';
import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import { StoreBadges } from '@/components/StoreBadges';
import Image from 'next/image';
import Link from 'next/link';
import {
  brand,
  footerLegal,
  footerProduct,
  footerResources,
  founder,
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
            Offline-first Android document tools for PDF, text and image
            workflows. Core document processing is designed to run on your
            device.
          </p>
          <p className="footer-founder">
            Built by {founder.name}.
          </p>
          <div className="footer-social">
            <a
              href={founder.linkedinUrl}
              target="_blank"
              rel="noopener noreferrer"
            >
              LinkedIn
            </a>
            <a href={founder.xUrl} target="_blank" rel="noopener noreferrer">
              Follow on X
            </a>
          </div>
          <StoreBadges
            className="footer-store-badges"
            ctaLocation="footer_badges"
          />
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
              <AnalyticsLink
                key={item.href}
                href={item.href}
                eventName="contact_click"
                ctaLocation="footer_contact"
              >
                {item.label}
              </AnalyticsLink>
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
        <div className="footer-bottom-links">
          <span>Android document tools · Local-first workflows</span>
          <AnalyticsPreferencesButton className="footer-inline-button" />
        </div>
      </div>
    </footer>
  );
}

import type { Metadata } from 'next';
import { Instrument_Serif, Manrope } from 'next/font/google';
import { Suspense } from 'react';
import './globals.css';
import { AnalyticsConsent } from '@/components/analytics/AnalyticsConsent';
import { GoogleAnalytics } from '@/components/analytics/GoogleAnalytics';
import { SiteFooter } from '@/components/SiteFooter';
import { SiteHeader } from '@/components/SiteHeader';
import { absoluteUrl, brand, isProductionSite, siteUrl } from '@/lib/site';

const manrope = Manrope({
  subsets: ['latin'],
  variable: '--font-manrope',
  display: 'swap',
  weight: ['400', '500', '600', '700'],
});

const instrumentSerif = Instrument_Serif({
  subsets: ['latin'],
  variable: '--font-instrument',
  display: 'swap',
  weight: '400',
  style: ['normal', 'italic'],
});

export const metadata: Metadata = {
  metadataBase: isProductionSite ? new URL(siteUrl) : undefined,
  title: {
    default: `${brand.name} — Your documents, handled. Offline PDF, text & image tools for Android`,
    template: `%s · ${brand.name}`,
  },
  description: brand.description,
  openGraph: {
    title: `${brand.name} — Your documents, handled.`,
    description: brand.description,
    type: 'website',
    url: absoluteUrl('/'),
    images: absoluteUrl('/images/app/home/home-dashboard.jpg')
      ? [{ url: absoluteUrl('/images/app/home/home-dashboard.jpg')! }]
      : undefined,
  },
  twitter: {
    card: 'summary_large_image',
    title: `${brand.name} — Your documents, handled.`,
    description: brand.description,
  },
  robots: isProductionSite
    ? { index: true, follow: true }
    : { index: false, follow: false },
  alternates: absoluteUrl('/')
    ? { canonical: absoluteUrl('/') }
    : undefined,
};

export default function RootLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en" className={`${manrope.variable} ${instrumentSerif.variable}`}>
      <body>
        <Suspense fallback={null}>
          <GoogleAnalytics />
        </Suspense>
        <SiteHeader />
        <main>{children}</main>
        <SiteFooter />
        <AnalyticsConsent />
      </body>
    </html>
  );
}

import type { Metadata } from 'next';
import { Instrument_Serif, Manrope } from 'next/font/google';
import { Suspense } from 'react';
import './globals.css';
import { AnalyticsConsent } from '@/components/analytics/AnalyticsConsent';
import { GoogleAnalytics } from '@/components/analytics/GoogleAnalytics';
import { CursorGlow } from '@/components/CursorGlow';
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
  icons: {
    icon: [{ url: '/brand/icon-512.png', type: 'image/png' }],
    apple: [{ url: '/brand/icon-512.png' }],
  },
  openGraph: {
    title: `${brand.name} — Your documents, handled.`,
    description: brand.description,
    type: 'website',
    url: absoluteUrl('/'),
    images: absoluteUrl('/images/app/home/home-workspaces.jpg')
      ? [
          {
            url: absoluteUrl('/images/app/home/home-workspaces.jpg')!,
            width: 1080,
            height: 1920,
            alt: 'SnapText Android app with PDF, Text and Image workspaces',
          },
        ]
      : undefined,
  },
  twitter: {
    card: 'summary_large_image',
    title: `${brand.name} — Your documents, handled.`,
    description: brand.description,
    images: absoluteUrl('/images/app/home/home-workspaces.jpg')
      ? [absoluteUrl('/images/app/home/home-workspaces.jpg')!]
      : undefined,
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
        <div className="page-atmosphere" aria-hidden="true" />
        <CursorGlow />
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

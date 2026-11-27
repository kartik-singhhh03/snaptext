import type { Metadata } from 'next';
import './globals.css';
import { SiteFooter } from '@/components/SiteFooter';
import { SiteHeader } from '@/components/SiteHeader';
import { absoluteUrl, brand, isProductionSite, siteUrl } from '@/lib/site';

export const metadata: Metadata = {
  metadataBase: isProductionSite ? new URL(siteUrl) : undefined,
  title: {
    default: `${brand.name} — OCR Scanner for Android`,
    template: `%s · ${brand.name}`,
  },
  description: brand.description,
  openGraph: {
    title: brand.name,
    description: brand.description,
    type: 'website',
    url: absoluteUrl('/'),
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
    <html lang="en">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link
          rel="preconnect"
          href="https://fonts.gstatic.com"
          crossOrigin="anonymous"
        />
        <link
          href="https://fonts.googleapis.com/css2?family=Instrument+Serif:ital@0;1&family=Manrope:wght@400;500;600;700&display=swap"
          rel="stylesheet"
        />
      </head>
      <body>
        <SiteHeader />
        <main>{children}</main>
        <SiteFooter />
      </body>
    </html>
  );
}

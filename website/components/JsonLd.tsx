import { brand, isProductionSite, playStoreUrl, siteUrl } from '@/lib/site';

export function SoftwareApplicationJsonLd() {
  if (!isProductionSite) return null;
  const data = {
    '@context': 'https://schema.org',
    '@type': 'SoftwareApplication',
    name: brand.name,
    operatingSystem: 'Android',
    applicationCategory: 'UtilitiesApplication',
    description: brand.description,
    url: siteUrl,
    offers: {
      '@type': 'Offer',
      price: '0',
      priceCurrency: 'USD',
      description: 'Free app with optional SnapText Pro subscription',
    },
    ...(playStoreUrl ? { installUrl: playStoreUrl } : {}),
  };
  return (
    <script
      type="application/ld+json"
      dangerouslySetInnerHTML={{ __html: JSON.stringify(data) }}
    />
  );
}

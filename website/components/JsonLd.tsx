import { brand, isProductionSite, officialPlayListingUrl, siteUrl } from '@/lib/site';
import type { SimplePage } from '@/lib/pages';

function JsonLdScript({ data }: { data: Record<string, unknown> }) {
  return (
    <script
      type="application/ld+json"
      dangerouslySetInnerHTML={{ __html: JSON.stringify(data) }}
    />
  );
}

export function OrganizationJsonLd() {
  if (!isProductionSite) return null;
  return (
    <JsonLdScript
      data={{
        '@context': 'https://schema.org',
        '@type': 'Organization',
        name: brand.name,
        url: siteUrl,
        description: brand.description,
        sameAs: [officialPlayListingUrl],
      }}
    />
  );
}

export function WebSiteJsonLd() {
  if (!isProductionSite) return null;
  return (
    <JsonLdScript
      data={{
        '@context': 'https://schema.org',
        '@type': 'WebSite',
        name: brand.name,
        url: siteUrl,
        description: brand.description,
        inLanguage: 'en',
        publisher: {
          '@type': 'Organization',
          name: brand.name,
          url: siteUrl,
        },
      }}
    />
  );
}

/**
 * SoftwareApplication without invented ratings/review counts.
 * Offers describe freemium availability; do not fabricate AggregateRating.
 */
export function SoftwareApplicationJsonLd() {
  if (!isProductionSite) return null;
  return (
    <JsonLdScript
      data={{
        '@context': 'https://schema.org',
        '@type': 'SoftwareApplication',
        name: brand.name,
        operatingSystem: 'Android',
        applicationCategory: 'UtilitiesApplication',
        description: brand.description,
        url: siteUrl,
        downloadUrl: officialPlayListingUrl,
        offers: {
          '@type': 'Offer',
          price: '0',
          priceCurrency: 'USD',
          description:
            'Free Android app with optional SnapText Pro subscription. Public install availability depends on current Play release state.',
        },
      }}
    />
  );
}

export function BreadcrumbJsonLd({
  items,
}: {
  items: Array<{ name: string; path: string }>;
}) {
  if (!isProductionSite) return null;
  return (
    <JsonLdScript
      data={{
        '@context': 'https://schema.org',
        '@type': 'BreadcrumbList',
        itemListElement: items.map((item, index) => ({
          '@type': 'ListItem',
          position: index + 1,
          name: item.name,
          item: `${siteUrl}${item.path}`,
        })),
      }}
    />
  );
}

export function ArticleJsonLd({
  page,
  path,
}: {
  page: SimplePage;
  path: string;
}) {
  if (!isProductionSite) return null;
  return (
    <JsonLdScript
      data={{
        '@context': 'https://schema.org',
        '@type': 'Article',
        headline: page.heading,
        description: page.description,
        dateModified: page.reviewedOn || '2026-11-29',
        datePublished: page.reviewedOn || '2026-11-29',
        inLanguage: 'en',
        mainEntityOfPage: `${siteUrl}${path}`,
        author: {
          '@type': 'Organization',
          name: brand.name,
        },
        publisher: {
          '@type': 'Organization',
          name: brand.name,
          url: siteUrl,
        },
      }}
    />
  );
}

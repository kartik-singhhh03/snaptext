import type { MetadataRoute } from 'next';
import { featurePages, guidePages } from '@/lib/pages';
import { isProductionSite, siteUrl } from '@/lib/site';

export const dynamic = 'force-static';

export default function sitemap(): MetadataRoute.Sitemap {
  if (!isProductionSite) {
    return [];
  }
  const paths = [
    '/',
    '/pricing/',
    '/how-it-works/',
    '/guides/',
    '/privacy/',
    '/terms/',
    '/support/',
    ...featurePages.map((p) => `/features/${p.slug}/`),
    ...guidePages.map((p) => `/guides/${p.slug}/`),
  ];
  return paths.map((path) => ({
    url: `${siteUrl}${path}`,
    lastModified: new Date(),
  }));
}

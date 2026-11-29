import type { MetadataRoute } from 'next';
import { assertAbsoluteProductionUrl } from '@/lib/seo';
import { getIndexableSitemapPaths } from '@/lib/sitemapEntries';
import { isProductionSite, siteUrl } from '@/lib/site';

export const dynamic = 'force-static';

/**
 * Production sitemap for genuine public, indexable, canonical pages only.
 * Preview / unset SITE_URL builds intentionally emit an empty sitemap.
 */
export default function sitemap(): MetadataRoute.Sitemap {
  if (!isProductionSite || !siteUrl) {
    return [];
  }

  return getIndexableSitemapPaths().map((entry) => ({
    url: assertAbsoluteProductionUrl(siteUrl, entry.path),
    lastModified: entry.lastModified,
    changeFrequency: entry.changeFrequency,
    priority: entry.priority,
  }));
}

import type { MetadataRoute } from 'next';
import { isProductionSite, siteUrl } from '@/lib/site';

export const dynamic = 'force-static';

/**
 * Production robots.txt:
 * - Allow public crawling (including CSS/JS/images needed for rendering)
 * - Do not globally disallow Googlebot
 * - Point crawlers at the canonical sitemap
 *
 * Preview / unset SITE_URL builds disallow indexing to avoid leaking draft hosts.
 */
export default function robots(): MetadataRoute.Robots {
  if (!isProductionSite || !siteUrl) {
    return {
      rules: {
        userAgent: '*',
        disallow: '/',
      },
    };
  }

  return {
    rules: [
      {
        userAgent: '*',
        allow: '/',
      },
    ],
    sitemap: `${siteUrl}/sitemap.xml`,
    host: siteUrl.replace(/^https?:\/\//, ''),
  };
}

import type { MetadataRoute } from 'next';
import { featurePages, guidePages } from '@/lib/pages';
import { pageLastModified } from '@/lib/seo';
import { isProductionSite, siteUrl } from '@/lib/site';

export const dynamic = 'force-static';

function lastModifiedFor(path: string): Date {
  const iso = pageLastModified[path];
  if (iso) return new Date(`${iso}T00:00:00.000Z`);
  if (path.startsWith('/guides/')) {
    const slug = path.replace(/^\/guides\//, '').replace(/\/$/, '');
    const guide = guidePages.find((g) => g.slug === slug);
    if (guide?.reviewedOn) return new Date(`${guide.reviewedOn}T00:00:00.000Z`);
  }
  if (path.startsWith('/features/')) {
    return new Date('2026-11-20T00:00:00.000Z');
  }
  return new Date('2026-11-29T00:00:00.000Z');
}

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
    '/advertise/',
    '/pdf-tools/',
    '/text-tools/',
    '/image-tools/',
    '/student-tools/',
    ...featurePages.map((p) => `/features/${p.slug}/`),
    ...guidePages.map((p) => `/guides/${p.slug}/`),
  ];

  return paths.map((path) => ({
    url: `${siteUrl}${path}`,
    lastModified: lastModifiedFor(path),
    changeFrequency: path === '/' || path.endsWith('-tools/') ? 'weekly' : 'monthly',
    priority: path === '/' ? 1 : path.endsWith('-tools/') || path === '/guides/' ? 0.8 : 0.6,
  }));
}

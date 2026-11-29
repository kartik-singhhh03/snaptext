import { featurePages, guidePages } from '@/lib/pages';
import {
  pageLastModified,
  parseSeoIsoDate,
  staticIndexablePaths,
} from '@/lib/seo';

export type SitemapPathEntry = {
  path: string;
  lastModified: Date;
  changeFrequency: 'weekly' | 'monthly';
  priority: number;
};

function lastModifiedFor(path: string): Date {
  const staticDate = pageLastModified[path];
  if (staticDate) return parseSeoIsoDate(staticDate);

  if (path.startsWith('/guides/')) {
    const slug = path.replace(/^\/guides\//, '').replace(/\/$/, '');
    const guide = guidePages.find((g) => g.slug === slug);
    if (guide?.reviewedOn) return parseSeoIsoDate(guide.reviewedOn);
  }

  if (path.startsWith('/features/')) {
    const slug = path.replace(/^\/features\//, '').replace(/\/$/, '');
    const feature = featurePages.find((f) => f.slug === slug);
    if (feature?.reviewedOn) return parseSeoIsoDate(feature.reviewedOn);
    return parseSeoIsoDate('2026-11-20');
  }

  return parseSeoIsoDate('2026-11-29');
}

function changeFrequencyFor(path: string): 'weekly' | 'monthly' {
  if (path === '/' || path.endsWith('-tools/')) return 'weekly';
  return 'monthly';
}

function priorityFor(path: string): number {
  if (path === '/') return 1;
  if (path.endsWith('-tools/') || path === '/guides/') return 0.8;
  if (path.startsWith('/guides/') || path.startsWith('/features/')) return 0.7;
  return 0.6;
}

/**
 * Single source of truth for sitemap paths.
 * Built only from real static routes + published feature/guide slugs.
 */
export function getIndexableSitemapPaths(): SitemapPathEntry[] {
  const paths = [
    ...staticIndexablePaths,
    ...featurePages.map((p) => '/features/' + p.slug + '/'),
    ...guidePages.map((p) => '/guides/' + p.slug + '/'),
  ];

  const deduped = Array.from(new Set(paths));
  deduped.sort((a, b) => {
    if (a === '/') return -1;
    if (b === '/') return 1;
    return a.localeCompare(b);
  });

  return deduped.map((path) => ({
    path,
    lastModified: lastModifiedFor(path),
    changeFrequency: changeFrequencyFor(path),
    priority: priorityFor(path),
  }));
}

/**
 * Shared SEO host/date helpers.
 * Keep this module free of page-catalog imports so client components that
 * import `@/lib/site` do not pull the full content catalog into the browser bundle.
 */

/**
 * Stable last-modified dates for static sitemap entries.
 * Update a date only when that URL's content meaningfully changes.
 */
export const pageLastModified: Record<string, string> = {
  '/': '2026-11-29',
  '/pricing/': '2026-11-29',
  '/how-it-works/': '2026-11-20',
  '/guides/': '2026-11-29',
  '/privacy/': '2026-11-29',
  '/terms/': '2026-11-29',
  '/support/': '2026-11-20',
  '/advertise/': '2026-11-20',
  '/pdf-tools/': '2026-11-29',
  '/text-tools/': '2026-11-29',
  '/image-tools/': '2026-11-29',
  '/student-tools/': '2026-11-29',
};

/** Canonical production host until a custom domain is officially configured. */
export const PRODUCTION_SITE_URL = 'https://snaptext-xi.vercel.app';

/**
 * Static public App Router pages that should be indexable.
 * Keep in sync with real app route page.tsx files (non-dynamic).
 */
export const staticIndexablePaths = [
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
] as const;

export function resolveSiteUrl(): string {
  const fromEnv = (process.env.NEXT_PUBLIC_SITE_URL || '').replace(/\/$/, '');
  if (fromEnv) return fromEnv;
  // On Vercel production builds, fall back to the known canonical host.
  if (process.env.VERCEL_ENV === 'production') {
    return PRODUCTION_SITE_URL;
  }
  return '';
}

export function parseSeoIsoDate(iso: string): Date {
  return new Date(iso + 'T00:00:00.000Z');
}

/** Ensure sitemap/robots absolute URLs stay on an HTTPS host. */
export function assertAbsoluteProductionUrl(baseUrl: string, path: string): string {
  const normalizedBase = baseUrl.replace(/\/$/, '');
  if (!normalizedBase.startsWith('https://')) {
    throw new Error('Sitemap base URL must be HTTPS: ' + normalizedBase);
  }
  const normalizedPath = path.startsWith('/') ? path : '/' + path;
  return normalizedBase + normalizedPath;
}

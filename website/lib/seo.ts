/**
 * Stable last-modified dates for sitemap entries.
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

export const PRODUCTION_SITE_URL = 'https://snaptext-xi.vercel.app';

export function resolveSiteUrl(): string {
  const fromEnv = (process.env.NEXT_PUBLIC_SITE_URL || '').replace(/\/$/, '');
  if (fromEnv) return fromEnv;
  // On Vercel production builds, fall back to the known canonical host.
  if (process.env.VERCEL_ENV === 'production') {
    return PRODUCTION_SITE_URL;
  }
  return '';
}

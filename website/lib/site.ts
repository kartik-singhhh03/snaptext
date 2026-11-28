export const brand = {
  name: 'SnapText',
  tagline: "Don't just scan. Be sure.",
  description:
    'Turn document photos into editable text, review the result, and export TXT or PDF with the SnapText Android app. OCR runs on your device.',
};

/** Empty string means preview / not configured — do not invent a domain. */
export const siteUrl = (process.env.NEXT_PUBLIC_SITE_URL || '').replace(/\/$/, '');

/**
 * Public support mailbox for Play / AdMob / site contact.
 * Override with NEXT_PUBLIC_SUPPORT_EMAIL when a different address is preferred.
 */
export const defaultSupportEmail = 'contactsweatandcode@gmail.com';

export const supportEmail =
  process.env.NEXT_PUBLIC_SUPPORT_EMAIL || defaultSupportEmail;

/** Official Tally launch waitlist embed (form GelQo2). */
export const tallyWaitlistEmbedUrl =
  'https://tally.so/embed/GelQo2?alignLeft=1&hideTitle=1&transparentBackground=1&dynamicHeight=1';

/** Public Play Store listing when available. Empty = coming soon CTA. */
export const playStoreUrl = process.env.NEXT_PUBLIC_PLAY_STORE_URL || '';

/**
 * Optional closed-testing / beta opt-in URL.
 * Used as a secondary CTA target when the public listing is not live yet.
 */
export const closedTestingUrl =
  process.env.NEXT_PUBLIC_CLOSED_TESTING_URL || '';

/** ISO date for Privacy / Terms “last updated” lines. */
export const legalLastUpdated = '28 November 2026';

/**
 * Optional legal entity name for Play Console / contracts.
 * Leave empty until the publisher’s formal name is confirmed — do not invent one.
 */
export const publisherLegalName =
  process.env.NEXT_PUBLIC_PUBLISHER_LEGAL_NAME || '';

export const isProductionSite = siteUrl.startsWith('https://');

export function absoluteUrl(path: string): string | undefined {
  if (!isProductionSite) return undefined;
  const p = path.startsWith('/') ? path : `/${path}`;
  return `${siteUrl}${p}`;
}

export const pricing = {
  usd: { monthly: 1.99, annual: 14.99, monthlyLabel: '$1.99', annualLabel: '$14.99' },
  inr: { monthly: 99, annual: 699, monthlyLabel: '₹99', annualLabel: '₹699' },
} as const;

export function savings(currency: 'usd' | 'inr') {
  const p = pricing[currency];
  const yearIfMonthly = p.monthly * 12;
  const saved = yearIfMonthly - p.annual;
  const pct = Math.round((saved / yearIfMonthly) * 1000) / 10;
  return { yearIfMonthly, saved, pct };
}

/** Primary floating-nav links (desktop center / mobile menu). */
export const nav = [
  { href: '/#how-it-works', label: 'How it works' },
  { href: '/#features', label: 'Features' },
  { href: '/guides/', label: 'Guides' },
  { href: '/pricing/', label: 'Pricing' },
  { href: '/support/', label: 'Support' },
] as const;

export const footerProduct = [
  { href: '/#features', label: 'Features' },
  { href: '/how-it-works/', label: 'How it works' },
  { href: '/pricing/', label: 'Pricing' },
  { href: '/guides/', label: 'Guides' },
] as const;

export const footerResources = [
  { href: '/support/', label: 'Support' },
  { href: '/#faq', label: 'FAQ' },
  { href: '/#waitlist', label: 'Waitlist' },
  { href: `mailto:${supportEmail}`, label: 'Contact' },
] as const;

export const footerLegal = [
  { href: '/privacy/', label: 'Privacy policy' },
  { href: '/terms/', label: 'Terms of use' },
] as const;

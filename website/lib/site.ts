export const brand = {
  name: 'SnapText',
  tagline: "Don't just scan. Be sure.",
  description:
    'Turn document photos into editable text, review the result, and export TXT or PDF with the SnapText Android app.',
};

/** Empty string means preview / not configured — do not invent a domain. */
export const siteUrl = (process.env.NEXT_PUBLIC_SITE_URL || '').replace(/\/$/, '');

/**
 * Public support mailbox for Play / AdMob / site contact.
 * Override with NEXT_PUBLIC_SUPPORT_EMAIL when a different address is preferred.
 */
export const defaultSupportEmail = 'kartiksingh37193@gmail.com';

export const supportEmail =
  process.env.NEXT_PUBLIC_SUPPORT_EMAIL || defaultSupportEmail;
export const playStoreUrl = process.env.NEXT_PUBLIC_PLAY_STORE_URL || '';

/** ISO date for Privacy / Terms “last updated” lines. */
export const legalLastUpdated = '27 November 2026';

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

export const nav = [
  { href: '/features/document-scanner/', label: 'Scanner' },
  { href: '/features/image-to-text/', label: 'Image to text' },
  { href: '/pricing/', label: 'Pricing' },
  { href: '/guides/', label: 'Guides' },
  { href: '/support/', label: 'Support' },
];

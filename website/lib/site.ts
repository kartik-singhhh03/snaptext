import { resolveSiteUrl } from '@/lib/seo';

export const brand = {
  name: 'SnapText',
  tagline: 'Your documents, handled.',
  description:
    'Scan, edit, organize and prepare PDFs, text and images — all from one simple mobile workspace. Core document processing is designed to run on your device.',
};

/** Empty string means preview / not configured — do not invent a domain. */
export const siteUrl = resolveSiteUrl();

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

/** Official Google Play listing page for the app package. */
export const officialPlayListingUrl =
  'https://play.google.com/store/apps/details?id=com.snaptext.snaptext';

/** Public Play Store listing when available. Empty = coming soon CTA. */
export const playStoreUrl = process.env.NEXT_PUBLIC_PLAY_STORE_URL || '';

/**
 * Closed-testing / beta opt-in URL.
 * Prefer env override; fall back to the verified Play Console tester URL.
 * Never reuse the public listing URL as a closed-test opt-in.
 */
export const defaultClosedTestingUrl =
  'https://play.google.com/apps/testing/com.snaptext.snaptext';

export const closedTestingUrl =
  process.env.NEXT_PUBLIC_CLOSED_TESTING_URL || defaultClosedTestingUrl;

/** Founder / developer public profiles (exact URLs provided by the owner). */
export const founder = {
  name: 'Kartik Singh',
  role: 'Independent developer building practical, privacy-conscious document tools.',
  linkedinUrl: 'https://www.linkedin.com/in/kartik-singh-879b6b288/',
  xUrl: 'https://x.com/kartik_singhhh',
} as const;

/** Product Hunt announcement — no live launch URL yet. */
export const productHunt = {
  comingSoon: true,
  label: 'Coming soon on Product Hunt',
  url: process.env.NEXT_PUBLIC_PRODUCT_HUNT_URL || '',
} as const;

/** ISO date for Privacy / Terms “last updated” lines. */
export const legalLastUpdated = '29 November 2026';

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
  { href: '/pdf-tools/', label: 'PDF Tools' },
  { href: '/text-tools/', label: 'Text Tools' },
  { href: '/image-tools/', label: 'Image Tools' },
  { href: '/student-tools/', label: 'Student tools' },
  { href: '/guides/', label: 'Guides' },
  { href: '/pricing/', label: 'Pricing' },
] as const;

export const footerProduct = [
  { href: '/pdf-tools/', label: 'PDF Workspace' },
  { href: '/text-tools/', label: 'Text Workspace' },
  { href: '/image-tools/', label: 'Image Workspace' },
  { href: '/student-tools/', label: 'Student workflows' },
  { href: '/pricing/', label: 'Pricing' },
] as const;

export const footerResources = [
  { href: '/guides/', label: 'Guides' },
  { href: '/support/', label: 'Support' },
  { href: '/advertise/', label: 'Advertise' },
  { href: '/#faq', label: 'FAQ' },
  { href: '/#waitlist', label: 'Waitlist' },
  { href: `mailto:${supportEmail}`, label: 'Contact' },
] as const;

export const footerLegal = [
  { href: '/privacy/', label: 'Privacy policy' },
  { href: '/terms/', label: 'Terms of use' },
] as const;

/** Screenshot + caption catalogue used by the marketing site. */
export const appScreenshots = {
  homeDashboard: {
    src: '/images/app/home/home-dashboard.jpg',
    alt: 'SnapText home screen with Scan Document, Open files, and quick actions',
    width: 1080,
    height: 1920,
  },
  homeWorkspaces: {
    src: '/images/app/home/home-workspaces.jpg',
    alt: 'SnapText home workspaces for PDF, Text and Image tools',
    width: 1080,
    height: 1920,
  },
  homeRecentAd: {
    src: '/images/app/home/home-recent-ad.jpg',
    alt: 'SnapText recent documents empty state with Home advertising slot',
    width: 1080,
    height: 1920,
  },
  pdfWorkspace: {
    src: '/images/app/pdf/pdf-workspace.jpg',
    alt: 'PDF Workspace listing merge, split, organize, compress and convert tools',
    width: 1080,
    height: 1920,
  },
  textWorkspace: {
    src: '/images/app/text/text-workspace.jpg',
    alt: 'Text Workspace listing clean text, find and replace, formatter and PDF tools',
    width: 1080,
    height: 1920,
  },
  imageWorkspace: {
    src: '/images/app/image/image-workspace.jpg',
    alt: 'Image Workspace listing compress, resize, convert, crop, adjustments and background remover',
    width: 1080,
    height: 1920,
  },
  backgroundRemover: {
    src: '/images/app/image/background-remover.jpg',
    alt: 'Background remover editor with erase, restore, brush size and undo controls',
    width: 1080,
    height: 1920,
  },
} as const;

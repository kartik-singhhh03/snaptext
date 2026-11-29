import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import { PlayCta, WaitlistCta } from '@/components/CtaButton';
import { BreadcrumbJsonLd } from '@/components/JsonLd';
import { absoluteUrl } from '@/lib/site';
import { featurePages } from '@/lib/pages';

export function generateStaticParams() {
  return featurePages.map((p) => ({ slug: p.slug }));
}

export function generateMetadata({
  params,
}: {
  params: Promise<{ slug: string }>;
}): Promise<Metadata> {
  return params.then(({ slug }) => {
    const page = featurePages.find((p) => p.slug === slug);
    if (!page) return {};
    const path = `/features/${page.slug}/`;
    const canonical = absoluteUrl(path);
    return {
      title: page.title,
      description: page.description,
      alternates: canonical ? { canonical } : undefined,
      openGraph: {
        title: page.title,
        description: page.description,
        url: canonical,
      },
    };
  });
}

export default async function FeaturePage({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  const page = featurePages.find((p) => p.slug === slug);
  if (!page) notFound();
  const path = `/features/${page.slug}/`;

  return (
    <section className="section">
      <BreadcrumbJsonLd
        items={[
          { name: 'Home', path: '/' },
          { name: page.title, path },
        ]}
      />
      <div className="wrap prose">
        <nav className="breadcrumbs" aria-label="Breadcrumb">
          <a href="/">Home</a> / Features / {page.title}
        </nav>
        <h1>{page.heading}</h1>
        {page.paragraphs.map((p) => (
          <p key={p}>{p}</p>
        ))}
        {page.bullets ? (
          <ul>
            {page.bullets.map((b) => (
              <li key={b}>{b}</li>
            ))}
          </ul>
        ) : null}
        {page.relatedLinks?.length ? (
          <>
            <h2>Related pages</h2>
            <ul>
              {page.relatedLinks.map((link) => (
                <li key={link.href}>
                  <AnalyticsLink
                    href={link.href}
                    eventName="feature_page_cta_click"
                    ctaLocation={`feature_${page.slug}`}
                    featureName={page.slug}
                  >
                    {link.label}
                  </AnalyticsLink>
                </li>
              ))}
            </ul>
          </>
        ) : null}
        <div className="cta-row">
          <WaitlistCta
            label="Join the waitlist"
            ctaLocation={`feature_${page.slug}`}
          />
          <PlayCta
            className="btn btn-ghost"
            ctaLocation={`feature_${page.slug}`}
          />
        </div>
      </div>
    </section>
  );
}

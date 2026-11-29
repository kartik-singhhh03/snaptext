import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { GuideScrollTracker } from '@/components/analytics/GuideScrollTracker';
import { AnalyticsLink } from '@/components/analytics/AnalyticsLink';
import { PlayCta, WaitlistCta } from '@/components/CtaButton';
import { ArticleJsonLd, BreadcrumbJsonLd } from '@/components/JsonLd';
import { absoluteUrl } from '@/lib/site';
import { guidePages } from '@/lib/pages';

export function generateStaticParams() {
  return guidePages.map((p) => ({ slug: p.slug }));
}

export function generateMetadata({
  params,
}: {
  params: Promise<{ slug: string }>;
}): Promise<Metadata> {
  return params.then(({ slug }) => {
    const page = guidePages.find((p) => p.slug === slug);
    if (!page) return {};
    const path = `/guides/${page.slug}/`;
    const canonical = absoluteUrl(path);
    return {
      title: page.title,
      description: page.description,
      alternates: canonical ? { canonical } : undefined,
      openGraph: {
        title: page.title,
        description: page.description,
        type: 'article',
        url: canonical,
      },
    };
  });
}

export default async function GuidePage({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  const page = guidePages.find((p) => p.slug === slug);
  if (!page) notFound();
  const path = `/guides/${page.slug}/`;

  return (
    <section className="section">
      <GuideScrollTracker guideName={page.slug} />
      <ArticleJsonLd page={page} path={path} />
      <BreadcrumbJsonLd
        items={[
          { name: 'Home', path: '/' },
          { name: 'Guides', path: '/guides/' },
          { name: page.title, path },
        ]}
      />
      <div className="wrap prose">
        <nav className="breadcrumbs" aria-label="Breadcrumb">
          <a href="/">Home</a> / <a href="/guides/">Guides</a> / {page.title}
        </nav>
        <h1>{page.heading}</h1>
        {page.audience ? (
          <p className="muted">
            Who this is for: {page.audience}
            {page.reviewedOn ? ` · Reviewed ${page.reviewedOn}` : ''}
          </p>
        ) : null}

        {page.paragraphs.map((p) => (
          <p key={p}>{p}</p>
        ))}

        {page.bullets?.length ? (
          <>
            <h2>Quick checklist</h2>
            <ul>
              {page.bullets.map((item) => (
                <li key={item}>{item}</li>
              ))}
            </ul>
          </>
        ) : null}

        {page.faqs?.length ? (
          <>
            <h2>Common questions</h2>
            {page.faqs.map((faq) => (
              <div key={faq.question}>
                <h3>{faq.question}</h3>
                <p>{faq.answer}</p>
              </div>
            ))}
          </>
        ) : null}

        {page.relatedLinks?.length ? (
          <>
            <h2>Related tools and guides</h2>
            <ul>
              {page.relatedLinks.map((link) => (
                <li key={link.href}>
                  <AnalyticsLink
                    href={link.href}
                    eventName="feature_guide_click"
                    ctaLocation={`guide_${page.slug}`}
                    featureName={page.slug}
                  >
                    {link.label}
                  </AnalyticsLink>
                </li>
              ))}
            </ul>
          </>
        ) : null}

        <h2>Try SnapText</h2>
        <p>
          SnapText is an Android app with connected PDF, Text and Image
          workspaces. Core document processing is designed to happen on your
          device. Advertising, purchases and certain technical services may
          process their own information as described in the Privacy Policy.
        </p>
        <div className="cta-row">
          <WaitlistCta
            label="Join the waitlist"
            ctaLocation={`guide_${page.slug}`}
          />
          <PlayCta
            className="btn btn-ghost"
            ctaLocation={`guide_${page.slug}`}
          />
        </div>
      </div>
    </section>
  );
}

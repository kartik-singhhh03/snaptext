import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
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
    return {
      title: page.title,
      description: page.description,
      alternates: absoluteUrl(path) ? { canonical: absoluteUrl(path) } : undefined,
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

  return (
    <section className="section">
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
      </div>
    </section>
  );
}

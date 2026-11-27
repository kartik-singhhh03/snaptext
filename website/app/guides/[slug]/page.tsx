import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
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
    return {
      title: page.title,
      description: page.description,
      alternates: absoluteUrl(path) ? { canonical: absoluteUrl(path) } : undefined,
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

  return (
    <section className="section">
      <div className="wrap prose">
        <nav className="breadcrumbs" aria-label="Breadcrumb">
          <a href="/">Home</a> / <a href="/guides/">Guides</a> / {page.title}
        </nav>
        <h1>{page.heading}</h1>
        {page.paragraphs.map((p) => (
          <p key={p}>{p}</p>
        ))}
      </div>
    </section>
  );
}

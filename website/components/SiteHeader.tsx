import Link from 'next/link';
import { brand, nav } from '@/lib/site';

export function SiteHeader() {
  return (
    <header className="site-header">
      <div className="wrap inner">
        <Link className="brand" href="/">
          {brand.name}
        </Link>
        <nav className="nav" aria-label="Primary">
          {nav.map((item) => (
            <Link key={item.href} href={item.href}>
              {item.label}
            </Link>
          ))}
        </nav>
      </div>
    </header>
  );
}

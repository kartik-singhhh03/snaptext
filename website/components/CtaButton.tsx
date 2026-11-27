import { playStoreUrl } from '@/lib/site';

export function PlayCta({ className = 'btn btn-primary' }: { className?: string }) {
  if (!playStoreUrl) {
    return (
      <span className={className} aria-disabled="true">
        Coming soon on Google Play
      </span>
    );
  }
  return (
    <a className={className} href={playStoreUrl} rel="noopener noreferrer">
      Get it on Google Play
    </a>
  );
}

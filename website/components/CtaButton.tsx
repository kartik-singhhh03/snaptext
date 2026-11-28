import { closedTestingUrl, playStoreUrl } from '@/lib/site';

type PlayCtaProps = {
  className?: string;
  comingSoonLabel?: string;
  liveLabel?: string;
};

/**
 * Primary store CTA.
 * - Uses NEXT_PUBLIC_PLAY_STORE_URL when the public listing is live.
 * - Falls back to NEXT_PUBLIC_CLOSED_TESTING_URL for beta opt-in.
 * - Otherwise renders a truthful disabled “Coming soon” control.
 */
export function PlayCta({
  className = 'btn btn-primary',
  comingSoonLabel = 'Coming soon on Google Play',
  liveLabel = 'Get it on Google Play',
}: PlayCtaProps) {
  if (playStoreUrl) {
    return (
      <a className={className} href={playStoreUrl} rel="noopener noreferrer">
        {liveLabel}
      </a>
    );
  }

  if (closedTestingUrl) {
    return (
      <a className={className} href={closedTestingUrl} rel="noopener noreferrer">
        Join closed testing
      </a>
    );
  }

  return (
    <span className={`${className} is-disabled`} aria-disabled="true">
      {comingSoonLabel}
    </span>
  );
}

/** Navbar / mobile primary CTA — join the launch waitlist until Play is live. */
export function NavCta({ className = 'btn btn-primary' }: { className?: string }) {
  if (playStoreUrl) {
    return (
      <a className={className} href={playStoreUrl} rel="noopener noreferrer">
        Get SnapText
      </a>
    );
  }

  return (
    <a className={className} href="/#waitlist">
      Join waitlist
    </a>
  );
}

export function WaitlistCta({
  className = 'btn btn-primary',
  label = 'Join the waitlist',
}: {
  className?: string;
  label?: string;
}) {
  return (
    <a className={className} href="/#waitlist">
      {label}
    </a>
  );
}

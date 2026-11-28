'use client';

import {
  useEffect,
  useRef,
  type CSSProperties,
  type ElementType,
  type ReactNode,
} from 'react';

type RevealProps = {
  children: ReactNode;
  className?: string;
  as?: ElementType;
  delayMs?: number;
  variant?: 'fade' | 'scale';
  /** Skip IO and animate in on mount (above-the-fold). */
  immediate?: boolean;
};

export function Reveal({
  children,
  className = '',
  as: Tag = 'div',
  delayMs = 0,
  variant = 'fade',
  immediate = false,
}: RevealProps) {
  const ref = useRef<HTMLElement | null>(null);

  useEffect(() => {
    const node = ref.current;
    if (!node) return;

    const reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (reduce || immediate) {
      node.classList.add('is-visible');
      return;
    }

    // Hide only after mount so SSR/first paint stays readable.
    node.classList.add('reveal-pending');

    const show = () => {
      node.classList.add('is-visible');
      observer.disconnect();
    };

    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) show();
        }
      },
      { threshold: 0.12, rootMargin: '0px 0px -6% 0px' },
    );

    observer.observe(node);

    // Catch elements already in view on first frame.
    const rect = node.getBoundingClientRect();
    if (rect.top < window.innerHeight * 0.92 && rect.bottom > 0) {
      show();
    }

    return () => observer.disconnect();
  }, [immediate]);

  const classes = [
    variant === 'scale' ? 'reveal-scale' : 'reveal',
    className,
  ]
    .filter(Boolean)
    .join(' ');

  const style = {
    '--delay': `${delayMs}ms`,
  } as CSSProperties;

  return (
    <Tag ref={ref} className={classes} style={style}>
      {children}
    </Tag>
  );
}

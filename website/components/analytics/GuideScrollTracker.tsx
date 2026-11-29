'use client';

import { useEffect, useRef } from 'react';
import { trackGuideScrollDepth } from '@/lib/analytics/events';

export function GuideScrollTracker({ guideName }: { guideName: string }) {
  const fired = useRef(new Set<number>());

  useEffect(() => {
    const onScroll = () => {
      const scrollTop = window.scrollY;
      const viewportHeight = window.innerHeight;
      const documentHeight = document.documentElement.scrollHeight;
      const maxScrollable = Math.max(documentHeight - viewportHeight, 1);
      const percent = Math.round((scrollTop / maxScrollable) * 100);

      [50, 90].forEach((depth) => {
        if (percent >= depth && !fired.current.has(depth)) {
          fired.current.add(depth);
          trackGuideScrollDepth({ guideName, scrollDepth: depth });
        }
      });
    };

    onScroll();
    window.addEventListener('scroll', onScroll, { passive: true });
    return () => window.removeEventListener('scroll', onScroll);
  }, [guideName]);

  return null;
}

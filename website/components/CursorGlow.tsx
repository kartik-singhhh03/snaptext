'use client';

import { useEffect } from 'react';

/**
 * Ambient pointer spotlight. Updates CSS variables only — no React re-renders.
 * Disabled for touch-only devices and prefers-reduced-motion.
 */
export function CursorGlow() {
  useEffect(() => {
    const root = document.documentElement;
    const finePointer = window.matchMedia('(pointer: fine)').matches;
    const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (!finePointer || reduceMotion) {
      root.classList.remove('has-cursor-glow');
      return;
    }

    root.classList.add('has-cursor-glow');
    let frame = 0;
    let pendingX = 0;
    let pendingY = 0;
    let visible = false;

    const flush = () => {
      frame = 0;
      root.style.setProperty('--glow-x', `${pendingX}px`);
      root.style.setProperty('--glow-y', `${pendingY}px`);
      root.style.setProperty('--glow-opacity', visible ? '1' : '0');
    };

    const onMove = (event: PointerEvent) => {
      pendingX = event.clientX;
      pendingY = event.clientY;
      visible = true;
      if (!frame) frame = window.requestAnimationFrame(flush);
    };

    const onLeave = () => {
      visible = false;
      if (!frame) frame = window.requestAnimationFrame(flush);
    };

    window.addEventListener('pointermove', onMove, { passive: true });
    window.addEventListener('pointerleave', onLeave);
    document.addEventListener('mouseleave', onLeave);

    return () => {
      if (frame) window.cancelAnimationFrame(frame);
      window.removeEventListener('pointermove', onMove);
      window.removeEventListener('pointerleave', onLeave);
      document.removeEventListener('mouseleave', onLeave);
      root.classList.remove('has-cursor-glow');
      root.style.removeProperty('--glow-x');
      root.style.removeProperty('--glow-y');
      root.style.removeProperty('--glow-opacity');
    };
  }, []);

  return <div className="cursor-glow" aria-hidden="true" />;
}

'use client';

import { useState } from 'react';
import { pricing, savings } from '@/lib/site';

export function PricingToggle() {
  const [currency, setCurrency] = useState<'usd' | 'inr'>('usd');
  const p = pricing[currency];
  const s = savings(currency);

  return (
    <div>
      <div className="price-toggle" role="group" aria-label="Reference currency">
        <button
          type="button"
          aria-pressed={currency === 'usd'}
          onClick={() => setCurrency('usd')}
        >
          USD
        </button>
        <button
          type="button"
          aria-pressed={currency === 'inr'}
          onClick={() => setCurrency('inr')}
        >
          INR
        </button>
      </div>

      <div className="price-cards">
        <article className="price-card">
          <h3>Monthly</h3>
          <p className="amount">{p.monthlyLabel}</p>
          <p className="muted">per month · auto-renewing</p>
        </article>
        <article className="price-card featured">
          <h3>Annual</h3>
          <p className="amount">{p.annualLabel}</p>
          <p className="muted">per year · auto-renewing</p>
          <p>
            About {s.pct}% vs paying monthly at reference rates (
            {currency === 'usd' ? `$${s.saved.toFixed(2)}` : `₹${s.saved}`} saved
            per year).
          </p>
        </article>
      </div>

      <p className="note">
        These are website reference prices ({currency.toUpperCase()}
        {currency === 'usd' ? ' international default' : ' India override'}).
        Google Play checkout may show an equivalent local currency for your
        account. The Android app always displays the live store price — never a
        hardcoded website figure. Purchases happen in Google Play, not on this
        website.
      </p>
    </div>
  );
}

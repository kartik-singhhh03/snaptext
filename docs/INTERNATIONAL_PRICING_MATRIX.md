# International pricing matrix (USD + INR only)

**Override notice:** This document is the pricing source of truth for Phase 7A.
Do not create bespoke GBP, EUR, CAD, or AUD managed prices.

## Product structure (unchanged)

| Item | Value |
|------|-------|
| Play subscription ID | `snaptext_pro` |
| Monthly base plan | `monthly` (P1M) |
| Annual base plan | `annual` (P1Y) |
| RevenueCat entitlement | `pro` |
| Offering | `default` |
| Packages | `$rc_monthly`, `$rc_annual` |

## Reference prices

| Market | Monthly | Annual |
|--------|---------|--------|
| International default | **USD 1.99** | **USD 14.99** |
| India override | **INR 99** | **INR 699** |

## Annual savings (from reference prices)

### International

- Monthly × 12: `$1.99 × 12 = $23.88`
- Annual: `$14.99`
- Savings: `$23.88 − $14.99 = $8.89`
- Approx. percent: `$8.89 / $23.88 ≈ 37.2%` → communicate as **about 37%** only when comparing these reference figures on the website

### India

- Monthly × 12: `₹99 × 12 = ₹1,188`
- Annual: `₹699`
- Savings: `₹1,188 − ₹699 = ₹489`
- Approx. percent: `₹489 / ₹1,188 ≈ 41.2%` → communicate as **about 41%** only for INR reference figures

## Google Play Console configuration

1. Create / open subscription `snaptext_pro`.
2. For each base plan (`monthly`, `annual`):
   - Set **USD** as the international / default price template (`1.99` / `14.99`).
   - Set an explicit **India (INR)** price override (`99` / `699`).
   - Allow Play’s automatic local-currency conversion and rounding for other countries.
3. Do **not** manually maintain UK/EU/CA/AU price tables.
4. Activate both base plans.
5. Customers may see checkout in their local currency (for example EUR or GBP). That is automatic localization, not a separate SnapText pricing strategy.

Exact Play Console clicks vary by Console revision — configure USD default + India override, then review generated conversion rows without inventing custom strategy.

## Flutter app

Never hardcode `$1.99`, `$14.99`, `₹99`, or `₹699` in the paywall.
Always show RevenueCat / Play `priceString` for the user’s store account.

Annual savings in-app only if computed from the two live store prices currently displayed.

## Website

Show only USD and INR reference prices, with a simple USD | INR toggle.
Explain that Play checkout may show an equivalent local currency.
No website checkout.

## Tax / displayed price

Play may show tax-inclusive or tax-exclusive amounts depending on country. Review Console tax settings before launch. Do not promise a specific tax treatment in marketing copy.

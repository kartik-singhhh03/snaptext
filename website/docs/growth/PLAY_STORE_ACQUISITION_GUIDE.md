# Play Store Acquisition Guide

**Priority:** P1  
**Owner action:** Monitor in Play Console after listing experiments and tester growth  
**Last updated:** 2026-11-29  
**Note:** Google Play store listing performance reporting changed around July 2026 toward unique user clicks and intent-focused metrics. Use current Play Console metric definitions; do not rely on outdated blog definitions alone.

## Separate the funnel stages

| Stage | What it means | Where to measure |
| --- | --- | --- |
| Website visitor | Landed on snaptext site | GA4 |
| Guide engagement | Read useful content | GA4 scroll/events |
| Waitlist signup | Email interest | Tally / Sheets |
| Store listing impression | Saw listing | Play Console |
| Store listing click / intent | Clicked toward install intent | Play Console |
| Completed install | Installed app | Play Console |
| Active user | Opened / used app | Play Console / app |
| Returning user | Came back | Play Console |
| Pro conversion | Subscribed | RevenueCat |
| Ad revenue | Ad impressions/revenue | AdMob |

Do not mix these into one vanity number.

## What to monitor in Play Console

- Store listing impressions
- Store listing clicks / unique users with install intent (per current UI labels)
- Click-through rate
- Country
- Language
- Acquisition source / campaign where available
- Custom store listing performance (when created)
- UTM / Play campaign parameters when used
- First-time vs returning users where available
- Retention cohorts
- Crash-free users (quality affects conversion)

## Closed testing vs production

Current state: Closed testing – Alpha published for recent 1.1.0 / versionCode 4 lineage.

Implications:

- Acquisition volume will be constrained to eligible testers
- Public SEO traffic may convert to waitlist more than installs
- Do not judge ASO creative solely on closed-testing volume
- When production goes live, re-baseline all metrics

## Website ↔ Play attribution

Use:

- GA4 for website acquisition and outbound Play CTA clicks
- Play Console for listing/install behavior
- RevenueCat for subscriptions
- AdMob for ads

Do not:

- Fingerprint users across web and app
- Send document content or emails into Analytics
- Claim a website session became a subscriber without a real consented measurement path

## Experiments process (owner)

1. Choose one element (icon, first screenshot, short description, etc.)
2. Create experiment in Play Console
3. Let it run until Play shows enough data
4. Ship winner or keep control
5. Record result date, variant, and metric in a simple spreadsheet
6. Never declare a winner early

## Monthly review template

```text
Month:
Impressions:
Listing clicks / intent:
CTR:
Top countries:
Top listings/custom listings:
Website Play CTA clicks (GA4):
Waitlist signups:
Installs (if production):
Active users:
Retention D1/D7:
Pro conversions:
Notes / next experiment:
```

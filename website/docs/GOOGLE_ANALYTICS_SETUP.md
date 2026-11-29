# SnapText Website — Google Analytics 4 Setup

This website supports a lightweight, consent-first GA4 integration for the
SnapText marketing site.

## Environment variable

Set this public environment variable for the production website:

```bash
NEXT_PUBLIC_GA_MEASUREMENT_ID=G-XXXXXXXXXX
```

Notes:

- Use the real GA4 web data-stream Measurement ID from Google Analytics.
- The code validates the format (`G-...`).
- If the variable is missing or invalid, analytics stays disabled.
- Analytics only initializes on approved production hostnames, not on
  localhost or arbitrary Vercel preview URLs.

## Vercel configuration

1. Open the SnapText Vercel project.
2. Go to `Settings` -> `Environment Variables`.
3. Add `NEXT_PUBLIC_GA_MEASUREMENT_ID`.
4. Set it for `Production`.
5. Redeploy the production site.

Optional:

- You may also set it for Preview environments, but the site code still avoids
  collecting analytics on non-approved preview hostnames by default.

## Consent behavior

- Analytics storage defaults to denied.
- Advertising-related consent signals default to denied.
- The Google tag is not loaded until the visitor accepts analytics.
- Visitors can reject analytics or later withdraw consent from the footer or
  the Privacy Policy page.

## Implemented events

Automatic:

- `page_view`

Custom:

- `waitlist_cta_click`
- `waitlist_form_start`
- `waitlist_signup`
- `play_store_cta_click`
- `pricing_cta_click`
- `advertise_cta_click`
- `contact_click`
- `feature_guide_click`
- `workspace_section_view`

## Recommended GA4 key events

Recommended key events after traffic starts appearing:

1. `waitlist_signup` — primary launch-interest conversion
2. `advertise_cta_click` — secondary business-interest event
3. `play_store_cta_click` — outbound app-acquisition event once the public
   Play listing is live

Do not mark every CTA click as a key event.

## How to mark `waitlist_signup` as a key event

1. Open GA4 -> `Admin`.
2. Under the property, open `Events`.
3. Wait until `waitlist_signup` appears from real traffic.
4. Toggle `Mark as key event`.

## Realtime verification

1. Open GA4 `Reports` -> `Realtime`.
2. Visit the production site on `https://snaptext-xi.vercel.app/`.
3. Accept analytics in the consent banner.
4. Confirm one active user appears.
5. Click a known CTA, such as `Join the waitlist`.
6. Confirm the matching custom event appears in Realtime.

## DebugView verification

For more detailed testing:

1. Install the Google Analytics Debugger browser extension, or use browser
   devtools with GA debug mode if preferred.
2. Open the production site.
3. Accept analytics.
4. Check GA4 `Admin` -> `DebugView`.
5. Verify one page view per route change and no duplicate CTA events.

## Consent testing checklist

1. Load the site in a new browser profile.
2. Confirm the consent UI appears.
3. Reject analytics and verify no GA script loads.
4. Reopen Analytics preferences from the footer.
5. Accept analytics and verify GA loads.
6. Withdraw consent and confirm no new events are sent after that point.

## Future events

When adding a new event:

1. Add a typed helper in `lib/analytics/events.ts`.
2. Keep event names lowercase snake_case.
3. Send only short, non-sensitive parameters.
4. Never send email addresses, form answers, document contents, or free-text
   personal messages.
5. Prefer CTA click events over broad click listeners.

## Known limitations

- `waitlist_signup` depends on Tally's documented `postMessage`
  `Tally.FormSubmitted` event from the embedded form.
- The integration intentionally does not send waitlist form values to GA4.
- Production traffic cannot be confirmed until the owner sets the Vercel
  environment variable and checks GA4 Realtime.

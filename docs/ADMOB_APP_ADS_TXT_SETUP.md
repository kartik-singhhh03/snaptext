# AdMob `app-ads.txt` setup

## Why this file exists

Google AdMob uses `app-ads.txt` to verify that ads shown in your app are authorized by the app developer. Without a valid file on your developer website, AdMob may limit or block ad serving after verification requirements apply.

This is public advertising authorization — not a secret.

## Where it must be hosted

Serve the file at the **root** of the website linked from Play Console / AdMob:

```text
https://YOUR-DOMAIN/app-ads.txt
```

For SnapText static hosting on Vercel (production site):

```text
https://snaptext-xi.vercel.app/app-ads.txt
```

1. Generate `website/public/app-ads.txt` with your real AdMob publisher ID
   (copied into the static export root as `out/app-ads.txt`).
2. Deploy the site so the live URL returns HTTP 200 with the exact authorization line.
3. Link the same developer website in Google Play Console and AdMob.

Do **not** invent a publisher ID. Keep only `app-ads.txt.example` in Git until
the real `pub-…` value is confirmed from AdMob Settings.

## Finding your publisher ID

1. Open [AdMob](https://admob.google.com/).
2. Open **Settings** (or account / app settings, depending on Console layout).
3. Copy the **Publisher ID** — it looks like `pub-` followed by 16 digits.

Do not invent or paste sample IDs into production.

## Authorization record format

```text
google.com, pub-XXXXXXXXXXXXXXXX, DIRECT, f08c47fec0942fa0
```

- `google.com` — authorized seller domain for Google
- `pub-…` — your AdMob publisher ID
- `DIRECT` — you have a direct relationship with Google
- `f08c47fec0942fa0` — Google’s official certification authority ID

## Generate locally (no secrets)

From the repo root:

```powershell
cd D:\Projects\snaptext
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\generate_app_ads_txt.ps1 -PublisherId pub-YOUR16DIGITS
```

The script:

- Validates `pub-` + 16 digits
- Rejects placeholders / sample values
- Writes `website/public/app-ads.txt`
- Prints the public path (never asks for secrets)

Example-only file (not for production):

`website/public/app-ads.txt.example`

## Verify after deploy

1. Open `https://YOUR-DOMAIN/app-ads.txt` in a browser.
2. Confirm a single valid Google line (comments optional).
3. In AdMob, run app-ads.txt / site verification for the app.
4. In Play Console, set the developer website to the same domain.

## Why placeholders must not ship

A production `app-ads.txt` with `pub-XXXXXXXXXXXXXXXX` or sample IDs fails verification and can look like misconfiguration or abuse. Keep only the example file until a real publisher ID is available.

## Related

- App AdMob unit IDs remain separate (`ADMOB_APP_ID`, native unit) — see `docs/PHASE6B_ADMOB_SETUP.md`.
- Do not activate live ads or invent production unit IDs in this documentation phase.

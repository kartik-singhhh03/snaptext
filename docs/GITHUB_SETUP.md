# GitHub setup (developer-executed)

Remote: `https://github.com/kartik-singhhh03/snaptext.git`
Branch: `main`
State (Phase 7A): Git initialized, remote set, **no commits yet**. Agent did **not** commit or push.

## Before first commit

```bat
cd /d D:\Projects\snaptext
git status
git check-ignore -v android\local.properties android\key.properties
git check-ignore -v tools\ocr_eval\private_samples
git diff --check
```

Confirm **not** staged:

- `android/local.properties`
- `android/key.properties`
- `*.jks` / `*.keystore`
- `build/`, `.dart_tool/`, `website/node_modules/`, `website/out/`
- private OCR samples
- AABs / APKs / symbol maps
- `.env` / `.env.local`

## First commit (only when you approve)

```bat
git add .
git status
git commit -m "Prepare SnapText Phase 7A launch readiness assets and marketing site."
```

## Push (only when you approve)

```bat
git push -u origin main
```

If the remote already has commits, **pull/rebase first** — do not force-push unless you explicitly intend to.

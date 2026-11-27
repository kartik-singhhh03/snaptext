<#
.SYNOPSIS
  Read-only SnapText release preflight (Phase 7A / 7A.1).

.DESCRIPTION
  Prints PASS / WARN / FAIL checks. Never prints secrets, never signs, never deploys.
#>
[CmdletBinding()]
param(
  [string]$ProjectRoot = "D:\Projects\snaptext"
)

$ErrorActionPreference = 'Continue'
Set-Location $ProjectRoot

function Write-Check([string]$status, [string]$name, [string]$detail) {
  $color = switch ($status) {
    'PASS' { 'Green' }
    'WARN' { 'Yellow' }
    'FAIL' { 'Red' }
    default { 'White' }
  }
  Write-Host ("[{0}] {1} — {2}" -f $status, $name, $detail) -ForegroundColor $color
}

$pass = 0; $warn = 0; $fail = 0
function Add-Result([string]$status, [string]$name, [string]$detail) {
  Write-Check $status $name $detail
  switch ($status) {
    'PASS' { $script:pass++ }
    'WARN' { $script:warn++ }
    'FAIL' { $script:fail++ }
  }
}

Write-Host "SnapText release preflight (read-only)" -ForegroundColor Cyan
Write-Host "Project: $ProjectRoot"
Write-Host ""

# Flutter / Dart
$flutter = 'C:\src\flutter\bin\flutter.bat'
if (Test-Path $flutter) {
  $ver = & $flutter --version 2>$null | Select-Object -First 1
  Add-Result 'PASS' 'Flutter SDK' "$ver"
} else {
  Add-Result 'FAIL' 'Flutter SDK' 'C:\src\flutter not found'
}

# Project files
if (Test-Path "$ProjectRoot\pubspec.yaml") {
  Add-Result 'PASS' 'Project directory' 'pubspec.yaml present'
} else {
  Add-Result 'FAIL' 'Project directory' 'pubspec.yaml missing'
}

# Package ID / version
$gradle = Get-Content "$ProjectRoot\android\app\build.gradle.kts" -Raw
if ($gradle -match 'applicationId = "com\.snaptext\.snaptext"') {
  Add-Result 'PASS' 'Application ID' 'com.snaptext.snaptext'
} else {
  Add-Result 'FAIL' 'Application ID' 'unexpected applicationId'
}

$pub = Get-Content "$ProjectRoot\pubspec.yaml" -Raw
if ($pub -match 'version:\s*1\.0\.0\+1') {
  Add-Result 'PASS' 'Version' '1.0.0+1'
} else {
  Add-Result 'WARN' 'Version' 'pubspec version differs from 1.0.0+1 — confirm intentional'
}

# Signing gate
if ($gradle -match 'Release signing is not configured') {
  Add-Result 'PASS' 'Release signing gate' 'Gradle refuses release without key.properties'
} else {
  Add-Result 'WARN' 'Release signing gate' 'Expected failure message not found'
}

$hasKeyProps = Test-Path "$ProjectRoot\android\key.properties"
$hasKeystore = @(Get-ChildItem $ProjectRoot -Recurse -Include *.jks,*.keystore -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -notmatch '\\build\\' }).Count -gt 0
if ($hasKeyProps) {
  Add-Result 'WARN' 'Upload keystore config' 'key.properties exists locally (ensure not committed)'
} else {
  Add-Result 'FAIL' 'Upload keystore config' 'android/key.properties missing — required for Play AAB'
}
if ($hasKeystore) {
  Add-Result 'WARN' 'Keystore files on disk' 'keystore found under project tree — confirm gitignored and private'
} else {
  Add-Result 'WARN' 'Keystore files on disk' 'no keystore found in tree — create offline per RELEASE_SIGNING_GUIDE'
}

# Gitignore essentials
$gi = Get-Content "$ProjectRoot\.gitignore" -Raw
foreach ($pat in @('key.properties', 'ads.properties', '*.jks', 'service-account', '.env', 'private_samples')) {
  if ($gi -match [regex]::Escape($pat) -or $gi -match $pat.Replace('.', '\.')) {
    Add-Result 'PASS' "gitignore:$pat" 'pattern present'
  } else {
    Add-Result 'WARN' "gitignore:$pat" 'pattern not clearly present'
  }
}

# AdMob / RevenueCat source config
$ad = Get-Content "$ProjectRoot\lib\services\ads\ad_config.dart" -Raw
if ($ad -match '3940256099942544' -and $ad -match 'kDebugMode') {
  Add-Result 'PASS' 'AdMob test IDs' 'Google sample IDs gated to debug'
} else {
  Add-Result 'WARN' 'AdMob test IDs' 'review ad_config.dart'
}
if ($ad -match 'hasProductionIds' -and $ad -match 'ADMOB_APP_ID') {
  Add-Result 'PASS' 'AdMob production gating' 'release requires dart-defines'
} else {
  Add-Result 'FAIL' 'AdMob production gating' 'missing production ID validation'
}

$sub = Get-Content "$ProjectRoot\lib\services\subscription\subscription_config.dart" -Raw
if ($sub -match 'REVENUECAT_ANDROID_API_KEY' -and $sub -notmatch 'sk_') {
  Add-Result 'PASS' 'RevenueCat client key wiring' 'public dart-define only (no sk_ in source)'
} else {
  Add-Result 'WARN' 'RevenueCat client key wiring' 'review subscription_config.dart'
}

# URLs / contact
$const = Get-Content "$ProjectRoot\lib\core\constants\app_constants.dart" -Raw
if ($const -match 'PRIVACY_POLICY_URL') {
  Add-Result 'WARN' 'Privacy URL' 'wired via dart-define — value still required externally'
} else {
  Add-Result 'FAIL' 'Privacy URL' 'constant missing'
}
if ($const -match 'TERMS_OF_USE_URL') {
  Add-Result 'WARN' 'Terms URL' 'wired via dart-define — value still required externally'
} else {
  Add-Result 'FAIL' 'Terms URL' 'constant missing'
}
if ($const -match 'SUPPORT_EMAIL') {
  Add-Result 'WARN' 'Support email' 'wired via dart-define — value still required externally'
} else {
  Add-Result 'WARN' 'Support email' 'not found'
}

# Website / Play assets / docs
if (Test-Path "$ProjectRoot\website\package.json") {
  Add-Result 'PASS' 'Website project' 'website/ present'
} else {
  Add-Result 'FAIL' 'Website project' 'missing'
}
if (Test-Path "$ProjectRoot\play_store\metadata\main_en-US.md") {
  Add-Result 'PASS' 'Play metadata' 'en-US listing present'
} else {
  Add-Result 'FAIL' 'Play metadata' 'missing'
}
if (Test-Path "$ProjectRoot\play_store\assets\icon\ic_launcher_512.png") {
  Add-Result 'PASS' 'Play icon 512' 'present'
} else {
  Add-Result 'FAIL' 'Play icon 512' 'missing'
}
if (Test-Path "$ProjectRoot\docs\INTERNATIONAL_PRICING_MATRIX.md") {
  Add-Result 'PASS' 'Pricing matrix' 'USD+INR policy documented'
} else {
  Add-Result 'FAIL' 'Pricing matrix' 'missing'
}

# --- Phase 7A.1 website / Vercel / app-ads ---
$pkgPath = "$ProjectRoot\website\package.json"
if (Test-Path $pkgPath) {
  $pkg = Get-Content $pkgPath -Raw | ConvertFrom-Json
  $nextVer = [string]$pkg.dependencies.next
  Add-Result 'PASS' 'Next.js package.json' "next=$nextVer"
  if ($nextVer -match '^15\.') {
    Add-Result 'WARN' 'Next.js support window' 'Next 15 is Maintenance LTS — security support currently extended through 2027-01-31; migrate to Active LTS before that ends'
  } elseif ($nextVer -match '^16\.') {
    Add-Result 'PASS' 'Next.js support line' 'Active LTS 16.x pin present — re-check advisories before monetized launch'
  } else {
    Add-Result 'WARN' 'Next.js support line' "Unexpected next pin: $nextVer — verify against nextjs.org/support-policy"
  }
  if ($nextVer -match '15\.1\.(\d+)' -and [int]$Matches[1] -lt 12) {
    Add-Result 'FAIL' 'Next.js CVE floor' '15.1.x below 15.1.12 (CVE-2026-23864 floor)'
  }
} else {
  Add-Result 'FAIL' 'Next.js package.json' 'missing'
}

$cfg = Get-Content "$ProjectRoot\website\next.config.ts" -Raw -ErrorAction SilentlyContinue
if ($cfg -match "output:\s*'export'" -or $cfg -match 'output:\s*"export"') {
  Add-Result 'PASS' 'Static export config' "output: 'export' set"
} else {
  Add-Result 'FAIL' 'Static export config' 'expected output export in next.config.ts'
}
if ($cfg -match 'unoptimized:\s*true') {
  Add-Result 'PASS' 'Image optimizer' 'images.unoptimized true (static-safe)'
} else {
  Add-Result 'WARN' 'Image optimizer' 'confirm image config for static hosting'
}

if (Test-Path "$ProjectRoot\website\out\index.html") {
  Add-Result 'PASS' 'Static export output' 'website/out/index.html present'
} else {
  Add-Result 'WARN' 'Static export output' 'website/out missing — run npm run build in website/'
}

if (Test-Path "$ProjectRoot\docs\WEBSITE_VERCEL_DEPLOYMENT.md") {
  Add-Result 'PASS' 'Vercel deployment docs' 'docs/WEBSITE_VERCEL_DEPLOYMENT.md present'
} else {
  Add-Result 'FAIL' 'Vercel deployment docs' 'missing'
}

$vercelDoc = Get-Content "$ProjectRoot\docs\WEBSITE_VERCEL_DEPLOYMENT.md" -Raw -ErrorAction SilentlyContinue
if ($vercelDoc -match 'Hobby plan eligibility' -or $vercelDoc -match 'non-commercial') {
  Add-Result 'PASS' 'Hobby eligibility docs' 'checkpoint documented (not an approval)'
} else {
  Add-Result 'FAIL' 'Hobby eligibility docs' 'missing Hobby non-commercial checkpoint'
}
Add-Result 'WARN' 'Vercel Hobby commercial eligibility' 'not PASS — reassess before monetized/public commercial operation; static hosting alone is not eligibility'

if (Test-Path "$ProjectRoot\website\vercel.json") {
  Add-Result 'WARN' 'vercel.json' 'present — confirm it is required and does not enable server functions'
} else {
  Add-Result 'PASS' 'vercel.json' 'absent — prefer Vercel auto-detect for Next static export'
}

if ((Test-Path "$ProjectRoot\netlify.toml") -or (Test-Path "$ProjectRoot\website\netlify.toml") -or (Test-Path "$ProjectRoot\docs\*NETLIFY*")) {
  Add-Result 'FAIL' 'Netlify config' 'Netlify files found — Phase 7A.1 targets Vercel Hobby only'
} else {
  Add-Result 'PASS' 'Netlify config' 'no Netlify deployment files'
}

if (Test-Path "$ProjectRoot\docs\NEXTJS_SECURITY_AND_SUPPORT.md") {
  Add-Result 'PASS' 'Next.js security notes' 'docs/NEXTJS_SECURITY_AND_SUPPORT.md present'
} else {
  Add-Result 'WARN' 'Next.js security notes' 'missing security/support doc'
}

# npm audit (website) — status only; clean audit != secure site
$npmAuditStatus = 'not-run'
Push-Location "$ProjectRoot\website"
if (Test-Path 'package-lock.json') {
  $auditJson = npm audit --json 2>$null
  try {
    $audit = $auditJson | ConvertFrom-Json
    $vulnCount = 0
    if ($audit.metadata.vulnerabilities) {
      $v = $audit.metadata.vulnerabilities
      $vulnCount = [int]$v.total
      if (-not $vulnCount) {
        $vulnCount = [int]$v.critical + [int]$v.high + [int]$v.moderate + [int]$v.low + [int]$v.info
      }
    }
    $npmAuditStatus = "vulnerabilities=$vulnCount"
    if ($vulnCount -eq 0) {
      Add-Result 'PASS' 'npm audit (website)' '0 reported vulnerabilities (not a security certification)'
    } else {
      Add-Result 'WARN' 'npm audit (website)' "$npmAuditStatus — review before deploy"
    }
  } catch {
    Add-Result 'WARN' 'npm audit (website)' 'could not parse npm audit JSON'
  }
} else {
  Add-Result 'WARN' 'npm audit (website)' 'package-lock.json missing'
}
Pop-Location

# Domain / env
$envExample = Get-Content "$ProjectRoot\website\.env.example" -Raw -ErrorAction SilentlyContinue
if ($envExample -match 'NEXT_PUBLIC_SITE_URL') {
  Add-Result 'WARN' 'Website domain' 'NEXT_PUBLIC_SITE_URL pending until real domain / intentional vercel.app canonical'
} else {
  Add-Result 'WARN' 'Website domain' '.env.example missing SITE_URL guidance'
}

# Privacy / terms pages + draft posture
$privacyPage = Get-Content "$ProjectRoot\website\app\privacy\page.tsx" -Raw -ErrorAction SilentlyContinue
$termsPage = Get-Content "$ProjectRoot\website\app\terms\page.tsx" -Raw -ErrorAction SilentlyContinue
if ($privacyPage) {
  Add-Result 'PASS' 'Privacy page' 'website/app/privacy/page.tsx present'
  if ($privacyPage -match '(?i)draft|lawyer-reviewed|placeholder') {
    Add-Result 'WARN' 'Privacy draft status' 'still marked draft — needs developer details + legal review'
  } else {
    Add-Result 'WARN' 'Privacy draft status' 'ensure page is not presented as final legal policy without review'
  }
} else {
  Add-Result 'FAIL' 'Privacy page' 'missing'
}
if ($termsPage) {
  Add-Result 'PASS' 'Terms page' 'website/app/terms/page.tsx present'
  if ($termsPage -match '(?i)draft|legal review|Do not treat') {
    Add-Result 'WARN' 'Terms draft status' 'still marked draft — needs developer details + legal review'
  } else {
    Add-Result 'WARN' 'Terms draft status' 'ensure page is not presented as final terms without review'
  }
} else {
  Add-Result 'FAIL' 'Terms page' 'missing'
}

# app-ads.txt
if (Test-Path "$ProjectRoot\website\public\app-ads.txt.example") {
  Add-Result 'PASS' 'app-ads.txt example' 'website/public/app-ads.txt.example present'
} else {
  Add-Result 'FAIL' 'app-ads.txt example' 'missing'
}
if (Test-Path "$ProjectRoot\docs\ADMOB_APP_ADS_TXT_SETUP.md") {
  Add-Result 'PASS' 'app-ads.txt docs' 'docs/ADMOB_APP_ADS_TXT_SETUP.md present'
} else {
  Add-Result 'WARN' 'app-ads.txt docs' 'missing'
}

# Phase 9 monetization readiness docs + placement contract
if (Test-Path "$ProjectRoot\docs\PHASE9_MONETIZATION_READINESS.md") {
  Add-Result 'PASS' 'Phase 9 monetization docs' 'docs/PHASE9_MONETIZATION_READINESS.md present'
} else {
  Add-Result 'WARN' 'Phase 9 monetization docs' 'missing'
}
if ($ad -match 'Home_Native_Ad' -and $ad -match 'homeNativePlacementName') {
  Add-Result 'PASS' 'Home native placement name' 'Home_Native_Ad documented in AdConfig'
} else {
  Add-Result 'WARN' 'Home native placement name' 'review ad_config.dart for Home_Native_Ad'
}
if ($sub -match 'snaptext_pro' -and $sub -match 'proEntitlementId' -and $sub -match '\$rc_monthly') {
  Add-Result 'PASS' 'Subscription product IDs' 'snaptext_pro / pro / rc packages present'
} else {
  Add-Result 'WARN' 'Subscription product IDs' 'review subscription_config.dart'
}

$adsPath = "$ProjectRoot\website\public\app-ads.txt"
if (Test-Path $adsPath) {
  $adsBody = Get-Content $adsPath -Raw
  if ($adsBody -match 'pub-XXXXXXXXXXXXXXXX' -or $adsBody -match '(?i)placeholder|example publisher') {
    Add-Result 'FAIL' 'app-ads.txt production' 'placeholder publisher ID must not ship'
  } elseif ($adsBody -match 'google\.com,\s*pub-\d{16},\s*DIRECT,\s*f08c47fec0942fa0') {
    Add-Result 'PASS' 'app-ads.txt production' 'valid-looking Google authorization line present'
  } else {
    Add-Result 'WARN' 'app-ads.txt production' 'file present but format unexpected — review'
  }
} else {
  Add-Result 'WARN' 'app-ads.txt production' 'pending — generate with scripts/generate_app_ads_txt.ps1 when publisher ID is known'
}

# Git state
Push-Location $ProjectRoot
$branch = git rev-parse --abbrev-ref HEAD 2>$null
# Unborn branch (no commits) often reports HEAD; prefer symbolic ref from .git/HEAD.
if (-not $branch -or $branch -eq 'HEAD') {
  $headRef = Get-Content (Join-Path $ProjectRoot '.git\HEAD') -ErrorAction SilentlyContinue
  if ($headRef -match 'ref:\s*refs/heads/(.+)$') { $branch = $Matches[1].Trim() }
}
$remote = git remote get-url origin 2>$null
$commits = git rev-list --count HEAD 2>$null
if ($branch -and $branch -ne 'HEAD') { Add-Result 'PASS' 'Git branch' $branch } else { Add-Result 'WARN' 'Git branch' 'unavailable' }
if ($remote) { Add-Result 'PASS' 'Git remote' $remote } else { Add-Result 'WARN' 'Git remote' 'none' }
if (-not $commits -or $commits -eq 0) {
  Add-Result 'WARN' 'Git commits' 'no commits yet — initial commit required before push'
} else {
  Add-Result 'PASS' 'Git commits' "$commits commit(s)"
}
Pop-Location

Write-Host ""
Write-Host ("Summary: PASS={0} WARN={1} FAIL={2}" -f $pass, $warn, $fail)
Write-Host ""
Write-Host "READY FOR PLAY PRODUCTION?" -ForegroundColor Cyan
if ($fail -gt 0 -or $warn -gt 0) {
  Write-Host "NO — complete FAIL items and resolve WARN external blockers first." -ForegroundColor Red
} else {
  Write-Host "Local checks clean — still verify Play/AdMob/RC/testing-track externally." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Completed locally: app code, website static export, Next security pin, Vercel Hobby docs, app-ads example."
Write-Host "External: GitHub push, Vercel Hobby import, domain (optional), Play Console, signing, AdMob publisher + units, RevenueCat, UMP, policies."
Write-Host "Developer decisions: Hobby eligibility before commercial use, age/audience, legal entity, support email, domain."
Write-Host "Device/testing: authorize M53; internal-track billing + ads QA; verify deployed app-ads.txt."
Write-Host "Commercial hosting: reassess Vercel Hobby before monetized operation — not approved by this script."

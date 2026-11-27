<#
.SYNOPSIS
  Generate website/public/app-ads.txt from a real AdMob publisher ID.

.DESCRIPTION
  Writes only the public app-ads.txt file. Rejects placeholders/samples.
  Does not require or print secrets.
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$PublisherId,

  [string]$ProjectRoot = "D:\Projects\snaptext"
)

$ErrorActionPreference = 'Stop'
Set-Location $ProjectRoot

$id = $PublisherId.Trim()

if ($id -notmatch '^pub-\d{16}$') {
  Write-Error "Publisher ID must match pub- followed by exactly 16 digits. Got: $id"
}

$blocked = @(
  'pub-0000000000000000',
  'pub-3940256099942544'  # Google sample / test publisher — not for production app-ads.txt
)
if ($blocked -contains $id) {
  Write-Error "Refusing sample or non-production publisher ID: $id"
}

$publicDir = Join-Path $ProjectRoot 'website\public'
if (-not (Test-Path $publicDir)) {
  New-Item -ItemType Directory -Path $publicDir | Out-Null
}

$outFile = Join-Path $publicDir 'app-ads.txt'
$certAuthorityId = 'f08c47fec0942fa0'
$line = "google.com, $id, DIRECT, $certAuthorityId"

@(
  '# SnapText app-ads.txt — public AdMob authorization (not a secret).'
  '# Production URL: https://snaptext-xi.vercel.app/app-ads.txt'
  $line
) | Set-Content -Path $outFile -Encoding utf8

Write-Host "Wrote: $outFile" -ForegroundColor Green
Write-Host "Record: $line"
Write-Host "After deploy, verify: https://snaptext-xi.vercel.app/app-ads.txt"
Write-Host "Do not commit until the publisher ID is confirmed correct."

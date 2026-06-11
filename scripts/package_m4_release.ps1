# Package BranchlessPay Audit Shield for M4 distribution (ZIP release)

param(
    [string]$Version = (Get-Content (Join-Path (Split-Path -Parent $PSScriptRoot) "VERSION") -ErrorAction SilentlyContinue | Select-Object -First 1),
    [string]$OutDir = (Join-Path (Split-Path -Parent $PSScriptRoot) "dist")
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($Version)) { $Version = "1.3.5" }
$Version = $Version.Trim()

$repoRoot = Split-Path -Parent $PSScriptRoot
$staging = Join-Path $OutDir "BranchlessPay-Audit-Shield-Tally-v$Version"
$zipPath = Join-Path $OutDir "BranchlessPay-Audit-Shield-Tally-v$Version.zip"

if (Test-Path $staging) { Remove-Item $staging -Recurse -Force }
New-Item -ItemType Directory -Path $staging -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $staging "scripts") -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $staging "config") -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $staging "docs") -Force | Out-Null

$copyFiles = @(
    "BranchlessPay_Menu.tdl",
    "BranchlessPay_Config.tdl",
    "VERSION",
    "license.txt",
    "README.md",
    "README.hi.md"
)

foreach ($f in $copyFiles) {
    $src = Join-Path $repoRoot $f
    if (Test-Path $src) { Copy-Item $src (Join-Path $staging $f) -Force }
}

$copyDocs = @(
    "docs\SETUP.md",
    "docs\SETUP.hi.md",
    "docs\PROJECT_GUIDE.md",
    "docs\M1_BLOCKERS_EN.md",
    "docs\M4_DISTRIBUTION.md"
)
foreach ($f in $copyDocs) {
    $src = Join-Path $repoRoot $f
    if (Test-Path $src) { Copy-Item $src (Join-Path (Join-Path $staging "docs") (Split-Path $f -Leaf)) -Force }
}

Copy-Item (Join-Path $repoRoot "config\license.sample.ini") (Join-Path $staging "config\license.sample.ini") -Force

$scriptNames = @(
    "install_tdl_windows.ps1",
    "verify_tally_setup.ps1",
    "uninstall_tally_windows.ps1",
    "anchor_manual.ps1",
    "anchor_batch.ps1",
    "bp_payload.ps1",
    "verify_integrity.ps1",
    "test_canonical_selftest.ps1",
    "test_hash_alignment.ps1",
    "verify_canonical_test_vector.mjs",
    "backfill_integrity_manifests.ps1",
    "sync_daybook_from_tally.ps1",
    "start_json_shim.ps1",
    "import_m2_vouchers.ps1"
)
foreach ($s in $scriptNames) {
    $src = Join-Path $repoRoot "scripts\$s"
    if (Test-Path $src) { Copy-Item $src (Join-Path $staging "scripts\$s") -Force }
}

$installBat = @"
@echo off
echo BranchlessPay Audit Shield Tally v$Version
echo Quit Tally completely before install.
powershell -ExecutionPolicy Bypass -File "%~dp0scripts\install_tdl_windows.ps1"
pause
"@
Set-Content -Path (Join-Path $staging "INSTALL.bat") -Value $installBat -Encoding ASCII

$quickStart = @"
BranchlessPay Audit Shield — Tally Prime v$Version
================================================

1. Edit BranchlessPay_Config.tdl — set BPLicenseKey (Bearer token from branchlesspay.com)
2. Quit Tally completely
3. Run INSTALL.bat (or scripts\install_tdl_windows.ps1)
4. Run scripts\verify_tally_setup.ps1
5. Open Tally — F1 > TDLs > F4 — 2 files Loaded
6. After voucher in Day Book: scripts\anchor_manual.ps1

Stable anchor path: Windows sidecar (see docs\SETUP.md)
Verify: https://branchlesspay.com/verify/[anchor_id]

Support: suhono@branchlesspay.com
"@
Set-Content -Path (Join-Path $staging "INSTALL.txt") -Value $quickStart -Encoding UTF8

if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Compress-Archive -Path "$staging\*" -DestinationPath $zipPath -Force

Write-Host ""
Write-Host "M4 release packaged:" -ForegroundColor Green
Write-Host "  Folder: $staging"
Write-Host "  ZIP:    $zipPath"
Write-Host "  Size:   $((Get-Item $zipPath).Length) bytes"
Write-Host ""
Write-Host "Next: upload ZIP to branchlesspay.com/in (see docs/download/index.html draft)"

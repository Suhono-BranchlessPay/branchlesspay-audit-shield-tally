# Install BranchlessPay TDL — 2 files only (Menu+hooks merged, Config)

$ErrorActionPreference = "Stop"

$RepoDir = Join-Path $PSScriptRoot ".."
$TdlSource = "C:\TallyTDL\BranchlessPay"
New-Item -ItemType Directory -Path $TdlSource -Force | Out-Null

$menuRepo = Join-Path $RepoDir "BranchlessPay_Menu.tdl"
$menuLocal = Join-Path $TdlSource "BranchlessPay_Menu.tdl"
$configLocal = Join-Path $TdlSource "BranchlessPay_Config.tdl"

Copy-Item $menuRepo $menuLocal -Force

if (-not (Test-Path $configLocal)) {
    $configRepo = Join-Path $RepoDir "BranchlessPay_Config.tdl"
    if (Test-Path $configRepo) { Copy-Item $configRepo $configLocal -Force }
}

# Stop Tally so tally.ini is not overwritten on exit
Get-Process -Name tally, tallyscheduler, tallygatewayserver, tallymigrationtool -ErrorAction SilentlyContinue |
    Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

$TallyPaths = @(
    "C:\Program Files\TallyPrime",
    "C:\Program Files (x86)\TallyPrime",
    "C:\Program Files\TallyPrimeEditLog"
)
$tallyDir = $TallyPaths | Where-Object { Test-Path (Join-Path $_ "tally.exe") } | Select-Object -First 1
if (-not $tallyDir) { Write-Host "ERROR: Tally not found"; exit 1 }

Write-Host "Tally: $tallyDir"

# Copy into Tally folder (backup) and register from C:\TallyTDL (stable path)
Copy-Item $menuLocal (Join-Path $tallyDir "BranchlessPay_Menu.tdl") -Force
Copy-Item $configLocal (Join-Path $tallyDir "BranchlessPay_Config.tdl") -Force

$legacyTdl = Join-Path $tallyDir "BranchlessPay.tdl"
if (Test-Path $legacyTdl) {
    Remove-Item $legacyTdl -Force
    Write-Host "Removed legacy BranchlessPay.tdl (duplicate hooks)"
}

$tdlMenu = "$TdlSource\BranchlessPay_Menu.tdl"
$tdlConfig = "$TdlSource\BranchlessPay_Config.tdl"
$tdl1 = "TDL=$tdlMenu"
$tdl2 = "TDL=$tdlConfig"

$iniPath = Join-Path $tallyDir "tally.ini"
$lines = Get-Content $iniPath
$out = New-Object System.Collections.Generic.List[string]
$tdlInserted = $false

foreach ($line in $lines) {
    if ($line -match '^(?i)TDL\s*=') { continue }
    if ($line -match '^User TDL\s*=') {
        $out.Add("User TDL=Yes")
        $out.Add($tdl1)
        $out.Add($tdl2)
        $tdlInserted = $true
        continue
    }
    $out.Add($line)
}

if (-not $tdlInserted) {
    $idx = [Math]::Max(0, ($out | ForEach-Object { $_ } | Select-String -Pattern '^\[TALLY\]' | Select-Object -First 1).LineNumber)
    if ($idx -eq 0) { $out.Insert(1, $tdl2); $out.Insert(1, $tdl1); $out.Insert(1, "User TDL=Yes") }
}

# Ensure TDL lines present even if User TDL block was missed
$text = ($out -join "`r`n")
if ($text -notmatch '(?m)^TDL=') {
    $out.Add("User TDL=Yes")
    $out.Add($tdl1)
    $out.Add($tdl2)
}

Set-Content $iniPath ($out -join "`r`n") -Encoding ASCII
Write-Host "Registered TDL paths:"
Write-Host "  $tdlMenu"
Write-Host "  $tdlConfig"
Write-Host "tally.ini:"
Get-Content $iniPath | Select-String "User TDL|^TDL="
Write-Host "DONE - Open Tally > F1 > TDLs > F4 Manage Local TDLs (should show 2 Loaded)"

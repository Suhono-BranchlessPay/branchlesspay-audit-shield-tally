# Verify BranchlessPay + TallyPrime install

$ErrorActionPreference = "Continue"
$ok = $true

function Check($label, $cond) {
    if ($cond) { Write-Host "[OK] $label" -ForegroundColor Green }
    else { Write-Host "[FAIL] $label" -ForegroundColor Red; $script:ok = $false }
}

$tallyDir = @(
    "C:\Program Files\TallyPrime",
    "C:\Program Files (x86)\TallyPrime",
    "C:\Program Files\TallyPrimeEditLog"
) | Where-Object { Test-Path (Join-Path $_ "tally.exe") } | Select-Object -First 1

Check "TallyPrime installed" ($null -ne $tallyDir)
if ($tallyDir) { Write-Host "     Path: $tallyDir" }

$tdlDir = "C:\TallyTDL\BranchlessPay"
$menu = Join-Path $tdlDir "BranchlessPay_Menu.tdl"
$config = Join-Path $tdlDir "BranchlessPay_Config.tdl"
$ini = Join-Path $tallyDir "tally.ini"

Check "BranchlessPay_Menu.tdl" (Test-Path $menu)
Check "BranchlessPay_Config.tdl" (Test-Path $config)

$key = $null
if (Test-Path $config) {
    $configText = Get-Content $config -Raw
    if ($configText -match 'BPLicenseKey\s*:\s*"([^"]+)"') {
        $key = $Matches[1]
    }
    $hasKey = $key -and ($key -like "bp_*") -and ($key -notlike "*YOUR_TOKEN*")
    Check "License key configured" $hasKey
}

if (Test-Path $menu) {
    $v = Select-String -Path $menu -Pattern "v1\.3\." -Quiet
    Check "TDL version v1.3.x" $v
}

if (Test-Path $ini) {
    $iniText = Get-Content $ini -Raw
    Check "User TDL enabled" ($iniText -match 'User TDL\s*=\s*Yes')
    Check "Menu TDL in tally.ini" ($iniText -match 'BranchlessPay_Menu\.tdl')
    Check "Config TDL in tally.ini" ($iniText -match 'BranchlessPay_Config\.tdl')
}

$data = "C:\Users\Public\TallyPrime\data"
Check "Tally data folder exists" (Test-Path $data)

Write-Host ""
Write-Host "API test (BranchlessPay)..."
if (-not $key) {
    Check "API token available" $false
} else {
    . (Join-Path $PSScriptRoot "bp_payload.ps1")
    $testPayload = New-BPAnchorPayload `
        -VoucherNumber "1" `
        -Amount 100 `
        -PartyName "Verify" `
        -VoucherType "Sales" `
        -Currency "INR" `
        -VoucherDate "2026-04-01" `
        -CompanyName "BranchlessPay Inc"
    $body = ConvertTo-BPJsonObject -Dictionary $testPayload
    try {
        $r = Invoke-WebRequest -Uri "https://branchlesspay.com/api/v1/anchor" -Method POST `
            -Headers @{ Authorization = "Bearer $key"; "Content-Type" = "application/json" } `
            -Body $body -UseBasicParsing -TimeoutSec 30
        Check "API HTTP $($r.StatusCode)" ($r.StatusCode -eq 202 -or $r.StatusCode -eq 200)
        Check "reference_id SAL-000001" ($testPayload.reference_id -eq "SAL-000001")
        Write-Host "     reference_id: $($testPayload.reference_id)"
        Write-Host "     content_hash: $($testPayload.content_hash)"
        Write-Host "     $($r.Content.Substring(0, [Math]::Min(120, $r.Content.Length)))..."
    } catch {
        Check "API reachable" $false
        Write-Host "     $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

Write-Host ""
if ($ok) {
    Write-Host "Ready. M1 anchor: scripts\anchor_manual.ps1" -ForegroundColor Green
    Write-Host "Guide: docs\PROJECT_GUIDE.md" -ForegroundColor Green
} else {
    Write-Host "Fix failures above, then run install_tdl_windows.ps1" -ForegroundColor Yellow
}

exit $(if ($ok) { 0 } else { 1 })

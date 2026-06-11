# Live Option B alignment test — client hash must equal server hash after BP deploy.
param([switch]$AllowMismatch)
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "bp_payload.ps1")

& (Join-Path $PSScriptRoot "test_canonical_selftest.ps1")

$token = (Get-BPConfigFromTdl -ConfigPath (Resolve-BPConfigPath)).token
$payload = New-BPAnchorPayload `
    -VoucherNumber "98" `
    -Amount 1 `
    -PartyName "OptionBTest" `
    -VoucherType Sales `
    -Currency INR `
    -VoucherDate "2026-04-01" `
    -CompanyName "BranchlessPay Inc"

$json = ConvertTo-BPJsonObject -Dictionary $payload
$r = Invoke-RestMethod -Method Post -Uri "https://branchlesspay.com/api/v1/anchor" `
    -Headers @{ Authorization = "Bearer $token" } -ContentType "application/json" -Body $json

$alignment = Test-BPPlatformAlignment -ClientHash $payload.content_hash -ServerHash ([string]$r.content_hash)
Write-Host ""
Write-Host "client:  $($alignment.client_hash)"
Write-Host "server:  $($alignment.server_hash)"
Write-Host "verdict: $($alignment.verdict)" -ForegroundColor $(if ($alignment.match) { "Green" } else { "Yellow" })
Write-Host "verify:  https://branchlesspay.com/verify/$($r.anchor_id)"

if (-not $alignment.match -and -not $AllowMismatch) {
    Write-Host ""
    Write-Host "Server not yet on Option B. See docs/BP_OPTION_B_HASH.md" -ForegroundColor Yellow
    exit 2
}
exit 0

# Option B self-test — must match data/canonical_test_vector.json
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "bp_payload.ps1")

$vectorPath = Join-Path (Split-Path -Parent $PSScriptRoot) "data\canonical_test_vector.json"
$vector = Get-Content -LiteralPath $vectorPath -Raw | ConvertFrom-Json
$src = $vector.source_voucher

$payload = New-BPAnchorPayload `
    -VoucherNumber "6" `
    -Amount ([decimal]$src.amount) `
    -PartyName $src.party_name `
    -VoucherType $src.voucher_type `
    -Currency $src.currency `
    -VoucherDate $src.voucher_date `
    -CompanyName $src.company_name `
    -AnchorTimeUtc $src.anchor_time `
    -IncludeBusinessFields:$false

if ($payload.canonical_json -ne $vector.canonical_json) {
    Write-Host "FAIL canonical_json mismatch" -ForegroundColor Red
    Write-Host "GOT:      $($payload.canonical_json)"
    Write-Host "EXPECTED: $($vector.canonical_json)"
    exit 1
}

$rehash = Get-BPContentHashFromCanonicalJson -CanonicalJson $payload.canonical_json
if ($rehash -ne $vector.content_hash) {
    Write-Host "FAIL content_hash mismatch" -ForegroundColor Red
    Write-Host "GOT:      $rehash"
    Write-Host "EXPECTED: $($vector.content_hash)"
    exit 1
}

Write-Host "PASS Option B self-test (PowerShell)" -ForegroundColor Green
Write-Host "  canonical_json length: $($payload.canonical_json.Length)"
Write-Host "  content_hash: $($payload.content_hash)"

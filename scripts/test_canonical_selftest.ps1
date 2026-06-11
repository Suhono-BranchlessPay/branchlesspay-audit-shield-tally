# Option B self-test — must match branchlesspay_core/tests/test_canonical.py vectors.
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "bp_payload.ps1")

$payload = New-BPAnchorPayload `
    -VoucherNumber "6" `
    -Amount 111 `
    -PartyName "Karera AR" `
    -VoucherType Sales `
    -Currency INR `
    -VoucherDate "2026-04-01" `
    -CompanyName "BranchlessPay Inc" `
    -AnchorTimeUtc "2026-06-11T05:40:56.017Z"

$expectedCj = '{"amount": 111.0, "anchor_time": "2026-06-11T05:40:56.017Z", "currency": "INR", "event_type": "tally_voucher_saved", "metadata": {"company_name": "BranchlessPay Inc", "erp": "tally", "party_name": "Karera AR", "voucher_no": "SAL-000006", "voucher_type": "Sales"}, "reference_id": "SAL-000006", "timestamp": "2026-06-11T05:40:56.017Z", "voucher_date": "2026-04-01"}'

if ($payload.canonical_json -ne $expectedCj) {
    Write-Host "FAIL canonical_json mismatch" -ForegroundColor Red
    Write-Host "GOT:      $($payload.canonical_json)"
    Write-Host "EXPECTED: $expectedCj"
    exit 1
}

$rehash = Get-BPContentHashFromCanonicalJson -CanonicalJson $payload.canonical_json
if ($rehash -ne $payload.content_hash) {
    Write-Host "FAIL content_hash != SHA256(canonical_json)" -ForegroundColor Red
    exit 1
}

Write-Host "PASS Option B self-test" -ForegroundColor Green
Write-Host "  canonical_json length: $($payload.canonical_json.Length)"
Write-Host "  content_hash: $($payload.content_hash)"

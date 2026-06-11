# Batch anchor vouchers from data/daybook_vouchers.json
# Usage:
#   .\anchor_batch.ps1                    # anchor all except #6 (already verified)
#   .\anchor_batch.ps1 -IncludeSales6     # re-anchor #6 too
#   .\anchor_batch.ps1 -Only M2           # Purchase, Payment, Receipt, Journal only
#   .\anchor_batch.ps1 -Only Sales        # Sales #1-5 only

param(
    [switch]$IncludeSales6,
    [switch]$StrictHashAlignment,
    [ValidateSet("All", "Sales", "M2")]
    [string]$Only = "All",
    [string]$Manifest = (Join-Path (Split-Path -Parent $PSScriptRoot) "data\daybook_vouchers.json"),
    [string]$ResultsFile = (Join-Path (Split-Path -Parent $PSScriptRoot) "data\anchor_results.json")
)

$ErrorActionPreference = "Stop"
$anchorScript = Join-Path $PSScriptRoot "anchor_manual.ps1"

if (-not (Test-Path $Manifest)) {
    throw "Manifest not found: $Manifest"
}

$entries = Get-Content -LiteralPath $Manifest -Raw | ConvertFrom-Json
$results = @()

foreach ($entry in $entries) {
    $type = [string]$entry.voucher_type
    $ref = [string]$entry.reference_id
    $voucherNo = if ($entry.voucher_no) { [string]$entry.voucher_no } else { $null }
    $companyName = if ($entry.company_name) { [string]$entry.company_name } else { $null }

    if ($Only -eq "Sales" -and $type -ne "Sales") { continue }
    if ($Only -eq "M2" -and $type -eq "Sales") { continue }
    if (-not $IncludeSales6 -and $type -eq "Sales" -and $ref -eq "6") {
        $known = "https://branchlesspay.com/verify/160646d2-a9ff-474d-9d3e-84c3bd297d04"
        $skipUrl = if ($entry.verify_url) { $entry.verify_url } else { $known }
        Write-Host "[SKIP] Sales #6 already verified: $skipUrl" -ForegroundColor Yellow
        $results += [ordered]@{
            voucher_type = $type
            reference_id = $ref
            voucher_no = $voucherNo
            status = "skipped"
            verify_url = $entry.verify_url
            note = $entry.note
        }
        continue
    }

    Write-Host ""
    $label = if ($voucherNo) { $voucherNo } else { "$type #$ref" }
    Write-Host "=== $label - $($entry.party_name) $($entry.amount) ===" -ForegroundColor Cyan
    try {
        $anchorArgs = @{
            ReferenceId = $ref
            Amount = [decimal]$entry.amount
            PartyName = $entry.party_name
            VoucherType = $type
            Date = $entry.date
        }
        if ($companyName) { $anchorArgs.CompanyName = $companyName }
        if (-not $StrictHashAlignment) { $anchorArgs.AllowPlatformMismatch = $true }
        $output = & $anchorScript @anchorArgs 2>&1 | Out-String

        Write-Host $output

        $anchorId = $null
        if ($output -match 'Verify: https://branchlesspay.com/verify/([0-9a-f-]+)') {
            $anchorId = $Matches[1]
        }

        $verifyUrl = if ($anchorId) { "https://branchlesspay.com/verify/$anchorId" } else { $null }
        $results += [ordered]@{
            voucher_type = $type
            reference_id = $ref
            voucher_no = $voucherNo
            party_name = $entry.party_name
            amount = $entry.amount
            status = if ($anchorId) { "ok" } else { "unknown" }
            anchor_id = $anchorId
            verify_url = $verifyUrl
            note = $entry.note
        }
    } catch {
        Write-Host "[FAIL] $($_.Exception.Message)" -ForegroundColor Red
        $results += [ordered]@{
            voucher_type = $type
            reference_id = $ref
            status = "fail"
            error = $_.Exception.Message
            note = $entry.note
        }
    }

    Start-Sleep -Seconds 1
}

$results | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $ResultsFile -Encoding UTF8
Write-Host ""
Write-Host "Results saved: $ResultsFile" -ForegroundColor Green

$ok = ($results | Where-Object { $_.status -eq "ok" }).Count
$fail = ($results | Where-Object { $_.status -eq "fail" }).Count
Write-Host "Done: $ok ok, $fail fail, $($results.Count) total entries processed."

# Rebuild integrity manifests for anchors in data/anchor_results.json
# Uses GET /api/v1/anchor/{id} created_at as frozen anchor_time.

param(
    [string]$ResultsFile = (Join-Path (Split-Path -Parent $PSScriptRoot) "data\anchor_results.json"),
    [string]$Daybook = (Join-Path (Split-Path -Parent $PSScriptRoot) "data\daybook_vouchers.json"),
    [string]$Token
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "bp_payload.ps1")

if ([string]::IsNullOrWhiteSpace($Token)) {
    $bpConfig = Get-BPConfigFromTdl -ConfigPath (Resolve-BPConfigPath)
    $Token = $bpConfig.token
}
if ([string]::IsNullOrWhiteSpace($Token) -or $Token -like "*YOUR_TOKEN_HERE*") {
    throw "Missing API token."
}

$results = Get-Content -LiteralPath $ResultsFile -Raw | ConvertFrom-Json
$entries = Get-Content -LiteralPath $Daybook -Raw | ConvertFrom-Json
$headers = @{ Authorization = "Bearer $Token" }

foreach ($r in $results) {
    if (-not $r.anchor_id) { continue }
    $entry = $entries | Where-Object {
        $_.voucher_no -eq $r.voucher_no -or (
            [string]$_.reference_id -eq [string]$r.reference_id -and
            [string]$_.voucher_type -eq [string]$r.voucher_type
        )
    } | Select-Object -First 1
    if (-not $entry) {
        Write-Host "[SKIP] No daybook row for $($r.voucher_type) #$($r.reference_id)" -ForegroundColor Yellow
        continue
    }

    $api = Invoke-RestMethod -Uri "https://branchlesspay.com/api/v1/anchor/$($r.anchor_id)" -Headers $headers
    $created = [datetimeoffset]::Parse([string]$api.created_at)
    $anchorTimeUtc = $created.UtcDateTime.ToString("yyyy-MM-ddTHH:mm:ss.fffZ")

    $company = if ($entry.company_name) { [string]$entry.company_name } else { "BranchlessPay Inc" }
    $payload = New-BPAnchorPayload `
        -VoucherNumber ([string]$entry.reference_id) `
        -Amount ([decimal]$entry.amount) `
        -PartyName ([string]$entry.party_name) `
        -VoucherType ([string]$entry.voucher_type) `
        -Currency "INR" `
        -VoucherDate ([string]$entry.date) `
        -CompanyName $company `
        -AnchorTimeUtc $anchorTimeUtc

    $path = Save-BPIntegrityManifest `
        -Payload $payload `
        -AnchorId ([string]$r.anchor_id) `
        -ServerContentHash ([string]$api.content_hash)

    Write-Host "[OK] $($r.voucher_no) -> $path" -ForegroundColor Green
    Start-Sleep -Milliseconds 300
}

Write-Host "Backfill complete. Run: scripts\verify_integrity.ps1 -All"

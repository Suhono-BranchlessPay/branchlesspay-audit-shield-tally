# Canonical integrity verification — Tampered / Untampered
#
# Flow: Voucher -> Canonical JSON -> SHA256 -> compare with anchored hash
#
# Usage:
#   .\verify_integrity.ps1 -AnchorId f4aab930-67e3-49ab-b58d-b5b5fccb31a6
#   .\verify_integrity.ps1 -VoucherNo SAL-000006
#   .\verify_integrity.ps1 -All
#   .\verify_integrity.ps1 -VoucherNo SAL-000006 -SimulateTamper   # demo TAMPERED

param(
    [string]$AnchorId,
    [string]$VoucherNo,
    [switch]$All,
    [switch]$SimulateTamper,
    [string]$ManifestDir = (Join-Path (Split-Path -Parent $PSScriptRoot) "data\integrity_manifests"),
    [string]$Daybook = (Join-Path (Split-Path -Parent $PSScriptRoot) "data\daybook_vouchers.json"),
    [string]$ResultsFile = (Join-Path (Split-Path -Parent $PSScriptRoot) "data\anchor_results.json"),
    [string]$Token
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "bp_payload.ps1")

if ([string]::IsNullOrWhiteSpace($Token)) {
    $bpConfig = Get-BPConfigFromTdl -ConfigPath (Resolve-BPConfigPath)
    $Token = $bpConfig.token
}

function Get-ManifestPath {
    param([string]$Id)
    return Join-Path $ManifestDir "$Id.json"
}

function Find-ManifestByVoucherNo {
    param([string]$No)
    if (-not (Test-Path -LiteralPath $ManifestDir)) { return $null }
    Get-ChildItem -LiteralPath $ManifestDir -Filter "*.json" | ForEach-Object {
        $m = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
        if ($m.voucher_no -eq $No) { return $_.FullName }
    } | Select-Object -First 1
}

function Invoke-BPIntegrityCheck {
    param(
        [object]$Manifest,
        [switch]$TamperDemo
    )

    $expectedHash = [string]$Manifest.content_hash
    $canonicalFromManifest = if ($Manifest.canonical_json) { [string]$Manifest.canonical_json } else { $null }

    # 1) Self-check: SHA256(canonical_json) == content_hash
    if ($canonicalFromManifest) {
        $recomputed = Get-BPContentHashFromCanonicalJson -CanonicalJson $canonicalFromManifest
        $selfMatch = ($recomputed -eq $expectedHash)
        $selfCheck = [ordered]@{
            verdict = if ($selfMatch) { "UNTAMPERED" } else { "TAMPERED" }
            recomputed_hash = $recomputed
            expected_hash = $expectedHash
            match = $selfMatch
            canonical_json = $canonicalFromManifest
        }
    } else {
        $stored = $Manifest.payload
        $storedPayload = [ordered]@{}
        foreach ($prop in $stored.PSObject.Properties) {
            if ($prop.Name -eq "metadata") {
                $meta = [ordered]@{}
                foreach ($mp in $prop.Value.PSObject.Properties) {
                    $meta[$mp.Name] = $mp.Value
                }
                $storedPayload[$prop.Name] = $meta
            } else {
                $storedPayload[$prop.Name] = $prop.Value
            }
        }
        $selfCheck = Test-BPIntegrity -Payload $storedPayload -ExpectedHash $expectedHash
    }

    # 2) Live check: rebuild from daybook + frozen anchor_time
    $liveCheck = $null
    if (Test-Path -LiteralPath $Daybook) {
        $entries = Get-Content -LiteralPath $Daybook -Raw | ConvertFrom-Json
        $entry = $entries | Where-Object { $_.voucher_no -eq $Manifest.voucher_no } | Select-Object -First 1
        if ($entry) {
            $amount = [decimal]$entry.amount
            if ($TamperDemo) { $amount = $amount + 1 }
            $company = if ($entry.company_name) { [string]$entry.company_name } else { "BranchlessPay Inc" }
            $anchorTime = if ($Manifest.payload.anchor_time) { [string]$Manifest.payload.anchor_time } else { $null }
            $livePayload = New-BPAnchorPayload `
                -VoucherNumber ([string]$entry.reference_id) `
                -Amount $amount `
                -PartyName ([string]$entry.party_name) `
                -VoucherType ([string]$entry.voucher_type) `
                -Currency "INR" `
                -VoucherDate ([string]$entry.date) `
                -CompanyName $company `
                -AnchorTimeUtc $anchorTime
            $liveCheck = Test-BPIntegrity -Payload $livePayload -ExpectedHash $expectedHash
        }
    }

    # 3) Platform check (Option B: client == server == verify)
    $platformCheck = [ordered]@{
        verdict = "SKIPPED"
        server_content_hash = $Manifest.server_content_hash
        manifest_content_hash = $expectedHash
        match = $false
    }
    if ($Token -and -not ($Token -like "*YOUR_TOKEN_HERE*")) {
        try {
            $headers = @{ Authorization = "Bearer $Token" }
            $api = Invoke-RestMethod -Uri "https://branchlesspay.com/api/v1/anchor/$($Manifest.anchor_id)" -Headers $headers
            $serverHash = [string]$api.content_hash
            $platform = Test-BPPlatformAlignment -ClientHash $expectedHash -ServerHash $serverHash
            $platformCheck.server_content_hash = $serverHash
            $platformCheck.match = $platform.match
            $platformCheck.verdict = $platform.verdict
        } catch {
            $platformCheck.verdict = "API_ERROR"
            $platformCheck.error = $_.Exception.Message
        }
    }

    return [ordered]@{
        anchor_id = $Manifest.anchor_id
        voucher_no = $Manifest.voucher_no
        manifest_self = $selfCheck
        tally_live = $liveCheck
        platform = $platformCheck
        integrity_verdict = if ($liveCheck) { $liveCheck.verdict } elseif ($selfCheck.match) { "UNTAMPERED" } else { "TAMPERED" }
    }
}

function Write-IntegrityReport {
    param([hashtable]$Result)

    $v = $Result.integrity_verdict
    $color = if ($v -eq "UNTAMPERED") { "Green" } else { "Red" }
    Write-Host ""
    Write-Host "=== $($Result.voucher_no) ($($Result.anchor_id)) ===" -ForegroundColor Cyan
    Write-Host "INTEGRITY: $v" -ForegroundColor $color
    Write-Host "  Manifest self-check:  $($Result.manifest_self.verdict)"
    if ($Result.tally_live) {
        Write-Host "  Tally live check:     $($Result.tally_live.verdict)"
    }
    Write-Host "  Platform alignment:   $($Result.platform.verdict)"
    if ($Result.platform.verdict -eq "PLATFORM_MISMATCH") {
        Write-Host "    manifest hash: $($Result.manifest_self.expected_hash)"
        Write-Host "    server hash:   $($Result.platform.server_content_hash)"
    }
}

$manifestPaths = @()
if ($All) {
    if (Test-Path -LiteralPath $ResultsFile) {
        $results = Get-Content -LiteralPath $ResultsFile -Raw | ConvertFrom-Json
        foreach ($r in $results) {
            if ($r.anchor_id) {
                $p = Get-ManifestPath -Id $r.anchor_id
                if (Test-Path -LiteralPath $p) { $manifestPaths += $p }
            }
        }
    }
} elseif ($AnchorId) {
    $p = Get-ManifestPath -Id $AnchorId
    if (-not (Test-Path -LiteralPath $p)) { throw "Manifest not found: $p" }
    $manifestPaths += $p
} elseif ($VoucherNo) {
    $p = Find-ManifestByVoucherNo -No $VoucherNo
    if (-not $p) { throw "No manifest for voucher $VoucherNo" }
    $manifestPaths += $p
} else {
    throw "Specify -AnchorId, -VoucherNo, or -All"
}

$reports = @()
foreach ($path in $manifestPaths) {
    $manifest = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    $report = Invoke-BPIntegrityCheck -Manifest $manifest -TamperDemo:$SimulateTamper
    Write-IntegrityReport -Result $report
    $reports += $report
}

if ($reports.Count -gt 1) {
    $untampered = ($reports | Where-Object { $_.integrity_verdict -eq "UNTAMPERED" }).Count
    $tampered = ($reports | Where-Object { $_.integrity_verdict -eq "TAMPERED" }).Count
    Write-Host ""
    Write-Host "Summary: $untampered UNTAMPERED, $tampered TAMPERED, $($reports.Count) total" -ForegroundColor $(if ($tampered -eq 0) { "Green" } else { "Yellow" })
}

$reports | ConvertTo-Json -Depth 10

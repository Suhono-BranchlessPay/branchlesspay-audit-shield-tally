# Manual BranchlessPay anchor helper for the M1 sidecar demo.

param(
    [Parameter(Mandatory = $true)]
    [string]$ReferenceId,

    [Parameter(Mandatory = $true)]
    [decimal]$Amount,

    [Parameter(Mandatory = $true)]
    [string]$PartyName,

    [string]$VoucherType = "Sales",
    [string]$Currency = "INR",
    [string]$Date = (Get-Date -Format "yyyy-MM-dd"),
    [string]$Token,
    [string]$ApiUrl = "https://branchlesspay.com/api/v1/anchor"
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($Token)) {
    $repoConfigPath = Join-Path (Split-Path -Parent $PSScriptRoot) "BranchlessPay_Config.tdl"
    $deployedConfigPath = "C:\TallyTDL\BranchlessPay\BranchlessPay_Config.tdl"
    $configPath = @($deployedConfigPath, $repoConfigPath) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($configPath) {
        $configText = Get-Content -LiteralPath $configPath -Raw
        if ($configText -match 'BPLicenseKey\s*:\s*"([^"]+)"') {
            $Token = $Matches[1]
        }
    }
}

if ([string]::IsNullOrWhiteSpace($Token) -or $Token -like "*YOUR_TOKEN_HERE*") {
    throw "Missing token. Pass -Token or set BPLicenseKey in BranchlessPay_Config.tdl."
}

$payload = [ordered]@{
    event_type = "tally_voucher_saved"
    reference_id = $ReferenceId
    amount = $Amount
    currency = $Currency
    timestamp = $Date
    metadata = [ordered]@{
        voucher_type = $VoucherType
        party_name = $PartyName
        erp = "tally"
    }
}

$json = $payload | ConvertTo-Json -Depth 6
$headers = @{
    Authorization = "Bearer $Token"
    Accept = "application/json"
}

Write-Host "Posting $VoucherType #$ReferenceId for $PartyName $Currency $Amount..."
$response = Invoke-RestMethod -Method Post -Uri $ApiUrl -Headers $headers -ContentType "application/json" -Body $json
$jsonOut = $response | ConvertTo-Json -Depth 6
Write-Output $jsonOut
Write-Host $jsonOut

if ($response.anchor_id) {
    $verifyLine = "Verify: https://branchlesspay.com/verify/$($response.anchor_id)"
    Write-Output $verifyLine
    Write-Host ""
    Write-Host $verifyLine
}

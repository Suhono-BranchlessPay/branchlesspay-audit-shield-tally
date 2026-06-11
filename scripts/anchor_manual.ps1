# Manual BranchlessPay anchor — Option B canonical integrity (sidecar v3).

param(
    [Parameter(Mandatory = $true)]
    [string]$ReferenceId,

    [Parameter(Mandatory = $true)]
    [decimal]$Amount,

    [Parameter(Mandatory = $true)]
    [string]$PartyName,

    [string]$VoucherType = "Sales",
    [string]$Currency,
    [string]$Date = (Get-Date -Format "yyyy-MM-dd"),
    [string]$CompanyName,
    [string]$CompanyId,
    [string]$CompanyAddress,
    [string]$PosSystem,
    [string]$LocationId,
    [string]$Token,
    [string]$ApiUrl = "https://branchlesspay.com/api/v1/anchor",
    [switch]$AllowPlatformMismatch
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "bp_payload.ps1")

$configPath = Resolve-BPConfigPath
$bpConfig = Get-BPConfigFromTdl -ConfigPath $configPath

if ([string]::IsNullOrWhiteSpace($Token) -and $bpConfig.token) {
    $Token = $bpConfig.token
}
if ([string]::IsNullOrWhiteSpace($Currency)) {
    $Currency = $bpConfig.currency
}
if ([string]::IsNullOrWhiteSpace($CompanyName) -and $bpConfig.company_name) {
    $CompanyName = $bpConfig.company_name
}
if ([string]::IsNullOrWhiteSpace($CompanyId) -and $bpConfig.company_id) {
    $CompanyId = $bpConfig.company_id
}
if ([string]::IsNullOrWhiteSpace($CompanyAddress) -and $bpConfig.company_address) {
    $CompanyAddress = $bpConfig.company_address
}
if ([string]::IsNullOrWhiteSpace($PosSystem) -and $bpConfig.pos_system) {
    $PosSystem = $bpConfig.pos_system
}
if ([string]::IsNullOrWhiteSpace($LocationId) -and $bpConfig.location_id) {
    $LocationId = $bpConfig.location_id
}
if ([string]::IsNullOrWhiteSpace($CompanyName)) {
    $CompanyName = "BranchlessPay Inc"
}
if ([string]::IsNullOrWhiteSpace($PosSystem)) {
    $PosSystem = "Tally Prime"
}
if ([string]::IsNullOrWhiteSpace($CompanyAddress)) {
    $CompanyAddress = "India"
}

if ([string]::IsNullOrWhiteSpace($Token) -or $Token -like "*YOUR_TOKEN_HERE*") {
    throw "Missing token. Pass -Token or set BPLicenseKey in BranchlessPay_Config.tdl."
}

$payload = New-BPAnchorPayload `
    -VoucherNumber $ReferenceId `
    -Amount $Amount `
    -PartyName $PartyName `
    -VoucherType $VoucherType `
    -Currency $Currency `
    -VoucherDate $Date `
    -CompanyName $CompanyName `
    -CompanyId $CompanyId `
    -CompanyAddress $CompanyAddress `
    -PosSystem $PosSystem `
    -LocationId $LocationId

$json = ConvertTo-BPJsonObject -Dictionary $payload
$headers = @{
    Authorization = "Bearer $Token"
    Accept = "application/json"
}

Write-Host "Posting $VoucherType $($payload.reference_id) for $PartyName $Currency $Amount..."
Write-Host "  company:        $CompanyName"
Write-Host "  voucher_date:   $($payload.voucher_date)"
Write-Host "  anchor_time:    $($payload.anchor_time)"
Write-Host "  hash_algorithm: $($payload.hash_algorithm)"
Write-Host "  content_hash:   $($payload.content_hash)"

$response = Invoke-RestMethod -Method Post -Uri $ApiUrl -Headers $headers -ContentType "application/json" -Body $json
$alignment = Test-BPPlatformAlignment -ClientHash $payload.content_hash -ServerHash ([string]$response.content_hash)

Write-Host "  platform:       $($alignment.verdict)" -ForegroundColor $(if ($alignment.match) { "Green" } else { "Yellow" })
if (-not $alignment.match) {
    Write-Host "    client: $($alignment.client_hash)"
    Write-Host "    server: $($alignment.server_hash)"
    Write-Host "    BP must deploy Option B - see docs/BP_OPTION_B_HASH.md"
    if (-not $AllowPlatformMismatch) {
        throw "PLATFORM_MISMATCH: client hash != server hash. Re-run with -AllowPlatformMismatch for legacy API, or deploy server Option B."
    }
}

$jsonOut = $response | ConvertTo-Json -Depth 6
Write-Output $jsonOut
Write-Host $jsonOut

if ($response.anchor_id) {
    $manifestPath = Save-BPIntegrityManifest `
        -Payload $payload `
        -AnchorId $response.anchor_id `
        -ServerContentHash ([string]$response.content_hash)
    Write-Host "  manifest:       $manifestPath"
    $self = Test-BPIntegrity -Payload $payload -ExpectedHash $payload.content_hash
    Write-Host "  integrity:        $($self.verdict)"

    $verifyLine = "Verify: https://branchlesspay.com/verify/$($response.anchor_id)"
    Write-Output $verifyLine
    Write-Host ""
    Write-Host $verifyLine
}

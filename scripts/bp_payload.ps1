# BranchlessPay anchor payload — Option B canonical integrity (v3).
# Single truth: content_hash = SHA256(canonical_json)
# Serialization matches Python json.dumps(sort_keys=True, ensure_ascii=False, separators=(', ', ': '))

$script:BPHashExcludedKeys = @("content_hash", "canonical_json", "hash_algorithm")
$script:BPHashAlgorithm = "SHA256"

function Get-BPVoucherTypePrefix {
    param([string]$VoucherType)
    switch ($VoucherType) {
        "Sales" { return "SAL" }
        "Purchase" { return "PUR" }
        "Payment" { return "PAY" }
        "Receipt" { return "REC" }
        "Journal" { return "JRN" }
        "Contra" { return "CTR" }
        "Credit Note" { return "CRN" }
        "Debit Note" { return "DBN" }
        default {
            $letters = ($VoucherType -replace "[^A-Za-z]", "").ToUpper()
            if ($letters.Length -ge 3) { return $letters.Substring(0, 3) }
            if ($letters.Length -gt 0) { return ($letters + "XXX").Substring(0, 3) }
            return "VCH"
        }
    }
}

function Format-BPVoucherReferenceId {
    param(
        [string]$VoucherType,
        [string]$VoucherNumber
    )
    $trimmed = $VoucherNumber.Trim()
    if ($trimmed -match "^[A-Z]{2,4}-\d{6}$") {
        return $trimmed
    }
    $digits = ($trimmed -replace "\D", "")
    if ([string]::IsNullOrWhiteSpace($digits)) {
        throw "Invalid voucher number: $VoucherNumber"
    }
    $prefix = Get-BPVoucherTypePrefix -VoucherType $VoucherType
    return "{0}-{1:D6}" -f $prefix, [int]$digits
}

function Get-BPConfigFromTdl {
    param([string]$ConfigPath)
    $result = [ordered]@{
        company_name = ""
        company_id = ""
        company_address = ""
        pos_system = "Tally Prime"
        location_id = ""
        currency = "INR"
        token = ""
    }
    if (-not $ConfigPath -or -not (Test-Path -LiteralPath $ConfigPath)) {
        return $result
    }
    $configText = Get-Content -LiteralPath $ConfigPath -Raw
    if ($configText -match 'BPLicenseKey\s*:\s*"([^"]+)"') { $result.token = $Matches[1] }
    if ($configText -match 'BPCompanyName\s*:\s*"([^"]+)"') { $result.company_name = $Matches[1] }
    if ($configText -match 'BPCompanyId\s*:\s*"([^"]+)"') { $result.company_id = $Matches[1] }
    if ($configText -match 'BPCompanyAddress\s*:\s*"([^"]+)"') { $result.company_address = $Matches[1] }
    if ($configText -match 'BPPosSystem\s*:\s*"([^"]+)"') { $result.pos_system = $Matches[1] }
    if ($configText -match 'BPLocationId\s*:\s*"([^"]+)"') { $result.location_id = $Matches[1] }
    if ($configText -match 'BPCurrencyDefault\s*:\s*"([^"]+)"') { $result.currency = $Matches[1] }
    return $result
}

function Resolve-BPLocationId {
    param(
        [string]$LocationId,
        [string]$CompanyId,
        [string]$CompanyName
    )
    if (-not [string]::IsNullOrWhiteSpace($LocationId)) { return $LocationId.Trim() }
    if (-not [string]::IsNullOrWhiteSpace($CompanyId)) { return $CompanyId.Trim() }
    if (-not [string]::IsNullOrWhiteSpace($CompanyName)) { return $CompanyName.Trim() }
    return "TALLY-LOCAL"
}

function Resolve-BPConfigPath {
    $repoConfigPath = Join-Path (Split-Path -Parent $PSScriptRoot) "BranchlessPay_Config.tdl"
    $deployedConfigPath = "C:\TallyTDL\BranchlessPay\BranchlessPay_Config.tdl"
    return @($deployedConfigPath, $repoConfigPath) | Where-Object { Test-Path $_ } | Select-Object -First 1
}

function Format-BPJsonFloat {
    param([decimal]$Value)
    if ($Value -eq [decimal]::Truncate($Value)) {
        return "{0}.0" -f [int][decimal]::Truncate($Value)
    }
    return $Value.ToString([System.Globalization.CultureInfo]::InvariantCulture).TrimEnd('0').TrimEnd('.')
}

function ConvertTo-BPJsonValue {
    param($Value)
    if ($null -eq $Value) { return "null" }
    if ($Value -is [bool]) { return $(if ($Value) { "true" } else { "false" }) }
    $numericType = $Value.GetType()
    if ($numericType -eq [byte] -or $numericType.FullName -match '^(System\.)?(SByte|Int16|UInt16|Int32|UInt32|Int64|UInt64)$') {
        return $Value.ToString([System.Globalization.CultureInfo]::InvariantCulture)
    }
    if ($Value -is [decimal] -or $Value -is [double] -or $Value -is [float]) {
        return Format-BPJsonFloat -Value ([decimal]$Value)
    }
    if ($Value -is [System.Collections.IDictionary]) {
        return ConvertTo-BPJsonObject -Dictionary $Value
    }
    $escaped = ($Value.ToString() -replace '\\', '\\' -replace '"', '\"' -replace "`r", '\r' -replace "`n", '\n' -replace "`t", '\t')
    return "`"$escaped`""
}

function ConvertTo-BPJsonObject {
    param([System.Collections.IDictionary]$Dictionary)
    $keys = @($Dictionary.Keys | Sort-Object)
    $parts = @()
    foreach ($key in $keys) {
        $parts += "`"$key`": $(ConvertTo-BPJsonValue $Dictionary[$key])"
    }
    return "{" + ($parts -join ", ") + "}"
}

function Get-BPHashDomain {
    param([System.Collections.IDictionary]$Payload)
    $clone = [ordered]@{}
    foreach ($key in $Payload.Keys) {
        if ($script:BPHashExcludedKeys -contains $key) { continue }
        $clone[$key] = $Payload[$key]
    }
    return $clone
}

function Get-BPCanonicalJson {
    param([System.Collections.IDictionary]$Payload)
    return ConvertTo-BPJsonObject -Dictionary (Get-BPHashDomain -Payload $Payload)
}

function Get-BPContentHashFromCanonicalJson {
    param([string]$CanonicalJson)
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($CanonicalJson)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        return ([BitConverter]::ToString($sha.ComputeHash($bytes)) -replace '-', '').ToLowerInvariant()
    } finally {
        $sha.Dispose()
    }
}

function Get-BPContentHash {
    param([System.Collections.IDictionary]$Payload)
    return Get-BPContentHashFromCanonicalJson -CanonicalJson (Get-BPCanonicalJson -Payload $Payload)
}

function Set-BPIntegrityFields {
    param([System.Collections.IDictionary]$Payload)
    $canonical = Get-BPCanonicalJson -Payload $Payload
    $Payload.canonical_json = $canonical
    $Payload.hash_algorithm = $script:BPHashAlgorithm
    $Payload.content_hash = Get-BPContentHashFromCanonicalJson -CanonicalJson $canonical
    return $Payload
}

function Test-BPPlatformAlignment {
    param(
        [string]$ClientHash,
        [string]$ServerHash
    )
    $aligned = ($ClientHash -eq $ServerHash)
    return [ordered]@{
        verdict = if ($aligned) { "PLATFORM_ALIGNED" } else { "PLATFORM_MISMATCH" }
        client_hash = $ClientHash
        server_hash = $ServerHash
        match = $aligned
    }
}

function New-BPAnchorPayload {
    param(
        [string]$VoucherNumber,
        [string]$ReferenceId,
        [decimal]$Amount,
        [string]$PartyName,
        [string]$VoucherType = "Sales",
        [string]$Currency = "INR",
        [string]$VoucherDate,
        [string]$CompanyName = "",
        [string]$CompanyId = "",
        [string]$CompanyAddress = "",
        [string]$PosSystem = "Tally Prime",
        [string]$LocationId = "",
        [string]$AnchorTimeUtc,
        [string]$EventType = "tally_voucher_saved",
        [switch]$IncludeBusinessFields
    )

    if (-not $PSBoundParameters.ContainsKey("IncludeBusinessFields")) {
        $IncludeBusinessFields = $true
    }

    $rawNumber = if (-not [string]::IsNullOrWhiteSpace($VoucherNumber)) { $VoucherNumber } else { $ReferenceId }
    if ([string]::IsNullOrWhiteSpace($rawNumber)) {
        throw "Voucher number is required."
    }

    $voucherNo = Format-BPVoucherReferenceId -VoucherType $VoucherType -VoucherNumber $rawNumber
    if ([string]::IsNullOrWhiteSpace($AnchorTimeUtc)) {
        $AnchorTimeUtc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ss.fffZ")
    }

    $metadata = [ordered]@{
        company_name = $CompanyName
        erp = "tally"
        party_name = $PartyName
        voucher_no = $voucherNo
        voucher_type = $VoucherType
    }
    if (-not [string]::IsNullOrWhiteSpace($CompanyId)) {
        $metadata.company_id = $CompanyId
    }

    $payload = [ordered]@{
        event_type = $EventType
        reference_id = $voucherNo
        voucher_date = $VoucherDate
        anchor_time = $AnchorTimeUtc
        amount = $Amount
        currency = $Currency
        metadata = $metadata
        timestamp = $AnchorTimeUtc
    }

    if ($IncludeBusinessFields) {
        $location = Resolve-BPLocationId -LocationId $LocationId -CompanyId $CompanyId -CompanyName $CompanyName
        $metadata.business_address = $CompanyAddress
        $metadata.business_name = $CompanyName
        $metadata.location_id = $location
        $metadata.pos_system = $PosSystem

        $payload.business = [ordered]@{
            address = $CompanyAddress
            location_id = $location
            name = $CompanyName
            pos_system = $PosSystem
        }
        $payload.business_address = $CompanyAddress
        $payload.business_name = $CompanyName
        $payload.location_id = $location
        $payload.pos_system = $PosSystem
    }

    return Set-BPIntegrityFields -Payload $payload
}

function Save-BPIntegrityManifest {
    param(
        [System.Collections.IDictionary]$Payload,
        [string]$AnchorId,
        [string]$ServerContentHash,
        [string]$ManifestDir
    )

    if ([string]::IsNullOrWhiteSpace($ManifestDir)) {
        $ManifestDir = Join-Path (Split-Path -Parent $PSScriptRoot) "data\integrity_manifests"
    }
    if (-not (Test-Path -LiteralPath $ManifestDir)) {
        New-Item -ItemType Directory -Path $ManifestDir -Force | Out-Null
    }

    $alignment = Test-BPPlatformAlignment -ClientHash $Payload.content_hash -ServerHash $ServerContentHash
    $hashDomain = Get-BPHashDomain -Payload $Payload
    $manifest = [ordered]@{
        schema_version = "2"
        hash_algorithm = $script:BPHashAlgorithm
        anchor_id = $AnchorId
        voucher_no = $hashDomain.reference_id
        canonical_json = [string]$Payload.canonical_json
        content_hash = [string]$Payload.content_hash
        server_content_hash = $ServerContentHash
        platform_alignment = $alignment.verdict
        payload = $hashDomain
        saved_at_utc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ss.fffZ")
    }

    $path = Join-Path $ManifestDir "$AnchorId.json"
    $manifest | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $path -Encoding UTF8
    return $path
}

function Test-BPIntegrity {
    param(
        [System.Collections.IDictionary]$Payload,
        [string]$ExpectedHash
    )

    $canonical = if ($Payload.canonical_json) { [string]$Payload.canonical_json } else { Get-BPCanonicalJson -Payload $Payload }
    $recomputed = Get-BPContentHashFromCanonicalJson -CanonicalJson $canonical
    $match = ($recomputed -eq $ExpectedHash)
    return [ordered]@{
        verdict = if ($match) { "UNTAMPERED" } else { "TAMPERED" }
        recomputed_hash = $recomputed
        expected_hash = $ExpectedHash
        match = $match
        canonical_json = $canonical
    }
}

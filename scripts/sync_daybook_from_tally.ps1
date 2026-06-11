# Sync Day Book from Tally XML export -> data/daybook_vouchers.json
# Run while Tally has BranchlessPay Inc open on port 9000.

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "bp_payload.ps1")
$repoRoot = if ($PSScriptRoot) { Split-Path -Parent $PSScriptRoot } else { (Get-Location).Path }
$outFile = Join-Path $repoRoot "data\daybook_vouchers.json"

$xml = @'
<ENVELOPE>
  <HEADER><TALLYREQUEST>Export Data</TALLYREQUEST></HEADER>
  <BODY>
    <EXPORTDATA>
      <REQUESTDESC>
        <REPORTNAME>Day Book</REPORTNAME>
        <STATICVARIABLES>
          <SVEXPORTFORMAT>$$SysName:XML</SVEXPORTFORMAT>
          <SVFROMDATE>20260401</SVFROMDATE>
          <SVTODATE>20260401</SVTODATE>
          <SVCURRENTCOMPANY>BranchlessPay Inc</SVCURRENTCOMPANY>
        </STATICVARIABLES>
      </REQUESTDESC>
    </EXPORTDATA>
  </BODY>
</ENVELOPE>
'@

$r = Invoke-WebRequest -Uri "http://127.0.0.1:9000" -Method POST -Body $xml -ContentType "text/xml" -UseBasicParsing -TimeoutSec 60
[xml]$doc = $r.Content
$companyName = "BranchlessPay Inc"
$entries = @()

foreach ($v in $doc.SelectNodes("//VOUCHER")) {
    $type = $v.GetAttribute("VCHTYPE")
    if (-not $type) { continue }
    $ref = ($v.SelectSingleNode("VOUCHERNUMBER") | ForEach-Object { $_.InnerText })
    if (-not $ref) { continue }
    $party = ($v.SelectSingleNode("PARTYLEDGERNAME") | ForEach-Object { $_.InnerText })
    if (-not $party) { $party = ($v.SelectSingleNode("PARTYNAME") | ForEach-Object { $_.InnerText }) }
    if ($type -eq "Receipt" -and $party -eq "Cash") {
        $other = $v.SelectNodes(".//ALLLEDGERENTRIES.LIST/LEDGERNAME") | ForEach-Object { $_.InnerText } | Where-Object { $_ -and $_ -ne "Cash" } | Select-Object -First 1
        if ($other) { $party = $other }
    }
    if ($type -eq "Journal" -and $party -eq "Cash") {
        $other = $v.SelectNodes(".//ALLLEDGERENTRIES.LIST/LEDGERNAME") | ForEach-Object { $_.InnerText } | Where-Object { $_ -and $_ -ne "Cash" } | Select-Object -First 1
        if ($other) { $party = $other }
    }

    $amountNode = $v.SelectNodes(".//AMOUNT") | Where-Object { $_.InnerText -and [decimal]$_.InnerText -ne 0 } | Select-Object -First 1
    if (-not $amountNode) { continue }
    $amount = [Math]::Abs([decimal]$amountNode.InnerText)

    $voucherNo = Format-BPVoucherReferenceId -VoucherType $type -VoucherNumber $ref

    $entries += [ordered]@{
        reference_id = $ref
        voucher_no = $voucherNo
        voucher_type = $type
        party_name = $party
        amount = $amount
        date = "2026-04-01"
        company_name = $companyName
        note = "Synced from Tally Day Book"
    }
}

if ($entries.Count -eq 0) { throw "No vouchers parsed from Day Book export." }

$entries | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $outFile -Encoding UTF8
Write-Host "Wrote $($entries.Count) vouchers to $outFile" -ForegroundColor Green
$entries | ForEach-Object { Write-Host ("  {0} {1} {2} {3}" -f $_.voucher_type, $_.voucher_no, $_.party_name, $_.amount) }

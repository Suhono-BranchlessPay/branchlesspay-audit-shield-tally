# Create M2 master + vouchers in Tally via XML API (port 9000).
# Requires: Tally open with BranchlessPay Inc loaded.

$ErrorActionPreference = "Stop"
$TallyUrl = "http://127.0.0.1:9000"
$Company = "BranchlessPay Inc"
$Date = "20260401"

function Invoke-TallyXml([string]$Body) {
    $r = Invoke-WebRequest -Uri $TallyUrl -Method POST -Body $Body -ContentType "text/xml" -UseBasicParsing -TimeoutSec 60
    if ($r.Content -match '<LINEERROR>([^<]+)</LINEERROR>') { throw $Matches[1] }
    return $r.Content
}

function New-Ledger([string]$Name, [string]$Parent) {
    $xml = @"
<ENVELOPE>
  <HEADER><TALLYREQUEST>Import Data</TALLYREQUEST></HEADER>
  <BODY>
    <IMPORTDATA>
      <REQUESTDESC>
        <REPORTNAME>All Masters</REPORTNAME>
        <STATICVARIABLES><SVCURRENTCOMPANY>$Company</SVCURRENTCOMPANY></STATICVARIABLES>
      </REQUESTDESC>
      <REQUESTDATA>
        <TALLYMESSAGE xmlns:UDF="TallyUDF">
          <LEDGER NAME="$Name" ACTION="Create">
            <NAME>$Name</NAME>
            <PARENT>$Parent</PARENT>
          </LEDGER>
        </TALLYMESSAGE>
      </REQUESTDATA>
    </IMPORTDATA>
  </BODY>
</ENVELOPE>
"@
    try { Invoke-TallyXml $xml | Out-Null } catch { Write-Host "  Ledger $Name : $($_.Exception.Message)" -ForegroundColor Yellow }
}

function Import-Voucher([string]$Type, [string]$Party, [string]$Dr, [string]$Cr, [decimal]$Amount, [string]$Narration) {
    $neg = -1 * $Amount
    $xml = @"
<ENVELOPE>
  <HEADER><TALLYREQUEST>Import Data</TALLYREQUEST></HEADER>
  <BODY>
    <IMPORTDATA>
      <REQUESTDESC>
        <REPORTNAME>Vouchers</REPORTNAME>
        <STATICVARIABLES><SVCURRENTCOMPANY>$Company</SVCURRENTCOMPANY></STATICVARIABLES>
      </REQUESTDESC>
      <REQUESTDATA>
        <TALLYMESSAGE xmlns:UDF="TallyUDF">
          <VOUCHER VCHTYPE="$Type" ACTION="Create">
            <DATE>$Date</DATE>
            <VOUCHERTYPENAME>$Type</VOUCHERTYPENAME>
            <NARRATION>$Narration</NARRATION>
            <PARTYLEDGERNAME>$Party</PARTYLEDGERNAME>
            <ALLLEDGERENTRIES.LIST>
              <LEDGERNAME>$Dr</LEDGERNAME>
              <ISDEEMEDPOSITIVE>Yes</ISDEEMEDPOSITIVE>
              <ISPARTYLEDGER>Yes</ISPARTYLEDGER>
              <AMOUNT>$neg</AMOUNT>
            </ALLLEDGERENTRIES.LIST>
            <ALLLEDGERENTRIES.LIST>
              <LEDGERNAME>$Cr</LEDGERNAME>
              <ISDEEMEDPOSITIVE>No</ISDEEMEDPOSITIVE>
              <AMOUNT>$Amount</AMOUNT>
            </ALLLEDGERENTRIES.LIST>
          </VOUCHER>
        </TALLYMESSAGE>
      </REQUESTDATA>
    </IMPORTDATA>
  </BODY>
</ENVELOPE>
"@
    $resp = Invoke-TallyXml $xml
    $id = [regex]::Match($resp, '<LASTVCHID>(\d+)</LASTVCHID>').Groups[1].Value
    Write-Host "  $Type created (vch id $id)" -ForegroundColor Green
}

Write-Host "M2 ledgers..." -ForegroundColor Cyan
New-Ledger "Purchase_accounts" "Purchase Accounts"
New-Ledger "Office Expenses" "Indirect Expenses"

Write-Host "M2 vouchers..." -ForegroundColor Cyan
Import-Voucher "Purchase" "ABC Trading" "ABC Trading" "Purchase_accounts" 500 "BP M2 Purchase #1"
Import-Voucher "Payment" "ABC Trading" "ABC Trading" "Cash" 200 "BP M2 Payment #1"
Import-Voucher "Receipt" "Karera AR" "Cash" "Karera AR" 150 "BP M2 Receipt #1"
Import-Voucher "Journal" "Office Expenses" "Office Expenses" "Cash" 50 "BP M2 Journal #1"

Write-Host "Run: scripts\sync_daybook_from_tally.ps1 then scripts\anchor_batch.ps1 -Only M2" -ForegroundColor Green

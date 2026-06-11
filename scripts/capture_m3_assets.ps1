# Save anchor batch output and verify-page captures for M3 screenshots.

param(
    [string]$ResultsFile = (Join-Path (Split-Path -Parent $PSScriptRoot) "data\anchor_results.json"),
    [string]$ScreenshotDir = (Join-Path (Split-Path -Parent $PSScriptRoot) "docs\screenshots")
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path $ScreenshotDir | Out-Null

if (-not (Test-Path $ResultsFile)) {
    throw "Run anchor_batch.ps1 first. Missing: $ResultsFile"
}

$results = Get-Content -LiteralPath $ResultsFile -Raw | ConvertFrom-Json

# 05 — text capture of anchor results
$lines = @("BranchlessPay Audit Shield - anchor batch results", ("Generated: {0}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss")), "")
foreach ($r in $results) {
    $lines += ("{0} #{1} | {2} | INR {3} | status={4}" -f $r.voucher_type, $r.reference_id, $r.party_name, $r.amount, $r.status)
    if ($r.verify_url) { $lines += ("  -> {0}" -f $r.verify_url) }
    if ($r.error) { $lines += ("  ERROR: {0}" -f $r.error) }
    $lines += ""
}
$textPath = Join-Path $ScreenshotDir "05_anchor_script_output.txt"
$lines -join "`r`n" | Set-Content -LiteralPath $textPath -Encoding UTF8

Add-Type -AssemblyName System.Drawing
$font = New-Object System.Drawing.Font("Consolas", 14)
$bmp = New-Object System.Drawing.Bitmap 1280, 720
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::FromArgb(255, 248, 249, 250))
$brush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 30, 30, 30))
$y = 20
foreach ($line in $lines) {
    if ($y -gt 680) { break }
    $g.DrawString($line, $font, $brush, 24, $y)
    $y += 22
}
$pngPath = Join-Path $ScreenshotDir "05_anchor_script_output.png"
$bmp.Save($pngPath, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose(); $font.Dispose(); $brush.Dispose()

# 06 — fetch verify HTML for Sales #6 (primary M1 proof)
$primary = $results | Where-Object { $_.reference_id -eq "6" -and $_.voucher_type -eq "Sales" } | Select-Object -First 1
if (-not $primary) {
    $primary = [pscustomobject]@{ verify_url = "https://branchlesspay.com/verify/160646d2-a9ff-474d-9d3e-84c3bd297d04" }
}
$htmlPath = Join-Path $ScreenshotDir "06_verify_online.html"
try {
    $html = Invoke-WebRequest -Uri $primary.verify_url -UseBasicParsing -TimeoutSec 30
    $html.Content | Set-Content -LiteralPath $htmlPath -Encoding UTF8
} catch {
    "<html><body><p>Fetch failed: $($_.Exception.Message)</p></body></html>" | Set-Content $htmlPath
}

# Try headless browser screenshot for 06
$edge = @(
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1

$png06 = Join-Path $ScreenshotDir "06_verify_online.png"
if ($edge) {
    & $edge --headless --disable-gpu --window-size=1280,900 --screenshot="$png06" $primary.verify_url 2>$null
}

Write-Host "Saved:" -ForegroundColor Green
Write-Host "  $textPath"
Write-Host "  $pngPath"
Write-Host "  $htmlPath"
if (Test-Path $png06) { Write-Host "  $png06" } else { Write-Host "  (06 PNG: open verify URL in browser and screenshot)" -ForegroundColor Yellow }

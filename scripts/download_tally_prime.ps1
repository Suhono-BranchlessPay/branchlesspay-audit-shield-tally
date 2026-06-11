# Download official TallyPrime 7.0 Full installer (India mirror)
# Source: tallysolutions.com DownloadUtility-india.js file ID 952

$ErrorActionPreference = "Stop"

$Url = "https://tallymirror.tallysolutions.com/download_centre/Rel.7.0/TP/Full/setup.exe"
$ExpectedSha256 = "1892309dc6a1d9ce10e47de28e78a177109f9bf7e6dd81bbc616516df8a996f5"
$DestDir = Join-Path $env:USERPROFILE "Downloads\TallyPrime"
$DestFile = Join-Path $DestDir "TallyPrime-7.0-setup.exe"

New-Item -ItemType Directory -Path $DestDir -Force | Out-Null

Write-Host "Downloading TallyPrime 7.0 from official mirror..."
Write-Host "URL: $Url"
Write-Host "Save to: $DestFile"

curl.exe -L $Url -o $DestFile --retry 3 --retry-delay 2

if (-not (Test-Path $DestFile)) {
    Write-Host "ERROR: download failed"
    exit 1
}

$sizeMb = [math]::Round((Get-Item $DestFile).Length / 1MB, 1)
Write-Host "Downloaded: $sizeMb MB"

Write-Host "Verifying SHA-256..."
$hash = (Get-FileHash $DestFile -Algorithm SHA256).Hash.ToLower()
if ($hash -ne $ExpectedSha256) {
    Write-Host "WARNING: SHA-256 mismatch!"
    Write-Host "  Expected: $ExpectedSha256"
    Write-Host "  Got:      $hash"
    Write-Host "Do not install if file may be corrupted. See:"
    Write-Host "  https://help.tallysolutions.com/how-to-verify-your-tallyprime-version-through-sha-256/"
} else {
    Write-Host "SHA-256 OK"
}

Write-Host ""
Write-Host "Next: run installer"
Write-Host "  Start-Process '$DestFile'"
Write-Host "Install path should be: C:\Program Files\TallyPrime"
Write-Host "Then run: scripts\install_tdl_windows.ps1"

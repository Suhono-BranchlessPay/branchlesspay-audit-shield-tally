# Remove TallyPrime / TallyPrime Edit Log from Windows (local dev reset)
# Run PowerShell as Administrator

$ErrorActionPreference = "Stop"

Write-Host "Stopping Tally processes..."
Get-Process -Name "tally*","tallygateway*","tallymigration*","tallyscheduler*" -ErrorAction SilentlyContinue |
    Stop-Process -Force -ErrorAction SilentlyContinue

$service = Get-Service -Name "Tally Scheduler 1.0" -ErrorAction SilentlyContinue
if ($service -and $service.Status -eq 'Running') {
    Write-Host "Stopping service: Tally Scheduler 1.0"
    Stop-Service -Name "Tally Scheduler 1.0" -Force -ErrorAction SilentlyContinue
}

Start-Sleep -Seconds 3

$RemovePaths = @(
    "C:\Program Files\TallyPrime",
    "C:\Program Files (x86)\TallyPrime",
    "C:\Program Files\TallyPrimeEditLog",
    "C:\Program Files (x86)\TallyPrimeEditLog",
    "C:\Users\Public\TallyPrime",
    "C:\Users\Public\TallyPrimeEditLog"
)

foreach ($path in $RemovePaths) {
    if (Test-Path $path) {
        Write-Host "Removing: $path"
        Remove-Item $path -Recurse -Force -ErrorAction Stop
        Write-Host "  OK"
    } else {
        Write-Host "Skip (not found): $path"
    }
}

$ShortcutPaths = @(
    "$env:PUBLIC\Desktop\TallyPrime*.lnk",
    "$env:USERPROFILE\Desktop\TallyPrime*.lnk",
    "$env:PUBLIC\Desktop\Tally*.lnk",
    "$env:USERPROFILE\Desktop\Tally*.lnk"
)
foreach ($pattern in $ShortcutPaths) {
    Get-Item $pattern -ErrorAction SilentlyContinue | ForEach-Object {
        Write-Host "Removing shortcut: $($_.FullName)"
        Remove-Item $_.FullName -Force
    }
}

Write-Host ""
Write-Host "Uninstall complete. TDL source kept at C:\TallyTDL\BranchlessPay"

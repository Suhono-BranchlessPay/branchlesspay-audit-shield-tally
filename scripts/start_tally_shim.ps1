# Start local BranchlessPay HTTP shim for Tally (PowerShell, no Python required)

$ErrorActionPreference = "Stop"
$Port = 8787
$Shim = Join-Path $PSScriptRoot "tally_http_shim.ps1"

function Test-ShimPort {
    param([int]$PortNum)
    try {
        $c = New-Object System.Net.Sockets.TcpClient
        $c.Connect("127.0.0.1", $PortNum)
        $c.Close()
        return $true
    } catch {
        return $false
    }
}

if (Test-ShimPort -PortNum $Port) {
    Write-Host "Shim already running on port $Port"
    exit 0
}

Start-Process powershell -ArgumentList @(
    "-NoProfile",
    "-ExecutionPolicy", "Bypass",
    "-File", $Shim
) -WindowStyle Hidden

Start-Sleep -Seconds 2
if (Test-ShimPort -PortNum $Port) {
    Write-Host "Shim started: http://127.0.0.1:$Port/"
} else {
    Write-Host "WARNING: Shim may not have started. Run manually:"
    Write-Host "  powershell -ExecutionPolicy Bypass -File `"$Shim`""
    exit 1
}

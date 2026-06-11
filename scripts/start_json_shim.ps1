# Start BranchlessPay JSON shim for Tally (run once before testing)



$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

$shim = Join-Path $scriptDir "tally_json_shim.ps1"



Get-CimInstance Win32_Process -ErrorAction SilentlyContinue |

    Where-Object { $_.CommandLine -like "*tally_json_shim.ps1*" } |

    ForEach-Object {

        Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue

        Write-Host "Stopped old shim PID $($_.ProcessId)"

    }



Start-Sleep -Seconds 2



Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$shim`"" -WindowStyle Minimized

Start-Sleep -Seconds 2

Write-Host "JSON shim started on http://127.0.0.1:8787/anchor"

Write-Host "Fallback BPApiUrl: http://127.0.0.1:8787/anchor"



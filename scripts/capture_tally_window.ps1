# Capture TallyPrime window screenshots for M3 (01-04).
# Prerequisite: Tally open on the target screen.
# Usage: cd repo; .\scripts\capture_tally_window.ps1 -Label gateway_menu

param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("gateway_menu", "tdl_loaded", "daybook_voucher", "voucher_marker")]
    [string]$Label,
    [int]$WaitSeconds = 5
)

$repoRoot = if ($PSScriptRoot) { Split-Path -Parent $PSScriptRoot } else { (Get-Location).Path }
$ScreenshotDir = Join-Path $repoRoot "docs\screenshots"
New-Item -ItemType Directory -Force -Path $ScreenshotDir | Out-Null

$map = @{
    gateway_menu = "01_gateway_menu.png"
    tdl_loaded = "02_tdl_loaded.png"
    daybook_voucher = "03_daybook_voucher.png"
    voucher_marker = "04_voucher_marker_v135.png"
}

$out = Join-Path $ScreenshotDir $map[$Label]

Write-Host "Waiting ${WaitSeconds}s - show Tally on the correct screen..." -ForegroundColor Yellow
Start-Sleep -Seconds $WaitSeconds

$proc = Get-Process -Name tally -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $proc) {
    throw "Tally not running. Open TallyPrime (Educational Mode -> Branchlesspay Inc) first."
}

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class NativeRect {
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
}
"@

[NativeRect]::ShowWindow($proc.MainWindowHandle, 3) | Out-Null
[NativeRect]::SetForegroundWindow($proc.MainWindowHandle) | Out-Null
Start-Sleep -Seconds 1

$rect = New-Object NativeRect+RECT
[NativeRect]::GetWindowRect($proc.MainWindowHandle, [ref]$rect) | Out-Null
$w = $rect.Right - $rect.Left
$h = $rect.Bottom - $rect.Top
if ($w -le 0 -or $h -le 0) { throw "Tally window size invalid. Restore/maximize Tally window." }

Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms
$bmp = New-Object System.Drawing.Bitmap $w, $h
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($rect.Left, $rect.Top, 0, 0, (New-Object System.Drawing.Size $w, $h))
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

Write-Host "Saved: $out ($w x $h)" -ForegroundColor Green

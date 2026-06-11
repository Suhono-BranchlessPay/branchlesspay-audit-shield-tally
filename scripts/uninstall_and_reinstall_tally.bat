@echo off
:: Run as Administrator — full Tally uninstall + launch fresh TallyPrime installer
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting Administrator rights...
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo Stopping Tally services and processes...
sc stop "Tally Scheduler 1.0" >nul 2>&1
taskkill /F /IM tally.exe >nul 2>&1
taskkill /F /IM tallyscheduler.exe >nul 2>&1
taskkill /F /IM tallygatewayserver.exe >nul 2>&1
taskkill /F /IM tallymigrationtool.exe >nul 2>&1
timeout /t 3 /nobreak >nul

powershell -ExecutionPolicy Bypass -File "%~dp0uninstall_tally_windows.ps1"
if errorlevel 1 (
    echo Uninstall had errors. Check output above.
    pause
    exit /b 1
)

set INSTALLER=%USERPROFILE%\Downloads\TallyPrime\TallyPrime-7.0-setup.exe
if exist "%INSTALLER%" (
    echo.
    echo Launching TallyPrime 7.0 installer...
    echo IMPORTANT: Install to default path C:\Program Files\TallyPrime
    echo            Do NOT install TallyPrime Edit Log.
    start "" "%INSTALLER%"
) else (
    echo Installer not found: %INSTALLER%
    echo Run download_tally_prime.ps1 first.
    pause
    exit /b 1
)

echo.
echo After install completes, run install_tdl_windows.ps1
pause

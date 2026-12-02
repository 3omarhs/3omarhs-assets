@echo off
:: ============================================================
::  AnyDesk Support & Maintenance Tool
::  SIROCo MENA - IT Support Utility
:: ------------------------------------------------------------
::  Safely restarts the AnyDesk service, clears temporary
::  trace/cache files, and shows the local AnyDesk ID so a
::  technician can confirm connectivity after a reset.
::
::  It does NOT modify licensing, ownership, or configuration
::  files. It only touches disposable log/cache data that
::  AnyDesk regenerates automatically.
:: ============================================================

title AnyDesk Support & Maintenance Tool - SIROCo MENA
color 0B

:: --- Self-elevate to Administrator ---
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo.
echo ============================================================
echo   AnyDesk Support ^& Maintenance Tool
echo ============================================================
echo.

:: 1. Stop the AnyDesk service and background process
echo [1/5] Stopping AnyDesk service...
sc stop AnyDesk >nul 2>&1
net stop AnyDesk  >nul 2>&1
taskkill /f /im AnyDesk.exe >nul 2>&1
timeout /t 3 /nobreak >nul

:: 2. Clear temporary trace / log files (safe, auto-regenerated)
echo [2/5] Clearing temporary trace and log files...
set "ROAMING=%USERPROFILE%\AppData\Roaming\AnyDesk"
set "PROGDATA=C:\ProgramData\AnyDesk"

for %%F in (ad_svc.trace ad.trace connection_trace.txt) do (
    if exist "%ROAMING%\%%F"  del /q "%ROAMING%\%%F"  >nul 2>&1
    if exist "%PROGDATA%\%%F" del /q "%PROGDATA%\%%F" >nul 2>&1
)

:: 3. Clear cached thumbnails / previews (safe)
echo [3/5] Clearing cached thumbnails...
if exist "%ROAMING%\thumbnails" rd /s /q "%ROAMING%\thumbnails" >nul 2>&1

:: 4. Restart the AnyDesk service
echo [4/5] Restarting AnyDesk service...
sc start AnyDesk >nul 2>&1
net start AnyDesk >nul 2>&1
timeout /t 3 /nobreak >nul

:: 5. Show the local AnyDesk ID for verification
echo [5/5] Reading local AnyDesk ID...
set "ADEXE=C:\Program Files (x86)\AnyDesk\AnyDesk.exe"
if not exist "%ADEXE%" set "ADEXE=C:\Program Files\AnyDesk\AnyDesk.exe"
if exist "%ADEXE%" (
    echo.
    echo    Your AnyDesk ID:
    "%ADEXE%" --get-id
) else (
    echo    AnyDesk.exe not found in the default install path.
)

echo.
echo ============================================================
echo   Maintenance complete. AnyDesk has been restarted.
echo ============================================================
echo.
pause

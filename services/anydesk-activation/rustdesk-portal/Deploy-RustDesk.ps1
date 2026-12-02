<#
    ============================================================
    RustDesk Client Deployment Script
    SIROCo MENA - IT Support
    ------------------------------------------------------------
    Downloads the official RustDesk client, installs it silently,
    and points it at the company's self-hosted server so no
    public relay and no third-party license are required.

    USAGE (Run as Administrator):
        powershell -ExecutionPolicy Bypass -File .\Deploy-RustDesk.ps1

    Edit the CONFIG section below with your own server values
    before distributing.
    ============================================================
#>

# ----------------------- CONFIG -----------------------------
# Your self-hosted RustDesk server (hbbs/hbbr host or IP)
$RustDeskServer = "rustdesk.yourcompany.com"
# Public key from the server (cat /path/to/id_ed25519.pub)
$RustDeskKey    = "PASTE_YOUR_SERVER_PUBLIC_KEY_HERE"
# Version to install (check https://github.com/rustdesk/rustdesk/releases)
$Version        = "1.3.9"
# ------------------------------------------------------------

$ErrorActionPreference = "Stop"

function Assert-Admin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    $p  = New-Object Security.Principal.WindowsPrincipal($id)
    if (-not $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host "Please run this script as Administrator." -ForegroundColor Red
        exit 1
    }
}

Assert-Admin

Write-Host "RustDesk Deployment - SIROCo MENA" -ForegroundColor Cyan
Write-Host "=================================="

# 1. Download the official installer
$arch = if ([Environment]::Is64BitOperatingSystem) { "x86_64" } else { "i686" }
$exe  = "rustdesk-$Version-$arch.exe"
$url  = "https://github.com/rustdesk/rustdesk/releases/download/$Version/$exe"
$dest = Join-Path $env:TEMP $exe

Write-Host "[1/3] Downloading RustDesk $Version ($arch)..."
Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing

# 2. Silent install
Write-Host "[2/3] Installing silently..."
Start-Process -FilePath $dest -ArgumentList "--silent-install" -Wait

# 3. Apply the company server configuration
Write-Host "[3/3] Applying company server configuration..."
$cfgDir = Join-Path $env:APPDATA "RustDesk\config"
New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
$cfgFile = Join-Path $cfgDir "RustDesk2.toml"

$config = @"
[options]
custom-rendezvous-server = '$RustDeskServer'
relay-server = '$RustDeskServer'
api-server = 'https://$RustDeskServer'
key = '$RustDeskKey'
"@

Set-Content -Path $cfgFile -Value $config -Encoding UTF8

Write-Host ""
Write-Host "Done. RustDesk is installed and pointed at $RustDeskServer." -ForegroundColor Green
Write-Host "Open RustDesk to see this device's ID."

# ==============================================================================
# install_neat_download_manager.ps1
# Installs and verifies Neat Download Manager (NDM v1.4) via winget on Windows.
#
# Usage (from an Administrator PowerShell prompt):
#   .\install_neat_download_manager.ps1
# ==============================================================================

$ErrorActionPreference = 'Stop'

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[-] Error: Please run this script from an Administrator PowerShell prompt." -ForegroundColor Red
    Write-Host "    Right-click PowerShell -> 'Run as administrator', then run:"
    Write-Host "    powershell -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit 1
}

$PackageId = 'JavadMotallebi.NeatDownloadManager'

Write-Host "[*] Step 1/3: Installing Neat Download Manager ($PackageId) via winget..."
winget install -e --id $PackageId --accept-package-agreements --accept-source-agreements
if ($LASTEXITCODE -ne 0) {
    Write-Host "[-] winget install failed with exit code $LASTEXITCODE." -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host "[*] Step 2/3: Verifying installed package and binary..."
winget list -e --id $PackageId

$candidatePaths = @(
    "${env:ProgramFiles(x86)}\Neat Download Manager\NeatDM.exe",
    "$env:ProgramFiles\Neat Download Manager\NeatDM.exe",
    "$env:LOCALAPPDATA\Programs\Neat Download Manager\NeatDM.exe"
)
$foundExe = $candidatePaths | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($foundExe) {
    Write-Host "[+] Verified executable: $foundExe" -ForegroundColor Green
} else {
    Write-Host "[!] Package installed via winget, but NeatDM.exe was not found in standard paths." -ForegroundColor Yellow
}

Write-Host "[*] Step 3/3: Browser integration note..."
Write-Host "  - Launch 'Neat Download Manager' from the Start Menu."
Write-Host "  - Install the 'NeatDownloadManager Extension' in Chrome, Edge, or Firefox"
Write-Host "    to enable floating media-download buttons and link interception."
Write-Host ""
Write-Host "[+] Neat Download Manager installation completed." -ForegroundColor Green

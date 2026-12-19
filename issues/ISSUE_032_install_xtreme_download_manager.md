# [TASK] Install Xtreme Download Manager (XDM) & Audit Free Download Manager on Windows 11

**Status**: Resolved (XDM installed; Free Download Manager not found on Windows)
**Priority**: Medium
**Affected Directory**: `C:\Program Files\XDM\`

## Description
User requested installing **Xtreme Download Manager (XDM)** and uninstalling **Free Download Manager (FDM)** on Windows 11.

## Findings & Actions
1. **Xtreme Download Manager (`subhra74.XtremeDownloadManager` v9.0.13)**:
   - Installed cleanly via `winget install -e --id subhra74.XtremeDownloadManager --accept-package-agreements --accept-source-agreements` (official code-signed WiX MSI: `xdm-9.0.13-x64.msi`, SHA256 verified).
   - Verified binary at `C:\Program Files\XDM\xdm-app.exe` (`553024` bytes) and `winget list` entry `9.0.13`.
2. **Free Download Manager (FDM) Audit**:
   - Checked `winget list` (`"Free Download Manager"`, `"FDM"`, `"SoftDeluxe"`, `SoftDeluxe.FreeDownloadManager`), HKLM/HKCU Uninstall registry keys, Appx packages, Start Menu/Desktop shortcuts, `%APPDATA%` / `%LOCALAPPDATA%`, drives `C:\`, `D:\`, `F:\`, running processes, and Chrome/Edge/Brave extensions.
   - **Result**: Free Download Manager is **not installed** on this Windows system.
3. **Other Download Managers Found (Left Untouched)**:
   - **Neat Download Manager v1.4** (`C:\Program Files (x86)\Neat Download Manager\`) with Chrome extension `NeatDownloadManager Extension 1.9.92` (`cpcifbdmkopohnnofedkjghjiclmhdah`). Not removed pending user confirmation (in case the user meant NDM instead of FDM).
   - Edge extension `IDM Integration Module 6.43.1` (`llbjbkhnmlidjebalopleeepgdfgcpec`).

## Action Items
- [x] Install Xtreme Download Manager `9.0.13` via `winget`.
- [x] Verify `xdm-app.exe` and `winget list` registration.
- [x] Audit system thoroughly for Free Download Manager (confirmed absent).
- [ ] User action: Confirm whether to keep or uninstall **Neat Download Manager v1.4**, and install/enable the **XDM Browser Monitor** extension in Chrome/Edge/Firefox.

## Verification
- `winget list -e --id subhra74.XtremeDownloadManager` returned `Xtreme Download Manager  subhra74.XtremeDownloadManager  9.0.13  winget`.
- Registry uninstall check confirmed `DisplayName: Xtreme Download Manager`, `DisplayVersion: 9.0.13`, `Publisher: Subhra Das Gupta`.
- `Get-ChildItem "C:\Program Files\XDM" -Filter *.exe` confirmed `C:\Program Files\XDM\xdm-app.exe`.

# [TASK] Install Neat Download Manager (NDM) on Windows 11

**Status**: In Progress (Installer script prepared; awaiting elevated Administrator PowerShell execution)
**Priority**: Medium
**Affected Directory**: `C:\Program Files (x86)\Neat Download Manager\`

## Description
User selected **Neat Download Manager (NDM)** as a lightweight Windows alternative to Internet Download Manager (IDM) for dynamic multi-threaded segmentation and browser media-sniffing integration.

## Technical Details & Environment Findings
1. **Package Availability (`winget`)**:
   - `JavadMotallebi.NeatDownloadManager` version `1.4` is available in the official `winget` repository.
   - Installer type: Inno Setup (`NeatDM_setup.exe` from `https://www.neatdownloadmanager.com/file/NeatDM_setup.exe`), SHA256 verified (`3474f9a78cf4a443eeba53d136d0d36d860cecdf955c39075f99287fc759c69e`).
2. **Elevation Requirement**:
   - Running `winget install -e --id JavadMotallebi.NeatDownloadManager --accept-package-agreements --accept-source-agreements` from the non-elevated agent shell (`IsAdmin=False`) downloaded and hash-verified the installer, then exited with `Installer failed with exit code: 1` when the Inno Setup installer requested UAC administrator elevation.
   - `--scope user` returned `No applicable installer found`, confirming the manifest only provides a machine-scoped installer requiring Administrator privileges.
3. **Automated Installer**:
   - Created `issues/install_neat_download_manager.ps1` to verify Administrator elevation, run `winget install`, verify `winget list` and `NeatDM.exe`, and remind the user about browser extension setup.

## Proposed Solution / Action Items
- [x] Audited `winget` package metadata (`winget show -e --id JavadMotallebi.NeatDownloadManager`).
- [x] Attempted non-elevated `winget install` and `--scope user`; confirmed UAC elevation (`IsAdmin=True`) is required.
- [x] Created `issues/install_neat_download_manager.ps1` and verified PowerShell syntax.
- [ ] Run `.\issues\install_neat_download_manager.ps1` (or `winget install -e --id JavadMotallebi.NeatDownloadManager`) from an **Administrator** PowerShell prompt.
- [ ] Install the **NeatDownloadManager Extension** in Chrome/Edge/Firefox to enable link interception and floating video/audio download buttons.

## Verification (Pre-Execution)
- `winget search "Neat Download Manager"` confirmed `JavadMotallebi.NeatDownloadManager 1.4`.
- `winget show -e --id JavadMotallebi.NeatDownloadManager` verified official Inno installer URL and SHA256.
- `Test-Path` confirmed `NeatDM.exe` is not yet installed.
- PowerShell AST parser check on `issues/install_neat_download_manager.ps1` passed with zero syntax errors.
